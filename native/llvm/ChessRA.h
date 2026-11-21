#pragma once
#include "llvm/ADT/STLFunctionalExtras.h"
#include "llvm/CodeGen/Register.h"
namespace llvm {
class MachineFunction;
class MachineRegisterInfo;
class LiveIntervals;
class LiveRegMatrix;
class TargetRegisterInfo;
class VirtRegMap;
class LiveStacks;
class RegisterClassInfo;
// Returns true only after the experimental engine has committed an entire
// supported function. False leaves all allocation assignments untouched.
bool tryChessRA(MachineFunction &, MachineRegisterInfo &, LiveIntervals &,
                LiveRegMatrix &, VirtRegMap &, LiveStacks &, const TargetRegisterInfo &, RegisterClassInfo &,
                function_ref<bool(Register)> ShouldAllocate);
}
