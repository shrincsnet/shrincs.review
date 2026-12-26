// minimal_u64_ne0_msp_Os
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -Os -S probe_minimal.c
	.file	"probe_minimal.c"
.text
	.balign 2
	.global	h
	.type	h, @function
h:
; start of function
; framesize_regs:     10
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          10
; elim ap -> fp       12
; elim fp -> sp       0
; saved regs: R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	; end of prologue
	MOV.W	#0, R8 { SUB.W	R12, R8
	MOV.B	#1, R10
	CMP.W	#0, R12 { JNE	.L2
	MOV.B	#0, R10
.L2:
	MOV.W	#0, R7 { SUB.W	R13, R7
	MOV.B	#1, R11
	CMP.W	#0, R13 { JNE	.L3
	MOV.B	#0, R11
.L3:
	MOV.W	R7, R9 { SUB.W	R10, R9
	MOV.B	#1, R10
	CMP.W	R9, R7 { JLO	.L4
	MOV.B	#0, R10
.L4:
	BIS.W	R10, R11
	MOV.W	#0, R6 { SUB.W	R14, R6
	MOV.B	#1, R7
	CMP.W	#0, R14 { JNE	.L5
	MOV.B	#0, R7
.L5:
	MOV.W	R6, R10 { SUB.W	R11, R10
	MOV.B	#1, R11
	CMP.W	R10, R6 { JLO	.L6
	MOV.B	#0, R11
.L6:
	BIS.W	R11, R7
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R7, R11
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R14, R10
	BIS.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	; start of epilogue
	BR	#__mspabi_func_epilog_5
	.size	h, .-h
	.balign 2
	.global	o
	.type	o, @function
o:
; start of function
; framesize_regs:     10
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          10
; elim ap -> fp       12
; elim fp -> sp       0
; saved regs: R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	; end of prologue
	MOV.W	#0, R8 { SUB.W	R12, R8
	MOV.B	#1, R10
	CMP.W	#0, R12 { JNE	.L8
	MOV.B	#0, R10
.L8:
	MOV.W	#0, R7 { SUB.W	R13, R7
	MOV.B	#1, R11
	CMP.W	#0, R13 { JNE	.L9
	MOV.B	#0, R11
.L9:
	MOV.W	R7, R9 { SUB.W	R10, R9
	MOV.B	#1, R10
	CMP.W	R9, R7 { JLO	.L10
	MOV.B	#0, R10
.L10:
	BIS.W	R10, R11
	MOV.W	#0, R6 { SUB.W	R14, R6
	MOV.B	#1, R7
	CMP.W	#0, R14 { JNE	.L11
	MOV.B	#0, R7
.L11:
	MOV.W	R6, R10 { SUB.W	R11, R10
	MOV.B	#1, R11
	CMP.W	R10, R6 { JLO	.L12
	MOV.B	#0, R11
.L12:
	BIS.W	R11, R7
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R7, R11
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R14, R10
	BIS.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	BIS.W	12(R1), R12
	; start of epilogue
	BR	#__mspabi_func_epilog_5
	.size	o, .-o
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
