	.file	"fcmov.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     12
; framesize_locals:   2
; framesize_outgoing: 0
; framesize:          14
; elim ap -> fp       14
; elim fp -> sp       2
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	SUB.W	#2, R1
	; end of prologue
	MOV.W	R12, R7
	MOV.W	R14, @R1
	MOV.W	@R1, R14
	BIT.W	#0x8000, R14 { SUBC.W	R15, R15 { INV.W	R15, R15
	MOV.W	R14, R5
	ADD	#-1, R5 ; cy
	MOV.W	R15, R6
	ADDC	#-1, R6
	MOV.B	#0, R8
	MOV.B	#0, R9
	SUB	R14, R8 { SUBC	R15, R9
	MOV.W	R12, R14
	ADD.W	#84, R7
.L2:
	MOV.W	@R14, R10
	MOV.W	2(R14), R11
	ADD.W	#4, R14
	MOV.W	@R13, R12
	MOV.W	2(R13), R15
	ADD.W	#4, R13
	AND.W	R5, R10
	AND.W	R6, R11
	AND.W	R8, R12
	AND.W	R9, R15
	BIS.W	R12, R10
	MOV.W	R10, -4(R14)
	BIS.W	R15, R11
	MOV.W	R11, -2(R14)
	CMP.W	R7, R14 { JNE	.L2
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#2, R1
	BR	#__mspabi_func_epilog_6
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
