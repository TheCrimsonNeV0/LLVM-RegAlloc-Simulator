from pathlib import Path

from instruction import Instruction


# Number of operands expected for each opcode
OPCODES = {
    "INPUT": 1,
    "MOV": 2,
    "ADD": 3,
    "SUB": 3,
    "MUL": 3,
    "OUTPUT": 1,
}


def parse_assembly(file_path: str | Path) -> list[Instruction]:
    program = []

    with open(file_path, "r", encoding="utf-8") as file:
        for line_number, line in enumerate(file, start=1):

            # Remove comments and surrounding whitespace
            line = line.split("#", 1)[0].strip()

            if not line:
                continue

            # Separate opcode from operands
            parts = line.split(maxsplit=1)
            opcode = parts[0].upper()

            if opcode not in OPCODES:
                raise ValueError(
                    f"Line {line_number}: "
                    f"Unknown opcode '{opcode}'"
                )

            operands = []

            if len(parts) > 1:
                operands = [
                    operand.strip()
                    for operand in parts[1].split(",")
                ]

            expected = OPCODES[opcode]

            if len(operands) != expected or any(
                not operand for operand in operands
            ):
                raise ValueError(
                    f"Line {line_number}: {opcode} expects "
                    f"{expected} operand(s), "
                    f"got {len(operands)}"
                )

            if opcode == "OUTPUT":
                instruction = Instruction(
                    opcode=opcode,
                    dest=None,
                    sources=(operands[0],)
                )

            elif opcode == "INPUT":
                instruction = Instruction(
                    opcode=opcode,
                    dest=operands[0],
                    sources=()
                )

            else:
                instruction = Instruction(
                    opcode=opcode,
                    dest=operands[0],
                    sources=tuple(operands[1:])
                )

            program.append(instruction)

    return program