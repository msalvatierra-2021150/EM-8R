"""EM-8R v0.2 assembler: one 16-bit word per instruction, 256-word ROM."""
import argparse
import re
from pathlib import Path

REG = dict(zip(('R0','R1','R2','R3'), range(4)))
RR = dict(zip(('MOV','ADD','SUB','AND','OR','XOR','CMP'), range(2,9)))
BR = dict(zip(('JMP','JZ','JNZ','JC','JNC'), range(9,14)))
EXT = {'ADDI':0xE000,'CMPI':0xE100,'LD':0xE200,'ST':0xE300,'MATCHI':0xF000}

def assemble(source):
    labels, instructions = {}, []
    for line_no, line in enumerate(source.splitlines(),1):
        line = line.split(';',1)[0].strip().upper()
        if ':' in line:
            name,line = map(str.strip,line.split(':',1))
            if not re.fullmatch(r'[A-Z_][A-Z_0-9]*',name) or name in labels or len(instructions)>=256:
                raise ValueError(f'line {line_no}: invalid or duplicate label {name}')
            labels[name]=len(instructions)
        if line: instructions.append((line_no,line))
    if len(instructions)>256: raise ValueError('ROM capacity exceeded')
    def byte(token):
        n = labels[token] if token in labels else int(token,16 if token.startswith('0X') else 2 if token.startswith('0B') else 10)
        if not 0<=n<=255: raise ValueError('8-bit value out of range')
        return n
    words=[]
    for line_no,line in instructions:
        try:
            parts=line.split(None,1); op=parts[0]; args=[a.strip() for a in parts[1].split(',')] if len(parts)>1 else []
            if op=='LDI': op='MOVI'
            count=0 if op in ('NOP','HLT') else 1 if op in BR or op in ('IN','OUT') else 2
            if len(args)!=count: raise ValueError('wrong operand count')
            if op in ('NOP','HLT'): word=0 if op=='NOP' else 0xF300
            elif op in RR: word=(RR[op]<<12)|(REG[args[0]]<<10)|(REG[args[1]]<<8)
            elif op in BR: word=(BR[op]<<12)|byte(args[0])
            elif op in ('IN','OUT'): word=(0xF100 if op=='IN' else 0xF200)|(REG[args[0]]<<10)
            elif op=='MOVI' or op in EXT:
                token=args[1]
                if op in ('LD','ST'):
                    if not (token.startswith('[') and token.endswith(']')): raise ValueError('expected [address]')
                    token=token[1:-1].strip()
                else:
                    if not token.startswith('#'): raise ValueError('expected #immediate')
                    token=token[1:].strip()
                word=(0x1000 if op=='MOVI' else EXT[op])|(REG[args[0]]<<10)|byte(token)
            else: raise ValueError('unknown mnemonic')
            words.append(word)
        except (ValueError,KeyError) as e: raise ValueError(f'line {line_no}: {line}: {e}') from e
    return words+[0]*(256-len(words))

if __name__=='__main__':
    p=argparse.ArgumentParser(); p.add_argument('source',type=Path); p.add_argument('output',type=Path); a=p.parse_args()
    a.output.write_text(''.join(f'{w:04X}\n' for w in assemble(a.source.read_text())))
