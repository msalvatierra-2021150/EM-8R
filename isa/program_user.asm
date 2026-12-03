; Add 5 + 3, store and reload, verify result, then output it.
MOVI R0, #5
MOVI R1, #3
ADD R0, R1
ST R0, [0x20]
LD R2, [0x20]
CMPI R2, #8
JNZ FAIL
OUT R2
HLT
FAIL:
MOVI R3, #0xFF
OUT R3
HLT
