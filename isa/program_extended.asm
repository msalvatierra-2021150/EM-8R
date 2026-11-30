; Every new instruction executes; legacy integration test remains separate.
LDI R0, #255
ADDI R0, #2      ; R0=1, carry=1
CMPI R0, #1      ; Z=1,C=1,N=0
JZ STORE
HLT              ; failure path
STORE: ST R0, [0x21]
LD R1, [0x21]
MATCHI R1, #1    ; R1=1
MATCHI R0, #2    ; R0=0
IN R2            ; external 0xA5
OUT R2
HLT
MOVI R3, #99     ; must not execute
