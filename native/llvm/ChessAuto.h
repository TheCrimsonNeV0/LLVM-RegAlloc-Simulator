#pragma once
#include "llvm/ADT/STLFunctionalExtras.h"
#include "llvm/CodeGen/Register.h"
namespace llvm {
class MachineFunction; class MachineRegisterInfo; class LiveIntervals; class LiveRegMatrix;
class VirtRegMap; class LiveStacks; class TargetRegisterInfo; class RegisterClassInfo;
class MachineBlockFrequencyInfo; class MachineDominatorTree;
bool tryChessAuto(MachineFunction &,MachineRegisterInfo &,LiveIntervals &,LiveRegMatrix &,
                  VirtRegMap &,LiveStacks &,const TargetRegisterInfo &,RegisterClassInfo &,
                  const MachineBlockFrequencyInfo &,MachineDominatorTree &,function_ref<bool(Register)>);
}
