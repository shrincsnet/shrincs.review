	.file	"fcmov.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     28
; framesize_locals:   18
; framesize_outgoing: 0
; framesize:          46
; elim ap -> fp       32
; elim fp -> sp       18
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSHM.A	#7, R10
	SUBA	#18, R1
	; end of prologue
	MOVA	R13, R10
	MOV.W	R14, 16(R1)
	MOV.W	16(R1), R14
	MOV.W	R14, R13
	RPT	#15 { RRAX.W	R13
	MOV.W	R14, R15
	ADD.W	#-1, R15
	MOV.W	R15, 12(R1)
	MOV.B	#1, R9
	CMP.W	#0, R14 { JNE	.L2
	MOV.B	#0, R9
.L2:
	MOV.W	R13, R15
	ADD.W	#-1, R15
	MOV.B	#1, R8
	CMP.W	#0, R13 { JNE	.L3
	MOV.B	#0, R8
.L3:
	ADD.W	R15, R9
	MOV.W	R9, @R1
	MOV.B	#1, R9
	CMP.W	R15, @R1 { JLO	.L4
	MOV.B	#0, R9
.L4:
	BIS.W	R9, R8
	MOV.B	#1, R9
	CMP.W	R13, R15 { JLO	.L5
	MOV.B	#0, R9
.L5:
	ADD.W	R15, R8
	MOV.W	R8, 2(R1)
	MOV.B	#1, R8
	CMP.W	R15, 2(R1) { JLO	.L6
	MOV.B	#0, R8
.L6:
	BIS.W	R8, R9
	ADD.W	R15, R9
	MOV.W	R9, 10(R1)
	MOV.B	#0, R15
	SUB.W	R14, R15
	MOV.W	R15, 14(R1)
	MOV.B	#1, R15
	CMP.W	#0, R14 { JNE	.L7
	MOV.B	#0, R15
.L7:
	MOV.W	#0, R5 { SUB.W	R13, R5
	MOV.B	#1, R14
	CMP.W	#0, R13 { JNE	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R5, R13
	SUB.W	R15, R13
	MOV.W	R13, 4(R1)
	MOV.B	#1, R13
	CMP.W	4(R1), R5 { JLO	.L9
	MOV.B	#0, R13
.L9:
	BIS.W	R13, R14
	MOV.B	#1, R13
	CMP.W	#0, R5 { JNE	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R5, R4 { SUB.W	R14, R4
	MOV.B	#1, R14
	CMP.W	R4, R5 { JLO	.L11
	MOV.B	#0, R14
.L11:
	BIS.W	R14, R13
	SUB.W	R13, R5
	MOVA	R10, R14
	MOVA	R12, R15
	ADDA	#72, R15
	MOVA	R15, 6(R1)
.L12:
	MOV.W	@R12, R11
	MOV.W	2(R12), R7
	MOV.W	4(R12), R9
	MOV.W	6(R12), R15
	ADDA	#8, R12
	MOV.W	@R14, R6
	MOV.W	2(R14), R8
	MOV.W	4(R14), R10
	MOV.W	6(R14), R13
	ADDA	#8, R14
	AND.W	12(R1), R11
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	10(R1), R15
	AND.W	14(R1), R6
	AND.W	4(R1), R8
	AND.W	R4, R10
	AND.W	R5, R13
	BIS.W	R6, R11
	MOV.W	R11, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R13, R15
	MOV.W	R15, -2(R12)
	CMPX.A	6(R1), R12 { JNE	.L12
	MOV.B	#0, R12
	; start of epilogue
	ADDA	#18, R1
	POPM.A	#7, r10
	RETA
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 1
