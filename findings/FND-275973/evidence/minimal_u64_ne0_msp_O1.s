// minimal_u64_ne0_msp_O1
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -O1 -S probe_minimal.c
	.file	"probe_minimal.c"
.text
	.balign 2
	.global	h
	.type	h, @function
h:
; start of function
; framesize_regs:     12
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          12
; elim ap -> fp       14
; elim fp -> sp       0
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	; end of prologue
	MOV.B	#0, R11
	MOV.B	#0, R5
	MOV.W	R11, R8 { SUB.W	R12, R8
	MOV.B	#1, R7
	CMP.W	R12, R11 { JNE	.L2
	MOV.B	#0, R7
.L2:
	MOV.W	R11, R10 { SUB.W	R13, R10
	MOV.B	#1, R6
	CMP.W	R10, R11 { JLO	.L3
	MOV.B	#0, R6
.L3:
	MOV.W	R10, R9 { SUB.W	R7, R9
	MOV.B	#1, R7
	CMP.W	R9, R10 { JLO	.L4
	MOV.B	#0, R7
.L4:
	BIS.W	R7, R6
	MOV.W	R5, R11 { SUB.W	R14, R11
	MOV.B	#1, R7
	CMP.W	R11, R5 { JLO	.L5
	MOV.B	#0, R7
.L5:
	MOV.W	R11, R10 { SUB.W	R6, R10
	MOV.B	#1, R6
	CMP.W	R10, R11 { JLO	.L6
	MOV.B	#0, R6
.L6:
	BIS.W	R6, R7
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R7, R11
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R14, R10
	BIS.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	; start of epilogue
	BR	#__mspabi_func_epilog_6
	.size	h, .-h
	.balign 2
	.global	o
	.type	o, @function
o:
; start of function
; framesize_regs:     12
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          12
; elim ap -> fp       14
; elim fp -> sp       0
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	; end of prologue
	MOV.B	#0, R11
	MOV.B	#0, R5
	MOV.W	R11, R8 { SUB.W	R12, R8
	MOV.B	#1, R7
	CMP.W	R12, R11 { JNE	.L8
	MOV.B	#0, R7
.L8:
	MOV.W	R11, R10 { SUB.W	R13, R10
	MOV.B	#1, R6
	CMP.W	R10, R11 { JLO	.L9
	MOV.B	#0, R6
.L9:
	MOV.W	R10, R9 { SUB.W	R7, R9
	MOV.B	#1, R7
	CMP.W	R9, R10 { JLO	.L10
	MOV.B	#0, R7
.L10:
	BIS.W	R7, R6
	MOV.W	R5, R11 { SUB.W	R14, R11
	MOV.B	#1, R7
	CMP.W	R11, R5 { JLO	.L11
	MOV.B	#0, R7
.L11:
	MOV.W	R11, R10 { SUB.W	R6, R10
	MOV.B	#1, R6
	CMP.W	R10, R11 { JLO	.L12
	MOV.B	#0, R6
.L12:
	BIS.W	R6, R7
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R7, R11
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R14, R10
	BIS.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	BIS.W	14(R1), R12
	; start of epilogue
	BR	#__mspabi_func_epilog_6
	.size	o, .-o
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
