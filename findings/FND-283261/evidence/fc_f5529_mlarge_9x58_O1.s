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
	MOVA	R12, R6
	MOVA	R13, R11
	MOV.W	R14, 16(R1)
	MOV.W	16(R1), R14
	MOV.W	R14, R12
	RPT	#15 { RRAX.W	R12
	MOV.W	R12, R7
	MOV.W	R14, R8
	ADD.W	#-1, R8
	MOV.B	#1, R10
	CMP.W	#0, R14 { JNE	.L2
	MOV.B	#0, R10
.L2:
	MOV.W	R12, R15
	ADD.W	#-1, R15
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L3
	MOV.B	#0, R13
.L3:
	ADD.W	R15, R10
	MOV.B	#1, R9
	CMP.W	R15, R10 { JLO	.L4
	MOV.B	#0, R9
.L4:
	BIS.W	R9, R13
	MOV.W	R12, R9
	ADD.W	#-1, R9
	MOV.B	#1, R15
	CMP.W	R7, R9 { JLO	.L5
	MOV.B	#0, R15
.L5:
	ADD.W	R9, R13
	MOV.B	#1, R7
	CMP.W	R9, R13 { JLO	.L6
	MOV.B	#0, R7
.L6:
	BIS.W	R7, R15
	MOV.W	R8, 4(R1)
	MOV.W	R10, 6(R1)
	MOV.W	R13, 8(R1)
	MOV.W	R12, R13
	ADD.W	#-1, R13
	ADD.W	R13, R15
	MOV.W	R15, 10(R1)
	MOV.B	#0, R13
	MOV.B	#0, R8
	MOV.W	R13, R10 { SUB.W	R14, R10
	MOV.B	#1, R7
	CMP.W	R14, R13 { JNE	.L7
	MOV.B	#0, R7
.L7:
	MOV.W	R13, R9 { SUB.W	R12, R9
	MOV.B	#1, R14
	CMP.W	R9, R13 { JLO	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R9, R15 { SUB.W	R7, R15
	MOV.B	#1, R13
	CMP.W	R15, R9 { JLO	.L9
	MOV.B	#0, R13
.L9:
	BIS.W	R13, R14
	MOV.W	R8, R9 { SUB.W	R12, R9
	MOV.B	#1, R13
	CMP.W	R9, R8 { JLO	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R9, R5 { SUB.W	R14, R5
	MOV.B	#1, R14
	CMP.W	R5, R9 { JLO	.L11
	MOV.B	#0, R14
.L11:
	BIS.W	R14, R13
	MOV.W	#0, R4 { SUB.W	R12, R4
	MOV.W	R10, 12(R1)
	MOV.W	R15, 14(R1)
	SUB.W	R13, R4
	MOVA	R6, R12
	MOVA	R11, R14
	ADDA	#72, R6
	MOVA	R6, @R1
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
	AND.W	4(R1), R11
	AND.W	6(R1), R7
	AND.W	8(R1), R9
	AND.W	10(R1), R15
	AND.W	12(R1), R6
	AND.W	14(R1), R8
	AND.W	R5, R10
	AND.W	R4, R13
	BIS.W	R6, R11
	MOV.W	R11, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R13, R15
	MOV.W	R15, -2(R12)
	CMPX.A	@R1, R12 { JNE	.L12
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
