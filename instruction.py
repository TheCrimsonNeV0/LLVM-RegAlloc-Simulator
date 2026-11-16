from dataclasses import dataclass
from typing import Optional


@dataclass(frozen=True)
class Instruction:
    opcode: str
    dest: Optional[str]
    sources: tuple[str, ...]

    def __str__(self):
        if self.dest is None:
            return f"{self.opcode} {', '.join(self.sources)}"

        if not self.sources:
            return f"{self.dest} = {self.opcode}"

        return (
            f"{self.dest} = {self.opcode} "
            f"{', '.join(self.sources)}"
        )