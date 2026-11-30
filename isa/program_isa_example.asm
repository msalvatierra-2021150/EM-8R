; EM-8R ISA v0.1 DEMONSTRATION PROGRAM for fetch/decode only.
; Each line is one 16-bit word at the corresponding ROM address.
; The control unit is NOT connected yet, so branches in ROM won't execute.
; Address  Hex   Assembly / comment
; 00       1005
NOP
 LDI R0, #5
; 01      0805 
LD R1, [0x20]
; 02       1220
ST R0, [0x21]
; 03       1821
MOV R2, R0
; 04       2400
ADD R0, R1
; 05       2880
SUB  R0, R1
; 06       3080
AND  R0, R1
; 07       3880
OR R0, R1
; 08       4080
XOR R0, R1
; 09       4880
CMP R0, R1 
; 0A       5080
JMP LOOP 
; 0B       5815
JZ LOOP
; 0C       6015
JNZ LOOP 
; 0D       6815
JC LOOP
; 0E       7015
IN R0
; 0F       7800
OUT R0
; 10       8000
 HLT
; 11       8800
ADDI R0, #10
; 12       900A
CMPI R0, #5
; 13       9805
MATCHI R0, #5
; 14       A005
MOVI R3, #5
; 15       AB05

LOOP:
NOP
HLT
; Remaining addresses default to NOP (0000).
