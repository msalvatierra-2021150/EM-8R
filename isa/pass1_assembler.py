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
    "MATCHI": 0x14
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
    "JMP": "J",
    "JZ": "J",
    "JNZ": "J",
    "JC": "J",
    "IN": "P",
    "OUT": "P",
    "HLT": "N",
    "ADDI": "I",
    "CMPI": "I",
    "MATCHI": "I"
}


# Encodificador de las registradoras (2 bits)

REGISTERS = {
    "R0": 0b00,
    "R1": 0b01,
    "R2": 0b10,
    "R3": 0b11
}

print("EM-8R ASSEMBLER IS RUNNING!")

from pathlib import Path


def read_assembly(filename):

    instructions = []

    file_path = Path(__file__).parent / filename

    with open(file_path, "r") as file:

        for line_number, line in enumerate(file, start=1):

            # Este sirve para remover espacios en blanco
            line = line.split(";")[0].strip()

            # Ignora lineas vacias 
            if not line:
                continue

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

            if label in symbol_table:
                raise ValueError(
                    f"Line {line_number}: Duplicate label {label}"
                )

            symbol_table[label] = address

            line = remaining.strip()

        # esta parte es donde guarda el registro en la direcciom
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

if __name__ == "__main__":

    print("STEP 1: Python started")

    source = read_assembly("program.asm")

    print("STEP 2: Assembly file loaded")

    symbols, instructions = pass_one(source)

    print("\nSYMBOL TABLE")
    print(symbols)

    print("\nINSTRUCTION LIST")

    for address, line_number, instruction in instructions:
        print(f"{address:02X} : {instruction}")

    input("\nPress ENTER to close...")
