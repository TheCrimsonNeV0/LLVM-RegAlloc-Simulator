// Target-aware bounded search; historical compatibility lives in ChessRA.cpp.
#include "ChessAuto.h"
#include "ChessPolicy.h"
#include "AllocationOrder.h"
#include "llvm/ADT/DenseMap.h"
#include "llvm/CodeGen/LiveIntervals.h"
#include "llvm/CodeGen/LiveIntervalCalc.h"
#include "llvm/CodeGen/MachineDominators.h"
#include "llvm/CodeGen/LiveRegMatrix.h"
#include "llvm/CodeGen/LiveStacks.h"
#include "llvm/CodeGen/MachineBlockFrequencyInfo.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/MachineRegisterInfo.h"
#include "llvm/CodeGen/RegisterClassInfo.h"
#include "llvm/CodeGen/SlotIndexes.h"
#include "llvm/CodeGen/TargetFrameLowering.h"
#include "llvm/CodeGen/TargetInstrInfo.h"
#include "llvm/CodeGen/TargetRegisterInfo.h"
#include "llvm/CodeGen/TargetSubtargetInfo.h"
#include "llvm/CodeGen/VirtRegMap.h"
#include "llvm/Support/CommandLine.h"
#include "llvm/Support/FileSystem.h"
#include "llvm/Support/FormatVariadic.h"
#include "llvm/Support/JSON.h"
#include "llvm/Support/ErrorHandling.h"
#include "llvm/Support/raw_ostream.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <iterator>
#include <map>
#include <set>
using namespace llvm;
static cl::opt<bool> AutoEnable("chessra-auto-enable",cl::init(false));
static cl::opt<bool> AutoReport("chessra-auto-report",cl::init(true));
static cl::opt<bool> AutoCompact("chessra-auto-compact-report",cl::init(false));
static cl::opt<bool> AutoRequire("chessra-auto-require",cl::init(false));
static cl::opt<std::string> AutoTrigger("chessra-auto-trigger",cl::init("conflict_triggered"));
static cl::opt<std::string> AutoRisk("chessra-auto-risk",cl::init("sum"));
static cl::opt<int> AutoDepth("chessra-auto-depth",cl::init(2));
static cl::opt<int> AutoWidth("chessra-auto-width",cl::init(3));
static cl::opt<int> AutoQ("chessra-auto-quiescence",cl::init(2));
static cl::opt<unsigned long long> AutoGlobal("chessra-auto-global-budget",cl::init(100000));
static cl::opt<unsigned long long> AutoDecision("chessra-auto-decision-budget",cl::init(10000));
static cl::opt<unsigned> AutoLimit("chessra-auto-register-limit",cl::init(0),cl::desc("INTERNAL ablation: per-value candidate prefix; zero is unrestricted"));
static cl::opt<std::string> AutoDump("chessra-auto-dump-dir",cl::init(""));

bool llvm::tryChessAuto(MachineFunction &MF,MachineRegisterInfo &MRI,LiveIntervals &LIS,
    LiveRegMatrix &Matrix,VirtRegMap &VRM,LiveStacks &LSS,const TargetRegisterInfo &TRI,
    RegisterClassInfo &RCI,const MachineBlockFrequencyInfo &MBFI,MachineDominatorTree &DomTree,function_ref<bool(Register)> Filter) {
  if(!AutoEnable) return false;
  auto Started=std::chrono::steady_clock::now();
  const bool Detailed=(!AutoCompact && AutoReport) || !AutoDump.empty();
  json::Object Info;
  Info["function"]=MF.getName().str(); Info["trigger"]=AutoTrigger.getValue();Info["risk"]=AutoRisk.getValue();
  Info["requested_k"]=int64_t(AutoLimit); Info["permanent_scratch"]=0;Info["blocks"]=int64_t(MF.size());
  auto publish=[&](StringRef Status,StringRef Reason) {
    Info["status"]=Status.str();Info["reason"]=Reason.str();Info["locations_committed"]=Status!="llvm_fallback";
    Info["adapter_seconds"]=std::chrono::duration<double>(std::chrono::steady_clock::now()-Started).count();
    json::Value Payload(std::move(Info));
    if(AutoReport) errs()<<"CHESSRA_AUTO "<<Payload<<'\n';
    if(!AutoDump.empty()) {
      std::error_code EC=sys::fs::create_directories(AutoDump);
      if(EC) report_fatal_error("Cannot create ChessAuto metadata directory");
      std::string Name=MF.getName().str();
      for(char &C:Name) if(!isalnum(static_cast<unsigned char>(C)) && C!='_') C='_';
      raw_fd_ostream Out(AutoDump+"/"+Name+"_"+std::to_string(MF.getFunctionNumber())+".json",EC);
      if(EC) report_fatal_error("Cannot write ChessAuto metadata");
      Out<<formatv("{0:2}",Payload)<<'\n';
    }
  };
  auto fallback=[&](StringRef Reason) {
    publish("llvm_fallback",Reason);
    if(AutoRequire) report_fatal_error(Twine("ChessAuto unsupported: ")+Reason);
    return false;
  };
  if(AutoDepth<1 || AutoWidth<1 || AutoQ<0 || (AutoTrigger!="all_decisions" && AutoTrigger!="conflict_triggered") || (AutoRisk!="sum" && AutoRisk!="max"))
    report_fatal_error("Invalid ChessAuto search configuration");
  chessra::Problem P; P.target_aware=true;P.config.symmetry_reduction=false;
  P.config.trigger=AutoTrigger;P.config.risk=AutoRisk;P.config.depth=AutoDepth;P.config.width=AutoWidth;
  P.config.quiescence_depth=AutoQ;P.config.global_work_budget=AutoGlobal;P.config.decision_work_budget=AutoDecision;
  DenseMap<Register,int> IDs; SmallVector<Register,64> VRegs;
  for(unsigned I=0;I<MRI.getNumVirtRegs();++I) {
    Register R=Register::index2VirtReg(I);
    if(MRI.reg_nodbg_empty(R)) continue;
    if(!Filter(R) || VRM.hasPhys(R)) return fallback("filtered_or_preassigned");
    auto &LI=LIS.getInterval(R);
    if(LI.hasSubRanges()) return fallback("lane_subranges");
    if(!LI.isSpillable() || !TRI.getSpillSize(*MRI.getRegClass(R))) return fallback("unspillable_register");
    IDs[R]=VRegs.size();VRegs.push_back(R);
    chessra::Value V;V.name="v"+std::to_string(I);V.start=INT_MAX;V.end=0;P.values.push_back(std::move(V));
  }
  if(VRegs.empty()) return fallback("no_virtual_registers");
  struct Site { MachineInstr *MI; std::vector<int> reads,defs; double frequency; };
  std::vector<Site> Sites;int Pos=0;
  for(auto &MBB:MF) for(auto &MI:MBB) {
    if(MI.isDebugInstr()) continue;
    if(MI.isInlineAsm() || MI.isPHI() || MI.isBundled()) return fallback("asm_phi_or_bundle");
    if(MI.isMetaInstruction()) {
      for(auto &MO:MI.operands()) if(MO.isReg() && MO.getReg().isVirtual()) return fallback("virtual_meta_instruction");
      continue;
    }
    Site S;S.MI=&MI;S.frequency=MBFI.getBlockFreqRelativeToEntryBlock(&MBB);
    std::set<int> Reads,Defs;
    for(unsigned O=0;O<MI.getNumOperands();++O) {
      auto &MO=MI.getOperand(O);
      if(!MO.isReg() || !MO.getReg().isVirtual()) continue;
      auto It=IDs.find(MO.getReg()); if(It==IDs.end()) return fallback("unmapped_operand");int V=It->second;
      if(MO.isTied() && MI.getOperand(MI.findTiedOperandIdx(O)).getReg()!=MO.getReg()) return fallback("cross_value_tie");
      if(MO.isDef()) Defs.insert(V);
      if(MO.readsReg()) Reads.insert(V);
      auto &Value=P.values[V];Value.start=std::min(Value.start,Pos);Value.end=std::max(Value.end,Pos);
    }
    S.reads.assign(Reads.begin(),Reads.end());S.defs.assign(Defs.begin(),Defs.end());
    for(int V:S.reads) {P.values[V].uses.push_back(Pos);P.values[V].penalty+=S.frequency;}
    for(int V:S.defs) P.values[V].penalty+=S.frequency;
    Sites.push_back(std::move(S));++Pos;
  }
  for(auto &V:P.values) {
    if(V.start==INT_MAX) return fallback("missing_instruction_site");
    V.weight=V.penalty/double(V.end-V.start+1);
  }
  // The physical union is storage only; it never defines a global scheduling K.
  SmallVector<MCPhysReg,64> Physical;DenseMap<unsigned,int> Colors;
  std::vector<std::vector<MCPhysReg>> Raw(VRegs.size());
  for(unsigned I=0;I<VRegs.size();++I) {
    auto Order=AllocationOrder::create(VRegs[I],VRM,RCI,&Matrix);
    for(MCPhysReg R:Order) {
    if(MRI.isReserved(R)) continue;
    bool Legal=true;
    for(auto &MO:MRI.reg_operands(VRegs[I])) if(MO.getSubReg() && !TRI.getSubReg(R,MO.getSubReg())) {Legal=false;break;}
    if(!Legal) continue;
    Raw[I].push_back(R);
    if(!Colors.count(R)) {Colors[R]=Physical.size();Physical.push_back(R);}
  }
    }
  if(Physical.empty()) return fallback("no_target_registers");
  P.k=Physical.size();P.aliases.assign(P.k,std::vector<bool>(P.k));
  for(int A=0;A<P.k;++A) for(int B=0;B<P.k;++B) P.aliases[A][B]=TRI.regsOverlap(Physical[A],Physical[B]);
  json::Array Values;unsigned FixedRejected=0,MaskRejected=0;int MinC=INT_MAX,MaxC=0;
  for(unsigned I=0;I<VRegs.size();++I) {
    auto &V=P.values[I];auto &LI=LIS.getInterval(VRegs[I]);json::Array Full,Effective,Reserved;
    if(Detailed) for(MCPhysReg R:MRI.getRegClass(VRegs[I])->getRegisters()) if(MRI.isReserved(R)) Reserved.push_back(TRI.getName(R));
    for(MCPhysReg R:Raw[I]) {
      auto Kind=Matrix.checkInterference(LI,R);
      if(Kind!=LiveRegMatrix::IK_Free) {FixedRejected+=Kind==LiveRegMatrix::IK_RegUnit;MaskRejected+=Kind==LiveRegMatrix::IK_RegMask;continue;}
      if(Detailed) Full.push_back(TRI.getName(R));
      if(!AutoLimit || V.candidates.size()<AutoLimit) {V.candidates.push_back(Colors.lookup(R));if(Detailed) Effective.push_back(TRI.getName(R));}
    }
    SmallVector<MCPhysReg,32> Independent;
    for(int C:V.candidates) {
      MCPhysReg R=Physical[C];bool Overlap=false;for(MCPhysReg Other:Independent) if(TRI.regsOverlap(R,Other)) {Overlap=true;break;}
      if(!Overlap) Independent.push_back(R);
    }
    V.availability=Independent.size();MinC=std::min(MinC,int(V.candidates.size()));MaxC=std::max(MaxC,int(V.candidates.size()));
    if(Detailed) { json::Object M;M["name"]=V.name;M["class"]=TRI.getRegClassName(MRI.getRegClass(VRegs[I]));
    M["full_legal"]=std::move(Full);M["effective_legal"]=std::move(Effective);M["reserved"]=std::move(Reserved);
    json::Array TempOrder;for(auto R:Raw[I]) TempOrder.push_back(TRI.getName(R));M["temporary_candidate_order"]=std::move(TempOrder);
    M["independent_capacity"]=V.availability;M["density"]=V.weight;M["spill_penalty"]=V.penalty;
    Values.push_back(std::move(M)); }
  }
  Info["values"]=std::move(Values);Info["virtual_registers"]=int64_t(VRegs.size());Info["min_candidates"]=MinC;Info["max_candidates"]=MaxC;
  Info["fixed_rejections"]=int64_t(FixedRejected);Info["mask_rejections"]=int64_t(MaskRejected);
  unsigned Edges=0,Peak=0;
  for(unsigned I=0;I<VRegs.size();++I) for(unsigned J=I+1;J<VRegs.size();++J)
    if(!LIS.getInterval(VRegs[I]).empty() && !LIS.getInterval(VRegs[I]).empty() && LIS.getInterval(VRegs[I]).overlaps(LIS.getInterval(VRegs[J]))) {P.values[I].neighbors.push_back(J);P.values[J].neighbors.push_back(I);++Edges;}
  if(Detailed) for(const auto &S:Sites) {
    auto Index=LIS.getInstructionIndex(*S.MI);unsigned Live=0;
    for(Register R:VRegs) if(!LIS.getInterval(R).empty() && LIS.getInterval(R).overlaps(Index.getBaseIndex(),Index.getBoundaryIndex())) ++Live;
    Peak=std::max(Peak,Live);
  }
  Info["interference_edges"]=int64_t(Edges);if(Detailed) Info["peak_live_intervals"]=int64_t(Peak);
  chessra::Engine E(std::move(P),false);auto Result=E.run();
  for(auto &Entry:Result.stats) Info[Entry.first]=int64_t(Entry.second);
  Info["search_seconds"]=Result.search_seconds;Info["search_awu"]=Result.work.search_spent;
  Info["candidate_evaluations"]=int64_t(Result.work.counts["action_candidates"]+Result.work.counts["free_register_probes"]);
  Info["allocation_attempts"]=int64_t(Result.state.allocation_attempts);Info["assignments"]=int64_t(std::count_if(Result.trace.begin(),Result.trace.end(),[](const auto &D){return D.action=="assign" || D.action=="evict_assign";}));Info["evictions"]=int64_t(Result.state.evictions);Info["retries"]=int64_t(Result.state.retries);
  unsigned Spills=0;for(int A:Result.state.assignments) Spills+=A<0;Info["spills"]=int64_t(Spills);
  json::Array Locations;
  if(Detailed) for(unsigned I=0;I<VRegs.size();++I) {json::Object L;L["name"]=E.problem.values[I].name;int A=Result.state.assignments[I];L["location"]=A<0?"stack":TRI.getName(Physical[A]);Locations.push_back(std::move(L));}
  Info["locations"]=std::move(Locations);
  struct Plan { Site *S;std::map<int,MCPhysReg> temps; };
  std::vector<Plan> Plans;unsigned Stores=0,Loads=0;
  for(auto &S:Sites) {
    std::set<int> Needed;
    for(int V:S.reads) if(Result.state.assignments[V]<0) Needed.insert(V);
    for(int V:S.defs) if(Result.state.assignments[V]<0) Needed.insert(V);
    if(Needed.empty()) continue;
    for(int V:S.defs) if(Result.state.assignments[V]<0 && S.MI->isTerminator()) return fallback("terminator_spill_def");
    for(auto &MO:S.MI->operands()) if(MO.isReg() && MO.getReg().isVirtual() && Needed.count(IDs.lookup(MO.getReg())) && (MO.getSubReg() || MO.isUndef() || MO.isInternalRead())) return fallback("spill_subregister_or_undef");
    Plan Pn;Pn.S=&S;
    auto Index=LIS.getInstructionIndex(*S.MI);auto Start=Index.getBaseIndex(),End=Index.getBoundaryIndex();
    for(int V:Needed) {
      auto *RC=MRI.getRegClass(VRegs[V]);
      if(TRI.getSpillAlign(*RC)>MF.getSubtarget().getFrameLowering()->getStackAlign()) return fallback("spill_alignment");
      MCPhysReg Chosen=0;
      for(MCPhysReg R:Raw[V]) {
        bool Blocked=false;
        for(auto &T:Pn.temps) if(TRI.regsOverlap(R,T.second)) {Blocked=true;break;}
        if(Blocked) continue;
        for(auto &MO:S.MI->operands()) {
          if(MO.isReg() && MO.getReg().isPhysical() && MO.getReg() && TRI.regsOverlap(R,MO.getReg())) {Blocked=true;break;}
          if(MO.isRegMask() && MO.clobbersPhysReg(R)) {Blocked=true;break;}
        }
        if(Blocked) continue;
        for(auto Unit:TRI.regunits(R)) if(LIS.getRegUnit(Unit).overlaps(Start,End)) {Blocked=true;break;}
        if(Blocked) continue;
        for(unsigned J=0;J<VRegs.size();++J) if(Result.state.assignments[J]>=0 && TRI.regsOverlap(R,Physical[Result.state.assignments[J]]) && !LIS.getInterval(VRegs[J]).empty() && LIS.getInterval(VRegs[J]).overlaps(Start,End)) {Blocked=true;break;}
        if(!Blocked) {Chosen=R;break;}
      }
      if(!Chosen) return fallback("no_instruction_local_temporary");
      Pn.temps[V]=Chosen;
    }
    for(int V:S.reads) Loads+=Needed.count(V);for(int V:S.defs) Stores+=Needed.count(V);
    Plans.push_back(std::move(Pn));
  }
  if(Spills) for(auto &MBB:MF) for(auto &MI:MBB) if(MI.isDebugInstr()) for(auto &MO:MI.operands())
    if(MO.isReg() && MO.getReg().isVirtual() && IDs.count(MO.getReg()) && Result.state.assignments[IDs.lookup(MO.getReg())]<0) return fallback("debug_spill_operand");
  // Validate all final placements before the first irreversible target mutation.
  for(unsigned I=0;I<VRegs.size();++I) if(Result.state.assignments[I]>=0) {
    auto R=Physical[Result.state.assignments[I]];
    if(Matrix.checkInterference(LIS.getInterval(VRegs[I]),R)!=LiveRegMatrix::IK_Free) return fallback("final_legality");
    for(unsigned J=0;J<I;++J) if(Result.state.assignments[J]>=0 && TRI.regsOverlap(R,Physical[Result.state.assignments[J]]) && !LIS.getInterval(VRegs[I]).empty() && LIS.getInterval(VRegs[I]).overlaps(LIS.getInterval(VRegs[J]))) return fallback("final_alias_interference");
  }
  std::vector<int> Slots(VRegs.size(),-1);
  for(unsigned I=0;I<VRegs.size();++I) {
    if(Result.state.assignments[I]<0) Slots[I]=VRM.assignVirt2StackSlot(VRegs[I]);
    else Matrix.assign(LIS.getInterval(VRegs[I]),Physical[Result.state.assignments[I]]);
  }
  auto *TII=MF.getSubtarget().getInstrInfo();std::set<MCPhysReg> Temps;
  for(auto &Pn:Plans) {
    auto &S=*Pn.S;auto &MBB=*S.MI->getParent();
    for(int V:S.reads) if(Pn.temps.count(V)) TII->loadRegFromStackSlot(MBB,S.MI->getIterator(),Pn.temps[V],Slots[V],MRI.getRegClass(VRegs[V]),&TRI,Register());
    for(auto &MO:S.MI->operands()) if(MO.isReg() && MO.getReg().isVirtual() && Pn.temps.count(IDs.lookup(MO.getReg()))) {
      MO.setReg(Pn.temps[IDs.lookup(MO.getReg())]);if(MO.isUse()) MO.setIsKill(false);if(MO.isDef()) MO.setIsDead(false);
    }
    for(int V:S.defs) if(Pn.temps.count(V)) TII->storeRegToStackSlot(MBB,std::next(S.MI->getIterator()),Pn.temps[V],true,Slots[V],MRI.getRegClass(VRegs[V]),&TRI,Register());
    for(auto &T:Pn.temps) Temps.insert(T.second);
  }
  if(Spills) {
    Matrix.invalidateVirtRegs();
    for(auto &MBB:MF) for(auto &MI:MBB) if(!MI.isMetaInstruction() && !LIS.getSlotIndexes()->hasIndex(MI)) LIS.InsertMachineInstrInMaps(MI);
    for(unsigned I=0;I<VRegs.size();++I) if(Result.state.assignments[I]<0) {
      auto &Stack=LSS.getOrCreateInterval(Slots[I],MRI.getRegClass(VRegs[I]));auto *VN=Stack.getNextValue(SlotIndex(),LSS.getVNInfoAllocator());
      Stack.addSegment(LiveRange::Segment(LIS.getMBBStartIdx(&MF.front()),LIS.getMBBEndIdx(&MF.back()),VN));LIS.removeInterval(VRegs[I]);
    }
    // Lazy remove/get does NOT recreate ABI live-in phi definitions. Rebuild
    // touched units with LLVM's calculator, seeding ABI entry/landing-pad defs,
    // exactly as LiveIntervals::computeLiveInRegUnits does during analysis.
    std::set<unsigned> Units;for(auto R:Temps) for(auto U:TRI.regunits(R)) Units.insert(U);
    for(unsigned U:Units) {
      auto &Range=LIS.getRegUnit(U);Range.clear();LiveIntervalCalc Calc;
      Calc.reset(&MF,LIS.getSlotIndexes(),&DomTree,&LIS.getVNInfoAllocator());
      for(auto &MBB:MF) if(&MBB==&MF.front() || MBB.isEHPad())
        for(auto &In:MBB.liveins()) for(auto IU:TRI.regunits(In.PhysReg)) if(IU==U)
          Range.createDeadDef(LIS.getMBBStartIdx(&MBB),LIS.getVNInfoAllocator());
      for(MCRegUnitRootIterator Root(U,&TRI);Root.isValid();++Root)
        for(MCPhysReg R:TRI.superregs_inclusive(*Root)) if(!MRI.reg_empty(R)) Calc.createDeadDefs(Range,R);
      for(MCRegUnitRootIterator Root(U,&TRI);Root.isValid();++Root)
        for(MCPhysReg R:TRI.superregs_inclusive(*Root)) if(!MRI.reg_empty(R)) Calc.extendToUses(Range,MCRegister(R));
    }
  }
  if(Detailed) {
    json::Array TempPlan;
    for(auto &Pn:Plans) for(auto &T:Pn.temps) {
      json::Object M;M["value"]=E.problem.values[T.first].name;M["physical"]=TRI.getName(T.second);
      M["block"]=Pn.S->MI->getParent()->getNumber();TempPlan.push_back(std::move(M));
    }
    Info["instruction_temporaries"]=std::move(TempPlan);
  }
  Info["inserted_stores"]=int64_t(Stores);Info["inserted_reloads"]=int64_t(Loads);Info["temporary_registers_used"]=int64_t(Temps.size());
  publish(Spills?"experimental_spills":"experimental_no_spills","");return true;
}
