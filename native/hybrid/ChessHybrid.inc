// Included by RegAllocGreedy.cpp: chess owns decisions, LLVM owns mutations.
#include "llvm/Support/JSON.h"
#include "llvm/Support/FileSystem.h"
#include "llvm/Support/FormatVariadic.h"
#include "llvm/Support/ErrorHandling.h"
#include <chrono>
#include <cmath>
#include <set>
#include <limits>
static cl::opt<bool> HybridEnable("chess-hybrid-enable",cl::init(false));
static cl::opt<std::string> HybridTrigger("chess-hybrid-trigger",cl::init("conflict"));
static cl::opt<std::string> HybridRisk("chess-hybrid-risk",cl::init("sum"));
static cl::opt<std::string> HybridMode("chess-hybrid-mode",cl::init("budgeted"));
static cl::opt<unsigned> HybridDepth("chess-hybrid-depth",cl::init(2));
static cl::opt<unsigned> HybridWidth("chess-hybrid-width",cl::init(3));
static cl::opt<unsigned> HybridQ("chess-hybrid-quiescence",cl::init(2));
static cl::opt<unsigned long long> HybridGlobal("chess-hybrid-global-budget",cl::init(100000));
static cl::opt<unsigned long long> HybridDecision("chess-hybrid-decision-budget",cl::init(10000));
static cl::opt<bool> HybridTrace("chess-hybrid-trace",cl::init(false));
static cl::opt<bool> HybridVerifySnapshot("chess-hybrid-verify-snapshot",cl::init(false));
static cl::opt<bool> HybridReport("chess-hybrid-report",cl::init(true));
static cl::opt<std::string> HybridDump("chess-hybrid-dump",cl::init(""));
bool chesshybrid::enabled(){return HybridEnable;}
static double hybridElapsed(std::chrono::steady_clock::time_point S){return std::chrono::duration<double>(std::chrono::steady_clock::now()-S).count();}
void RAGreedy::chessBegin() {
  Hybrid=chesshybrid::Context();Hybrid.originalVRegs=MRI->getNumVirtRegs();
  if((HybridTrigger!="all" && HybridTrigger!="conflict") || (HybridRisk!="sum" && HybridRisk!="max") || (HybridMode!="budgeted" && HybridMode!="forced") || !HybridDepth || !HybridWidth)
    report_fatal_error("invalid ChessHybrid configuration");
}
void RAGreedy::chessEnd(bool Failed) {
  json::Object O;O["function"]=MF->getName().str();O["status"]=Failed?"allocation_failure":"hybrid";
  O["mode"]=HybridMode.getValue();O["trigger"]=HybridTrigger.getValue();O["risk"]=HybridRisk.getValue();
  O["logical_budget_enabled"]=HybridMode!="forced";O["global_budget"]=int64_t(HybridGlobal);O["decision_budget"]=int64_t(HybridDecision);
  O["depth"]=int64_t(HybridDepth);O["width"]=int64_t(HybridWidth);O["quiescence"]=int64_t(HybridQ);
  O["search_seconds"]=Hybrid.ledger.searchSeconds;O["logical_work"]=int64_t(Hybrid.ledger.work);
  O["snapshot_seconds"]=Hybrid.snapshotSeconds;O["split_seconds"]=Hybrid.splitSeconds;O["spill_seconds"]=Hybrid.spillSeconds;
  O["original_virtual_registers"]=int64_t(Hybrid.originalVRegs);O["final_virtual_registers"]=int64_t(MRI->getNumVirtRegs());
  O["distinct_ranges_processed"]=int64_t(Hybrid.seen.size());O["greedy_decisions"]=0;O["whole_function_fallbacks"]=0;O["permanent_scratch"]=0;
  for(auto &E:Hybrid.counts)O[E.first]=int64_t(E.second);
  for(auto &E:Hybrid.ledger.counts)O[E.first]=int64_t(E.second);
  unsigned Stores=0,Loads=0,FoldedStores=0,FoldedLoads=0,Copies=0;
  for(auto &B:*MF){auto S=computeStats(B);Stores+=S.Spills;Loads+=S.Reloads;FoldedStores+=S.FoldedSpills;FoldedLoads+=S.FoldedReloads;Copies+=S.Copies;}
  O["final_stores"]=Stores;O["final_reloads"]=Loads;O["final_folded_stores"]=FoldedStores;O["final_folded_reloads"]=FoldedLoads;O["final_copies"]=Copies;
  json::Array Ds;
  for(const auto &D:Hybrid.decisions) {
    json::Object T;T["vreg"]=int64_t(D.reg);T["stage"]=int64_t(D.stage);T["action"]=D.action;T["physical"]=D.physical<0?"none":TRI->getName(D.physical);
    T["had_free"]=D.free;T["search_completed"]=D.completed;T["budget_fallback"]=D.budget;T["new_ranges"]=int64_t(D.products);T["spill_estimate"]=D.spillEstimate;T["split_estimate"]=D.splitEstimate;
    json::Array Vs;for(auto V:D.victims)Vs.push_back(int64_t(V));T["victims"]=std::move(Vs);
    json::Array Cs;for(auto C:D.candidates)Cs.push_back(C);T["legal_candidates"]=std::move(Cs);Ds.push_back(std::move(T));
  }
  O["decisions"]=std::move(Ds);json::Value V(std::move(O));
  if(HybridReport)errs()<<"CHESS_HYBRID "<<V<<'\n';
  if(!HybridDump.empty()) {
    std::error_code EC=sys::fs::create_directories(HybridDump);if(EC)report_fatal_error("hybrid dump directory failure");
    std::string Name=MF->getName().str();for(char&C:Name)if(!isalnum(static_cast<unsigned char>(C))&&C!='_')C='_';
    raw_fd_ostream File(HybridDump+"/"+Name+"_"+std::to_string(MF->getFunctionNumber())+".json",EC);if(EC)report_fatal_error("hybrid dump failure");File<<formatv("{0:2}",V)<<'\n';
  }
}
MCRegister RAGreedy::chessSelect(const LiveInterval &Root,SmallVectorImpl<Register>&NewVRegs) {
  using namespace chesshybrid;
  static_assert(RS_Done==5,"hybrid progress stage mapping");
  auto SnapshotStart=std::chrono::steady_clock::now();
  ++Hybrid.counts["decisions_count"];Hybrid.seen.insert(Root.reg().id());
  if(Root.reg().virtRegIndex()>=Hybrid.originalVRegs)++Hybrid.counts["product_decisions"];
  auto Order=AllocationOrder::create(Root.reg(),*VRM,RegClassInfo,Matrix);
  MCRegister Direct;bool DirectHint=false;double DirectCost=0;
  auto assignmentCost=[&](const LiveInterval &LI,MCRegister R,bool Hint,bool HasHint){
    double C=double(RegCosts[R.id()]);
    if(EvictAdvisor->isUnusedCalleeSavedReg(R))C+=double(CSRCost.getFrequency())/std::max(uint64_t(1),MBFI->getEntryFreq().getFrequency());
    if(HasHint && !Hint) {
      for(auto &MI:MRI->reg_nodbg_instructions(LI.reg()))if(TII->isFullCopyInstr(MI))C+=MBFI->getBlockFreqRelativeToEntryBlock(MI.getParent());
    }
    return C;
  };
  bool HasHint=Order.begin().isHint();
  for(auto I=Order.begin(),E=Order.end();I!=E;++I)if(Matrix->checkInterference(Root,*I)==LiveRegMatrix::IK_Free) {
    double Cost=assignmentCost(Root,*I,I.isHint(),HasHint);
    if(!Direct || (I.isHint()&&!DirectHint) || (I.isHint()==DirectHint && Cost<DirectCost)){Direct=*I;DirectHint=I.isHint();DirectCost=Cost;}
  }
  if(Direct)++Hybrid.counts["free_decisions"];
  if(Direct && HybridTrigger=="conflict") {
    ++Hybrid.counts["direct_assignments"];++Hybrid.counts["assignments"];
    Hybrid.snapshotSeconds+=hybridElapsed(SnapshotStart);
    if(HybridTrace) {DecisionRecord D;D.reg=Root.reg().virtRegIndex();D.stage=ExtraInfo->getStage(Root);D.free=true;D.physical=Direct.id();D.action="direct";Hybrid.decisions.push_back(std::move(D));}
    return Direct;
  }
  if(Direct)++Hybrid.counts["searches_with_free"];
  // Snapshot the real priority queue without dequeuing or mutating LLVM.
  std::vector<Register> Regs{Root.reg()};std::set<unsigned> Included{Root.reg().id()};
  auto PendingQueue=Queue;
  while(!PendingQueue.empty()) {
    Register R=~PendingQueue.top().second;PendingQueue.pop();
    if(!MRI->reg_nodbg_empty(R) && LIS->hasInterval(R) && !VRM->hasPhys(R) && Included.insert(R.id()).second)Regs.push_back(R);
  }
  unsigned PendingCount=Regs.size();
  for(unsigned I=0;I<MRI->getNumVirtRegs();++I) {
    Register R=Register::index2VirtReg(I);
    if(LIS->hasInterval(R) && VRM->hasPhys(R) && Included.insert(R.id()).second)Regs.push_back(R);
  }
  Model M;M.values.resize(Regs.size());State S;
  S.locations.resize(Regs.size(),Pending);S.unresolved.resize(Regs.size());S.evictions.resize(Regs.size());S.cascades.resize(Regs.size());
  std::vector<MCRegister> Physical;DenseMap<unsigned,int> Colors;
  auto color=[&](MCRegister R){auto It=Colors.find(R.id());if(It!=Colors.end())return It->second;int C=Physical.size();Colors[R.id()]=C;Physical.push_back(R);return C;};
  std::vector<const LiveInterval*> Intervals;
  bool HasSubRanges=false;
  for(unsigned I=0;I<Regs.size();++I) {
    auto &LI=LIS->getInterval(Regs[I]);Intervals.push_back(&LI);HasSubRanges|=LI.hasSubRanges();auto &V=M.values[I];
    V.stage=ExtraInfo->getStage(LI);V.cascade=ExtraInfo->getCascade(LI.reg());S.cascades[I]=V.cascade;S.evictions[I]=Hybrid.evictionCounts[Regs[I].id()];
    V.number=Regs[I].id();V.priority=PriorityAdvisor->getPriority(LI);V.urgent=!LI.isSpillable();V.weight=V.urgent?1e30:std::max(0.0,double(LI.weight()));
    V.canSpill=LI.isSpillable() && V.stage<RS_Done;V.canSplit=V.stage<RS_Spill && !LI.empty();
    if(I<PendingCount)S.queue.push_back(I);else S.locations[I]=color(VRM->getPhys(Regs[I]));
    double Penalty=0;
    for(auto &MI:MRI->reg_nodbg_instructions(Regs[I])) {
      bool Def=false,Read=false;
      for(auto &MO:MI.operands())if(MO.isReg()&&MO.getReg()==Regs[I]){Def|=MO.isDef();Read|=MO.readsReg();}
      Penalty+=MBFI->getBlockFreqRelativeToEntryBlock(MI.getParent())*(unsigned(Def)+unsigned(Read));
    }
    if(!LI.empty() && VirtRegAuxInfo::isRematerializable(LI,*LIS,*VRM,*TII))Penalty*=0.5;
    V.spillCost=std::max(1e-6,Penalty);V.splitCost=V.spillCost;
    if(V.canSplit) {
      SA->analyze(&LI);
      V.splitCost=std::max(1e-6,double(calcSpillCost().getFrequency())/std::max(uint64_t(1),MBFI->getEntryFreq().getFrequency()));
    }
    auto AO=AllocationOrder::create(Regs[I],*VRM,RegClassInfo,Matrix);bool H=AO.begin().isHint();
    for(auto It=AO.begin(),End=AO.end();It!=End;++It) {
      MCRegister R=*It;
      if(MRI->isReserved(R) || Matrix->checkRegMaskInterference(LI,R) || Matrix->checkRegUnitInterference(LI,R))continue;
      V.choices.push_back({color(R),assignmentCost(LI,R,It.isHint(),H),It.isHint()});
    }
  }
  M.aliases.assign(Physical.size(),std::vector<uint8_t>(Physical.size()));
  for(unsigned A=0;A<Physical.size();++A)for(unsigned B=0;B<Physical.size();++B)M.aliases[A][B]=TRI->regsOverlap(Physical[A],Physical[B]);
  M.edges.assign(Regs.size(),std::vector<uint8_t>(Regs.size()));
  for(unsigned A=0;A<Regs.size();++A)for(unsigned B=0;B<A;++B)
    M.edges[A][B]=M.edges[B][A]=!Intervals[A]->empty() && Intervals[A]->overlaps(*Intervals[B]);
  if(HasSubRanges)M.laneConflict=[&](int A,int P,int B,int Q){
    auto range=[&](const LiveInterval &LI,MCRegister R,unsigned Unit)->const LiveRange* {
      if(!LI.hasSubRanges())return &LI;
      for(MCRegUnitMaskIterator U(R,TRI);U.isValid();++U)if((*U).first==Unit)
        for(auto &Sub:LI.subranges())if((Sub.LaneMask&(*U).second).any())return &Sub;
      return nullptr;
    };
    for(auto U:TRI->regunits(Physical[P]))for(auto V:TRI->regunits(Physical[Q]))if(U==V){
      auto *L=range(*Intervals[A],Physical[P],U),*R=range(*Intervals[B],Physical[Q],U);
      if(L && R && !L->empty() && L->overlaps(*R))return true;
    }
    return false;
  };
  Config C;C.forced=HybridMode=="forced";C.sum=HybridRisk=="sum";C.depth=HybridDepth;C.width=HybridWidth;C.quiescence=HybridQ;C.global=HybridGlobal;C.decision=HybridDecision;
  Search Engine(M,C,Hybrid.ledger);
  auto fingerprint=[&](){uint64_t H=MRI->getNumVirtRegs();for(unsigned I=0;I<MRI->getNumVirtRegs();++I){Register R=Register::index2VirtReg(I);H=H*131+VRM->getPhys(R).id();if(LIS->hasInterval(R))H=H*131+LIS->getInterval(R).getSize();}for(auto &B:*MF)H=H*131+B.size();return H;};
  bool Check=HybridVerifySnapshot || VerifyEnabled;uint64_t Before=Check?fingerprint():0;
  Hybrid.snapshotSeconds+=hybridElapsed(SnapshotStart);
  auto CompletedBefore=Hybrid.ledger.counts["completed_searches"],BudgetBefore=Hybrid.ledger.counts["budget_fallbacks"];
  Action Chosen;
  try {Chosen=Engine.select(S);}catch(const std::exception &E){++Hybrid.counts["no_legal_actions"];chessEnd(true);report_fatal_error(Twine("ChessHybrid: ")+E.what());}
  if(Check){++Hybrid.counts["snapshot_checks"];if(fingerprint()!=Before)report_fatal_error("Hybrid speculation changed LLVM state");}
  DecisionRecord D;D.reg=Root.reg().virtRegIndex();D.stage=ExtraInfo->getStage(Root);D.free=bool(Direct);D.physical=Chosen.physical<0?-1:Physical[Chosen.physical].id();D.completed=Hybrid.ledger.counts["completed_searches"]>CompletedBefore;D.budget=Hybrid.ledger.counts["budget_fallbacks"]>BudgetBefore;D.spillEstimate=M.values[0].spillCost;D.splitEstimate=M.values[0].splitCost;
  if(HybridTrace)for(auto C:M.values[0].choices)D.candidates.push_back(TRI->getName(Physical[C.physical]));
  MCRegister Result;
  if(Chosen.physical>=0) {
    D.action=Chosen.victims.empty()?"assign":"evict_assign";MCRegister P=Physical[Chosen.physical];
    // All committed victims were selected by the chess snapshot, never by tryEvict.
    auto Actual=Engine.conflicts(S,0,Chosen.physical);
    if(Actual!=Chosen.victims || !Engine.eligible(S,0,Actual))report_fatal_error("stale hybrid eviction");
    unsigned Cascade=0;if(!Actual.empty())Cascade=ExtraInfo->getOrAssignNewCascade(Root.reg());
    for(int V:Actual) {
      auto &LI=*Intervals[V];Matrix->unassign(LI);ExtraInfo->setCascade(LI.reg(),Cascade);
      ++NumEvicted;++Hybrid.counts["evictions"];++Hybrid.evictionCounts[LI.reg().id()];NewVRegs.push_back(LI.reg());D.victims.push_back(LI.reg().virtRegIndex());
    }
    if(Matrix->checkInterference(Root,P)!=LiveRegMatrix::IK_Free)report_fatal_error("illegal hybrid root assignment");
    if(Direct && !Actual.empty())++Hybrid.counts["evictions_with_free"];
    ++Hybrid.counts["assignments"];Result=P;
  }else if(Chosen.physical==Split) {
    D.action="split";++Hybrid.counts["split_attempts"];if(Direct)++Hybrid.counts["splits_with_free"];
    if(ExtraInfo->getStage(Root)<RS_Split)ExtraInfo->setStage(Root,RS_Split);
    auto Start=std::chrono::steady_clock::now();SmallVirtRegSet Fixed;
    Result=trySplit(Root,Order,NewVRegs,Fixed);Hybrid.splitSeconds+=hybridElapsed(Start);
    if(!Result && NewVRegs.empty()) {
      ++Hybrid.counts["split_no_progress"];ExtraInfo->setStage(Root,RS_Spill);NewVRegs.push_back(Root.reg());
    }else {++Hybrid.counts["splits"];Hybrid.counts["split_products"]+=NewVRegs.size();}
    if(Result && Matrix->checkInterference(Root,Result)!=LiveRegMatrix::IK_Free)report_fatal_error("invalid native split result");
  }else {
    D.action="spill";++Hybrid.counts["spill_actions"];if(Direct)++Hybrid.counts["spills_with_free"];
    auto Start=std::chrono::steady_clock::now();LiveRangeEdit LRE(&Root,NewVRegs,*MF,*LIS,VRM,this,&DeadRemats);
    spiller().spill(LRE,&Order);ExtraInfo->setStage(NewVRegs.begin(),NewVRegs.end(),RS_Done);
    for(Register R:spiller().getSpilledRegs())DebugVars->splitRegister(R,LRE.regs(),*LIS);
    for(Register R:spiller().getReplacedRegs())DebugVars->splitRegister(R,LRE.regs(),*LIS);
    Hybrid.spillSeconds+=hybridElapsed(Start);Hybrid.counts["spill_products"]+=NewVRegs.size();
  }
  D.products=NewVRegs.size();if(HybridTrace)Hybrid.decisions.push_back(std::move(D));
  if(VerifyEnabled)MF->verify(LIS,Indexes,"After ChessHybrid action",&errs());
  return Result;
}
