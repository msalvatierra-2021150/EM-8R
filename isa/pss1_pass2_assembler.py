
OPCODES = {
    "NOP":    0x00,
    "LDI":    0x01,
    "LD":     0x02,
    "ST":     0x03,
    "MOV":    0x04,
    "ADD":    0x05,
    "SUB":    0x06,
    "AND":    0x07,
    "OR":     0x08,
    "XOR":    0x09,
    "CMP":    0x0A,
    "JMP":    0x0B,
    "JZ":     0x0C,
    "JNZ":    0x0D,
    "JC":     0x0E,
    "IN":     0x0F,
    "OUT":    0x10,
    "HLT":    0x11,
    "ADDI":   0x12,
    "CMPI":   0x13,
    "MATCHI": 0x14,
    "JNC":    0x15,
    "MOVI":   0x16,
}


# El formato de las instrucciones

FORMATS = {
    "NOP": "N",
    "LDI": "I",
    "LD": "I",
    "ST": "I",
    "MOV": "R",
    "ADD": "R",
    "SUB": "R",
    "AND": "R",
    "OR": "R",
    "XOR": "R",
    "CMP": "R",
    "MOVI": "I",
    "JMP": "J",
    "JZ": "J",
    "JNZ": "J",
    "JC": "J",
    "JNC": "J",
    "IN": "P",
    "OUT": "P",
    "HLT": "N",
    "ADDI": "I",
    "CMPI": "I",
    "MATCHI": "I"
}


# Encodificador de los registros (2 bits)

REGISTERS = {
    "R0": 0b00,
    "R1": 0b01,
    "R2": 0b10,
    "R3": 0b11
}


import argparse
import re
from pathlib import Path


# PASS 1


def read_assembly(filename):

    file_path = Path(__file__).parent / filename
    return parse_source(file_path.read_text(encoding="utf-8-sig"))


def parse_source(source):
    instructions = []
    for line_number, line in enumerate(source.splitlines(), start=1):
        line = line.split(";", 1)[0].strip()
        if line:
            instructions.append((line_number, line))
    return instructions


def pass_one(instructions):

    symbol_table = {}
    instruction_list = []

    address = 0

    for line_number, line in instructions:

        # revisa si ya hay un label en la linea, si es asi lo guarda
        if ":" in line:

            label, remaining = line.split(":", 1)

            label = label.strip().upper()

            if not re.fullmatch(r"[A-Z_][A-Z_0-9]*", label):
                raise ValueError(f"Line {line_number}: Invalid label {label}")
            if address >= 256:
                raise ValueError(f"Line {line_number}: Label outside ROM")

            if label in symbol_table:
                raise ValueError(
                    f"Line {line_number}: Duplicate label {label}"
                )

            symbol_table[label] = address

            line = remaining.strip()

        # esta parte es donde guarda el registro en la direccion
        if line:

            if address >= 256:
                raise ValueError(
                    "Program exceeds 256 instructions"
                )

            instruction_list.append(
                (address, line_number, line)
            )

            address += 1

    return symbol_table, instruction_list



# PASS 2


def parse_register(register):

    register = register.strip().upper()

    if register not in REGISTERS:
        raise ValueError(f"Invalid register: {register}")

    return REGISTERS[register]


def parse_number(value):

    value = value.strip()

    try:
        return int(value, 0)

    except ValueError:
        raise ValueError(f"Invalid number: {value}")


def parse_immediate(value):

    value = value.strip()

    if not value.startswith("#"):
        raise ValueError("Immediate values must start with #")

    number = parse_number(value[1:])

    if number < -128 or number > 255:
        raise ValueError(f"Immediate out of range: {number}")

    return number & 0xFF


def parse_memory_address(value):

    value = value.strip()

    if not (value.startswith("[") and value.endswith("]")):
        raise ValueError("Memory address must use [address]")

    address = parse_number(value[1:-1])

    if address < 0 or address > 255:
        raise ValueError(f"Memory address out of range: {address}")

    return address


def parse_jump_target(value, symbol_table):

    value = value.strip().upper()

    if value in symbol_table:
        target = symbol_table[value]
    else:
        target = parse_number(value)

    if target < 0 or target > 255:
        raise ValueError(f"Jump target out of range: {target}")

    return target



# Instruction Encoder


def encode_instruction(line, symbol_table):

    parts = line.strip().split(None, 1)

    if not parts:
        raise ValueError("Empty instruction")

    mnemonic = parts[0].upper()

    if mnemonic not in OPCODES:
        raise ValueError(f"Unknown instruction: {mnemonic}")

    opcode = OPCODES[mnemonic]

    instruction_format = FORMATS[mnemonic]

    if len(parts) == 1:
        operands = []

    else:
        operands = [x.strip() for x in parts[1].split(",")]

   
    # R FORMAT
  

    if instruction_format == "R":

        if len(operands) != 2:
            raise ValueError(f"{mnemonic} requires two registers")

        rd = parse_register(operands[0])

        rs = parse_register(operands[1])

        machine_code = (
            (opcode << 11) |
            (rd << 9) |
            (rs << 7)
        )


    # I FORMAT


    elif instruction_format == "I":

        if len(operands) != 2:
            raise ValueError(f"{mnemonic} requires two operands")

        rd = parse_register(operands[0])

        if mnemonic in ("LD", "ST"):

            value = parse_memory_address(operands[1])

        else:

            value = parse_immediate(operands[1])

        machine_code = (
            (opcode << 11) |
            (rd << 9) |
            value
        )

    
    # J FORMAT
  

    elif instruction_format == "J":

        if len(operands) != 1:
            raise ValueError(f"{mnemonic} requires one target")

        target = parse_jump_target(
            operands[0],
            symbol_table
        )

        machine_code = (
            (opcode << 11) |
            target
        )

   
    # P FORMAT


    elif instruction_format == "P":

        if len(operands) != 1:
            raise ValueError(f"{mnemonic} requires one register")

        rd = parse_register(operands[0])

        machine_code = (
            (opcode << 11) |
            (rd << 9)
        )

    # N FORMAT
   

    elif instruction_format == "N":

        if len(operands) != 0:
            raise ValueError(f"{mnemonic} takes no operands")

        machine_code = opcode << 11

    else:

        raise ValueError(f"Unsupported format: {instruction_format}")

    return machine_code



# PASS 2
# Encode all instructions


def pass_two(instruction_list, symbol_table):

    machine_code_list = []

    for address, line_number, instruction in instruction_list:

        try:

            machine_code = encode_instruction(
                instruction,
                symbol_table
            )

            machine_code_list.append(
                (address, line_number, instruction, machine_code)
            )

        except ValueError as error:

            raise ValueError(
                f"Line {line_number}: {error}"
            )

    return machine_code_list



# ROM output: 256 words, one 16-bit hexadecimal word per line.
def assemble(source):
    symbols, instructions = pass_one(parse_source(source))
    words = [code for _, _, _, code in pass_two(instructions, symbols)]

    halt_word = OPCODES["HLT"] << 11

    return words + [halt_word] * (256 - len(words))


def main():
    parser = argparse.ArgumentParser(description="EM-8R 5-bit opcode assembler")
    parser.add_argument("source", nargs="?", type=Path,
                        default=Path(__file__).resolve().with_name("program_user.asm"))
    parser.add_argument("output", nargs="?", type=Path,
                        default=Path(__file__).resolve().parent.parent / "mem" / "program_isa.hex",
                        help="256-word .hex output (default: mem/program_isa.hex)")
    args = parser.parse_args()
    try:
        source = args.source.read_text(encoding="utf-8-sig")
        symbols, instructions = pass_one(parse_source(source))
        machine_codes = pass_two(instructions, symbols)
        print("EM-8R ASSEMBLER LISTING")
        print("ADDRESS   ASSEMBLY INSTRUCTION        MACHINE CODE")
        print("--------------------------------------------------")
        for address, line_number, instruction, code in machine_codes:
            print(f"{address:02X}        {instruction:<28}{code:04X}")
        words = [code for _, _, _, code in machine_codes]

        # Fill unused instruction memory with HLT
        halt_word = OPCODES["HLT"] << 11
        words += [halt_word] * (256 - len(words))
        if args.output.resolve() == args.source.resolve():
            raise ValueError("Output must not overwrite the assembly source")
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text("".join(f"{word:04X}\n" for word in words),
                               encoding="ascii")
        print(f"Wrote {len(words)} words to {args.output}")
    except (ValueError, OSError) as error:
        parser.exit(1, f"Assembler error: {error}\n")


if __name__ == "__main__":
    main()
