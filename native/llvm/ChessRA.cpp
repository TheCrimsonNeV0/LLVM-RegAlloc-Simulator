// LLVM 21.1.0 adapter. Policy choices live exclusively in ChessPolicy.cpp.
#include "ChessRA.h"
#include "ChessPolicy.h"
#include "llvm/ADT/DenseMap.h"
#include "llvm/CodeGen/LiveIntervals.h"
#include "llvm/CodeGen/LiveRegMatrix.h"
#include "llvm/CodeGen/MachineFunction.h"
#include "llvm/CodeGen/MachineInstr.h"
#include "llvm/CodeGen/MachineRegisterInfo.h"
#include "llvm/CodeGen/MachineFrameInfo.h"
#include "llvm/CodeGen/TargetInstrInfo.h"
#include "llvm/CodeGen/TargetSubtargetInfo.h"
#include "llvm/CodeGen/VirtRegMap.h"
#include "llvm/CodeGen/SlotIndexes.h"
#include "llvm/CodeGen/LiveStacks.h"
#include "llvm/CodeGen/TargetFrameLowering.h"
#include "llvm/CodeGen/RegisterClassInfo.h"
#include "llvm/CodeGen/TargetRegisterInfo.h"
#include "llvm/Support/CommandLine.h"
#include "llvm/Support/ErrorHandling.h"
#include "llvm/Support/Timer.h"
#include "llvm/Pass.h"
#include "llvm/Support/raw_ostream.h"
#include <chrono>
#include <algorithm>
#include <fstream>
#include <cctype>
#include <iterator>
#include <map>
#include <set>
using namespace llvm;
static cl::opt<bool> Enable("chessra-enable", cl::init(false));
static cl::opt<std::string> Trigger("chessra-trigger", cl::init("conflict_triggered"));
static cl::opt<std::string> Risk("chessra-risk", cl::init("sum"));
static cl::opt<int> Depth("chessra-depth", cl::init(2));
static cl::opt<int> Width("chessra-width", cl::init(3));
static cl::opt<int> Quiescence("chessra-quiescence-depth", cl::init(2));
static cl::opt<unsigned long long> GlobalBudget("chessra-global-budget", cl::init(100000));
static cl::opt<unsigned long long> DecisionBudget("chessra-decision-budget", cl::init(10000));
static cl::opt<int> Cap("chessra-eviction-cap", cl::init(2));
static cl::opt<unsigned> Registers("chessra-registers", cl::init(0),
    cl::desc("Limit uniform physical pool (0 uses all common legal candidates)"));
static cl::opt<unsigned> ScratchCount("chessra-spill-scratch", cl::init(0),
    cl::desc("Reserve a fixed common scratch pool outside K for whole-range spill lowering"));
static cl::opt<bool> Report("chessra-report", cl::init(false));
static cl::opt<bool> Trace("chessra-trace", cl::init(false));
static cl::opt<std::string> DumpPrefix("chessra-dump-prefix", cl::init(""));
static cl::opt<bool> Require("chessra-require", cl::init(false),
    cl::desc("Fail instead of delegating an unsupported function to Greedy"));

bool llvm::tryChessRA(MachineFunction &MF, MachineRegisterInfo &MRI,
    LiveIntervals &LIS, LiveRegMatrix &Matrix, VirtRegMap &VRM, LiveStacks &LSS, const TargetRegisterInfo &TRI,
    RegisterClassInfo &RCI, function_ref<bool(Register)> ShouldAllocate) {
  if (!Enable) return false;
  auto Started = std::chrono::steady_clock::now();
  NamedRegionTimer Timer("chessra", "ChessRA preflight, policy and assignment",
                         "regalloc", "Register Allocation", TimePassesIsEnabled);
  auto fallback = [&](StringRef Reason) {
    if (Report) errs() << "CHESSRA function=" << MF.getName()
                       << " status=llvm_fallback reason=" << Reason << '\n';
    if (Require) report_fatal_error(Twine("ChessRA unsupported: ")+Reason);
    return false;
  };
  if (Depth<1 || Width<1 || Quiescence<0 || Cap<0 ||
      (Trigger!="all_decisions" && Trigger!="conflict_triggered") ||
      (Risk!="sum" && Risk!="max")) report_fatal_error("invalid ChessRA configuration");
  if (MF.size()!=1) return fallback("multiple_blocks");
  chessra::Problem P;
  P.config.trigger=Trigger; P.config.risk=Risk;
  P.config.depth=Depth; P.config.width=Width; P.config.quiescence_depth=Quiescence;
  P.config.global_work_budget=GlobalBudget; P.config.decision_work_budget=DecisionBudget;
  // Target equivalence has not been proven. No physical assignments are merged.
  P.config.symmetry_reduction=false; P.cap=Cap;
  DenseMap<Register,int> IDs;
  SmallVector<Register,32> VRegs;
  SmallVector<const TargetRegisterClass *,8> Classes;
  for (unsigned I=0;I<MRI.getNumVirtRegs();++I) {
    Register R=Register::index2VirtReg(I);
    if (MRI.reg_nodbg_empty(R)) continue;
    if (!ShouldAllocate(R)) return fallback("filtered_register_allocation");
    if (!MRI.hasOneDef(R)) return fallback("multiple_or_missing_definitions");
    auto &LI=LIS.getInterval(R);
    if (LI.empty() || LI.hasSubRanges() || !LI.isSpillable()) return fallback("empty_subrange_or_unspillable");
    auto *ThisRC=MRI.getRegClass(R);
    if (llvm::find(Classes,ThisRC)==Classes.end()) Classes.push_back(ThisRC);
    IDs[R]=VRegs.size(); VRegs.push_back(R);
    chessra::Value V; V.name="v"+std::to_string(I); P.values.push_back(std::move(V));
  }
  if (VRegs.empty()) return fallback("no_virtual_registers");
  SmallVector<MachineInstr *,32> OriginalInstructions;
  std::vector<bool> Defined(VRegs.size(),false);
  int Index=0;
  for (auto &MI:MF.front()) {
    if (MI.isDebugInstr()) continue;
    if (MI.isMetaInstruction()) return fallback("non_debug_meta_instruction");
    if (MI.isInlineAsm() || MI.isCall() || MI.isPHI() || MI.isBundled()) return fallback("asm_call_phi_or_bundle");
    chessra::Instruction Ins;
    for (auto &MO:MI.operands()) {
      if (!MO.isReg() || !MO.getReg().isVirtual()) continue;
      if (MO.getSubReg() || MO.isEarlyClobber() || MO.isTied() || MO.isUndef() || MO.isInternalRead())
        return fallback("constrained_virtual_operand");
      auto It=IDs.find(MO.getReg());
      if (It==IDs.end()) return fallback("unmapped_virtual_operand");
      int ID=It->second;
      if (MO.isDef()) {
        if (Ins.dest>=0 || Defined[ID]) return fallback("non_single_definition_instruction");
        Ins.dest=ID;
      }
      if (MO.readsReg()) {
        if (!Defined[ID]) return fallback("use_before_definition");
        Ins.sources.push_back(ID); P.values[ID].uses.push_back(Index); P.values[ID].end=Index;
      }
    }
    if (Ins.dest>=0) {
      Defined[Ins.dest]=true; P.values[Ins.dest].start=P.values[Ins.dest].end=Index;
    }
    OriginalInstructions.push_back(&MI);
    P.program.push_back(std::move(Ins)); ++Index;
  }
  for (bool D:Defined) if (!D) return fallback("missing_definition");
  SmallVector<MCPhysReg,32> Physical;
  for (MCPhysReg R:RCI.getOrder(Classes.front())) {
    bool Legal=true;
    for (auto *Class:Classes) if (!Class->contains(R)) { Legal=false; break; }
    if (!Legal) continue;
    for (Register V:VRegs) if (Matrix.checkInterference(LIS.getInterval(V),R)!=LiveRegMatrix::IK_Free) { Legal=false; break; }
    if (!Legal) continue;
    for (MCPhysReg Previous:Physical) if (TRI.regsOverlap(R,Previous)) return fallback("aliasing_candidate_pool");
    Physical.push_back(R);
  }
  SmallVector<MCPhysReg,8> Scratch;
  if (ScratchCount) {
    if (ScratchCount>=Physical.size()) return fallback("insufficient_common_scratch_pool");
    Scratch.append(Physical.end()-ScratchCount,Physical.end());
    Physical.resize(Physical.size()-ScratchCount);
  }
  if (Registers && Physical.size()>Registers) Physical.resize(Registers);
  if (Physical.empty()) return fallback("no_common_legal_candidates");
  P.k=Physical.size();
  // Exact target liveness determines edges. Instruction spans remain original
  // definition/last-use indices, not SlotIndex distances or spill weights.
  for (unsigned I=0;I<VRegs.size();++I) for (unsigned J=I+1;J<VRegs.size();++J)
    if (LIS.getInterval(VRegs[I]).overlaps(LIS.getInterval(VRegs[J]))) {
      P.values[I].neighbors.push_back(J); P.values[J].neighbors.push_back(I);
    }
  if (!DumpPrefix.empty()) {
    std::string Name=MF.getName().str();
    for (char &C:Name) if (!std::isalnum(static_cast<unsigned char>(C)) && C!='_') C='_';
    std::string Path=DumpPrefix+"."+Name;
    std::ofstream Frozen(Path+".input");
    if (!Frozen) report_fatal_error("cannot open ChessRA input dump");
    chessra::write_problem(Frozen,P);
    std::ofstream Mapping(Path+".mapping.txt");
    if (!Mapping) report_fatal_error("cannot open ChessRA physical mapping dump");
    for (MCPhysReg R:Physical) Mapping<<TRI.getName(R)<<'\n';
    std::ofstream ScratchMap(Path+".scratch.txt");
    if (!ScratchMap) report_fatal_error("cannot open ChessRA scratch mapping dump");
    for (MCPhysReg R:Scratch) ScratchMap<<TRI.getName(R)<<'\n';
  }
  chessra::Engine Engine(std::move(P));
  auto Result=Engine.run();
  unsigned SpillCount=0;
  for (int A:Result.state.assignments) if (A<0) ++SpillCount;
  if (SpillCount && Scratch.empty()) {
    if (Report) errs()<<"CHESSRA policy_executed function="<<MF.getName()
                     <<" speculative_nodes="<<Result.stats.at("speculative_nodes")<<'\n';
    return fallback("whole_range_spill_requires_lowering");
  }
  if (SpillCount) for (unsigned I=0;I<VRegs.size();++I) if (Result.state.assignments[I]<0) {
    auto *RC=MRI.getRegClass(VRegs[I]);
    if (!TRI.getSpillSize(*RC) || TRI.getSpillAlign(*RC)>MF.getSubtarget().getFrameLowering()->getStackAlign())
      return fallback("spill_alignment_requires_frame_extension");
  }
  // Mechanically plan instruction-local temporaries, independent of the search.
  // One scratch per distinct spilled source and a distinct scratch for a spilled
  // destination. All are outside the original-value pool. No new virtual ranges.
  struct SpillPlan { MachineInstr *MI; std::vector<int> sources; int dest=-1; std::map<int,MCPhysReg> temps; };
  std::vector<SpillPlan> Plans;
  unsigned Reloads=0,Stores=0;
  for (unsigned I=0;I<OriginalInstructions.size();++I) {
    auto *MI=OriginalInstructions[I]; const auto &Ins=Engine.problem.program[I];
    SpillPlan Plan; Plan.MI=MI;
    std::set<int> seen;
    for (int S:Ins.sources) if (Result.state.assignments[S]<0 && seen.insert(S).second) Plan.sources.push_back(S);
    if (Ins.dest>=0 && Result.state.assignments[Ins.dest]<0) Plan.dest=Ins.dest;
    std::vector<int> Needed=Plan.sources;
    if (Plan.dest>=0) Needed.push_back(Plan.dest);
    if (Needed.empty()) continue;
    // A spill store cannot follow a terminator, and physical operands must not
    // be clobbered by a reload immediately before the original instruction.
    if (Plan.dest>=0 && MI->isTerminator()) return fallback("terminator_spill_definition");
    std::set<MCPhysReg> Used;
    for (int V:Needed) {
      MCPhysReg Chosen=0;
      for (MCPhysReg R:Scratch) {
        if (Used.count(R)) continue;
        bool Blocked=false;
        for (auto &MO:MI->operands()) if (MO.isReg() && MO.getReg().isPhysical() && MO.getReg() &&
            TRI.regsOverlap(R,MO.getReg())) { Blocked=true; break; }
        if (!Blocked) { Chosen=R; break; }
      }
      if (!Chosen) return fallback("insufficient_instruction_scratch");
      Used.insert(Chosen); Plan.temps[V]=Chosen;
    }
    Reloads+=Plan.sources.size(); Stores+=Plan.dest>=0;
    Plans.push_back(std::move(Plan));
  }
  if (SpillCount) for (auto &MI:MF.front()) if (MI.isDebugInstr())
    for (auto &MO:MI.operands()) if (MO.isReg() && MO.getReg().isVirtual()) {
      auto It=IDs.find(MO.getReg());
      if (It!=IDs.end() && Result.state.assignments[It->second]<0) return fallback("unlowered_debug_spill");
    }
  // Validate every assignment before the first mutation, including conflicts
  // between distinct physical registers through target aliases.
  for (unsigned I=0;I<VRegs.size();++I) {
    if (Result.state.assignments[I]<0) continue;
    MCPhysReg R=Physical[Result.state.assignments[I]];
    if (Matrix.checkInterference(LIS.getInterval(VRegs[I]),R)!=LiveRegMatrix::IK_Free)
      return fallback("precommit_legality");
    for (unsigned J=0;J<I;++J)
      if (Result.state.assignments[J]>=0 && TRI.regsOverlap(R,Physical[Result.state.assignments[J]]) &&
          LIS.getInterval(VRegs[I]).overlaps(LIS.getInterval(VRegs[J])))
        return fallback("precommit_alias_conflict");
  }
  // No target or allocation mutation precedes this point.
  std::vector<int> Slots(VRegs.size(),-1);
  for (unsigned I=0;I<VRegs.size();++I) {
    if (Result.state.assignments[I]<0) Slots[I]=VRM.assignVirt2StackSlot(VRegs[I]);
    else Matrix.assign(LIS.getInterval(VRegs[I]),Physical[Result.state.assignments[I]]);
  }
  auto *TII=MF.getSubtarget().getInstrInfo();
  for (auto &Plan:Plans) {
    auto &MBB=*Plan.MI->getParent();
    for (int S:Plan.sources)
      TII->loadRegFromStackSlot(MBB,Plan.MI->getIterator(),Plan.temps.at(S),Slots[S],MRI.getRegClass(VRegs[S]),&TRI,Register());
    for (auto &MO:Plan.MI->operands()) if (MO.isReg() && MO.getReg().isVirtual()) {
      auto It=IDs.find(MO.getReg());
      if (It==IDs.end() || Result.state.assignments[It->second]>=0) continue;
      MO.setReg(Plan.temps.at(It->second));
      if (MO.isUse()) MO.setIsKill(false);
      if (MO.isDef()) MO.setIsDead(false);
    }
    if (Plan.dest>=0)
      TII->storeRegToStackSlot(MBB,std::next(Plan.MI->getIterator()),Plan.temps.at(Plan.dest),true,
          Slots[Plan.dest],MRI.getRegClass(VRegs[Plan.dest]),&TRI,Register());
  }
  if (SpillCount) {
    Matrix.invalidateVirtRegs();
    for (auto &MI:MF.front()) if (!MI.isMetaInstruction() && !LIS.getSlotIndexes()->hasIndex(MI)) LIS.InsertMachineInstrInMaps(MI);
    for (unsigned I=0;I<VRegs.size();++I) if (Result.state.assignments[I]<0) {
      // Keep each whole-range memory location distinct. Conservative whole-block
      // stack liveness covers dead-definition stores as well as final reloads.
      auto &Stack=LSS.getOrCreateInterval(Slots[I],MRI.getRegClass(VRegs[I]));
      auto *Value=Stack.getNextValue(SlotIndex(),LSS.getVNInfoAllocator());
      Stack.addSegment(LiveRange::Segment(LIS.getMBBStartIdx(&MF.front()),LIS.getMBBEndIdx(&MF.front()),Value));
      LIS.removeInterval(VRegs[I]);
    }
    for (MCPhysReg R:Scratch) LIS.removeAllRegUnitsForPhysReg(R);
  }
  if (Trace) for (auto &D:Result.trace) {
    errs()<<"CHESSRA_TRACE function="<<MF.getName()<<" action="<<D.action
          <<" value="<<Engine.problem.values[D.reg].name<<" physical=";
    if (D.move.physical>=0) errs()<<TRI.getName(Physical[D.move.physical]); else errs()<<"none";
    errs()<<" victims=";
    for (int V:D.move.victims) errs()<<Engine.problem.values[V].name<<',';
    errs()<<'\n';
  }
  auto Elapsed=std::chrono::duration<double>(std::chrono::steady_clock::now()-Started).count();
  if (Report) errs()<<"CHESSRA function="<<MF.getName()<<" status=experimental"
      <<" trigger="<<Trigger<<" risk="<<Risk<<" k="<<Physical.size()
      <<" scratch="<<Scratch.size()<<" spills="<<SpillCount<<" spill_stores="<<Stores<<" spill_reloads="<<Reloads
      <<" classes="<<Classes.size()<<" values="<<VRegs.size()<<" search_invocations="<<Result.stats.at("search_invocations")
      <<" speculative_nodes="<<Result.stats.at("speculative_nodes")
      <<" budget_exhaustions="<<Result.stats.at("budget_exhaustions")
      <<" algorithmic_fallbacks="<<Result.stats.at("fallback_decisions")
      <<" evictions="<<Result.state.evictions<<" retries="<<Result.state.retries
      <<" search_awu="<<Result.work.search_spent<<" seconds="<<Elapsed<<'\n';
  return true;
}
