// msp430_elf_gcc_9.3.1_msp430g2553_O1
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -O1
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.file	"probe2.c"
.text
	.balign 2
	.type	p521_sc_gte_n, @function
p521_sc_gte_n:
; start of function
; framesize_regs:     14
; framesize_locals:   24
; framesize_outgoing: 0
; framesize:          38
; elim ap -> fp       16
; elim fp -> sp       24
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#24, R1
	; end of prologue
	MOV.W	R12, R7
	MOV.W	#p521_sc_n, R4
	MOV.B	#0, R12
	MOV.B	#0, R13
	MOV.B	#0, R10
	MOV.B	#1, R5
	MOV.W	R4, R6
	MOV.W	R10, R14
	BR	#.L22
.L21:
	BIS.W	R14, R13
	ADD.W	22(R1), R11
	ADD.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R15, R10
	CMP.W	#p521_sc_n+72, R6 { JEQ	.L24
.L22:
	MOV.W	@R7, @R1
	MOV.W	2(R7), 2(R1)
	MOV.W	4(R7), 4(R1)
	MOV.W	6(R7), 16(R1)
	ADD.W	#8, R7
	MOV.W	@R6, 6(R1)
	MOV.W	2(R6), 8(R1)
	MOV.W	4(R6), 18(R1)
	MOV.W	6(R6), 20(R1)
	ADD.W	#8, R6
	MOV.W	2(R1), R15
	MOV.W	@R1, R4
	SUB.W	R12, R4
	MOV.W	R5, R12
	CMP.W	R4, @R1 { JLO	.L2
	MOV.B	#0, R12
.L2:
	MOV.W	2(R1), R9
	SUB.W	R13, R9
	MOV.B	#1, R8
	CMP.W	R9, R15 { JLO	.L3
	MOV.B	#0, R8
.L3:
	MOV.W	R9, R13 { SUB.W	R12, R13
	MOV.W	R5, R12
	CMP.W	R13, R9 { JLO	.L4
	MOV.B	#0, R12
.L4:
	BIS.W	R12, R8
	MOV.W	R13, R9
	MOV.W	#0, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	MOV.B	#0, R12
	CMP.W	R15, R12 { JLO	.L5
	MOV.B	#0, R14
.L5:
	MOV.W	R15, R12 { SUB.W	R8, R12
	MOV.W	R5, R8
	CMP.W	R12, R15 { JLO	.L6
	MOV.B	#0, R8
.L6:
	BIS.W	R8, R14
	MOV.W	R12, R15
	MOV.W	#0, R11 { SUB.W	R10, R11
	SUB.W	R14, R11
	MOV.W	R4, R8 { SUB.W	6(R1), R8
	MOV.W	R5, R10
	CMP.W	R8, R4 { JLO	.L7
	MOV.B	#0, R10
.L7:
	SUB.W	8(R1), R13
	MOV.B	#1, R14
	CMP.W	R13, R9 { JLO	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R13, R9 { SUB.W	R10, R9
	MOV.W	R5, R10
	CMP.W	R9, R13 { JLO	.L9
	MOV.B	#0, R10
.L9:
	BIS.W	R10, R14
	MOV.B	#1, R13
	CMP.W	R12, R15 { JLO	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R12, R10 { SUB.W	R14, R10
	MOV.W	R5, R14
	CMP.W	R10, R12 { JLO	.L11
	MOV.B	#0, R14
.L11:
	BIS.W	R14, R13
	SUB.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R12, 10(R1)
	MOV.W	R13, 12(R1)
	MOV.W	R14, 14(R1)
	MOV.W	R15, 22(R1)
	MOV.W	@R1, R8
	MOV.W	2(R1), R9
	MOV.W	4(R1), R10
	MOV.W	16(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R4
	MOV.W	R13, @R1
	MOV.W	R14, 2(R1)
	MOV.W	R15, 4(R1)
	MOV.W	6(R1), R8
	MOV.W	8(R1), R9
	MOV.W	18(R1), R10
	MOV.W	20(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R4, R8 { SUB.W	R12, R8
	MOV.W	R5, R9
	CMP.W	R8, R4 { JLO	.L12
	MOV.B	#0, R9
.L12:
	MOV.W	@R1, R12
	SUB.W	R13, R12
	MOV.B	#1, R10
	CMP.W	R12, @R1 { JLO	.L13
	MOV.B	#0, R10
.L13:
	MOV.W	R12, R13 { SUB.W	R9, R13
	MOV.W	R5, R9
	CMP.W	R13, R12 { JLO	.L14
	MOV.B	#0, R9
.L14:
	BIS.W	R9, R10
	MOV.W	2(R1), R9
	SUB.W	R14, R9
	MOV.B	#1, R14
	CMP.W	R9, 2(R1) { JLO	.L15
	MOV.B	#0, R14
.L15:
	MOV.W	R9, R12 { SUB.W	R10, R12
	MOV.W	R5, R10
	CMP.W	R12, R9 { JLO	.L16
	MOV.B	#0, R10
.L16:
	BIS.W	R10, R14
	MOV.W	4(R1), R11
	SUB.W	R15, R11
	SUB.W	R14, R11
	ADD.W	10(R1), R8
	MOV.W	R5, R9
	CMP.W	10(R1), R8 { JLO	.L17
	MOV.B	#0, R9
.L17:
	ADD.W	12(R1), R13
	MOV.B	#1, R10
	CMP.W	12(R1), R13 { JLO	.L18
	MOV.B	#0, R10
.L18:
	ADD.W	R13, R9
	MOV.W	R5, R14
	CMP.W	R13, R9 { JLO	.L19
	MOV.B	#0, R14
.L19:
	BIS.W	R14, R10
	ADD.W	14(R1), R12
	MOV.B	#1, R13
	CMP.W	14(R1), R12 { JLO	.L20
	MOV.B	#0, R13
.L20:
	ADD.W	R12, R10
	MOV.W	R5, R14
	CMP.W	R12, R10 { JLO	.L21
	MOV.B	#0, R14
	BR	#.L21
.L24:
	MOV.B	#1, R13
	SUB.W	R12, R13
	MOV.W	R13, R12
	; start of epilogue
	ADD.W	#24, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_gte_n, .-p521_sc_gte_n
	.balign 2
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
; start of function
; framesize_regs:     14
; framesize_locals:   58
; framesize_outgoing: 0
; framesize:          72
; elim ap -> fp       16
; elim fp -> sp       58
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#58, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R13, R9
	MOV.W	R14, 56(R1)
	MOV.W	56(R1), 42(R1)
	MOV.W	42(R1), R12
	CALL	#__mspabi_srai_15
	MOV.W	R12, 40(R1)
	MOV.W	R12, 44(R1)
	MOV.W	R12, R7
	MOV.B	#0, R6
	MOV.B	#0, R15
	MOV.W	R6, R5 { SUB.W	42(R1), R5
	MOV.B	#1, R14
	CMP.W	42(R1), R6 { JNE	.L26
	MOV.B	#0, R14
.L26:
	MOV.W	R6, R13 { SUB.W	40(R1), R13
	MOV.B	#1, R12
	CMP.W	R13, R6 { JLO	.L27
	MOV.B	#0, R12
.L27:
	MOV.W	R13, R6 { SUB.W	R14, R6
	MOV.B	#1, R14
	CMP.W	R6, R13 { JLO	.L28
	MOV.B	#0, R14
.L28:
	BIS.W	R14, R12
	MOV.W	R15, R13 { SUB.W	40(R1), R13
	MOV.B	#1, R14
	CMP.W	R13, R15 { JLO	.L29
	MOV.B	#0, R14
.L29:
	MOV.W	R13, R15 { SUB.W	R12, R15
	MOV.B	#1, R12
	CMP.W	R15, R13 { JLO	.L30
	MOV.B	#0, R12
.L30:
	BIS.W	R12, R14
	MOV.W	R5, 46(R1)
	MOV.W	R6, 48(R1)
	MOV.W	R15, 50(R1)
	MOV.B	#0, R12
	SUB.W	40(R1), R12
	SUB.W	R14, R12
	MOV.W	R12, 52(R1)
	MOV.W	R9, 6(R1)
	MOV.W	#p521_sc_n, @R1
	MOV.W	R10, 8(R1)
	MOV.W	#0, 10(R1)
	MOV.W	#0, 16(R1)
	MOV.W	#0, 18(R1)
	MOV.W	#0, 32(R1)
	MOV.W	#-1, R12
	MOV.W	42(R1), R8
	ADD.W	R12, R8
	MOV.W	R8, 34(R1)
	MOV.W	40(R1), R10
	ADD.W	R12, R10
	MOV.W	R10, 22(R1)
	MOV.W	44(R1), R13
	ADD.W	R12, R13
	MOV.W	R13, 24(R1)
	ADD.W	R12, R7
	MOV.W	R7, 54(R1)
	BR	#.L56
.L55:
	BIS.W	R6, R10
	ADD.W	54(R1), R10
	MOV.W	34(R1), R6
	AND.W	12(R1), R6
	AND.W	14(R1), R7
	AND.W	26(R1), R9
	AND.W	28(R1), R10
	BIS.W	R6, R12
	MOV.W	8(R1), R8
	MOV.W	R12, @R8
	BIS.W	R7, R13
	MOV.W	R13, 2(R8)
	BIS.W	R9, R14
	MOV.W	R14, 4(R8)
	BIS.W	R10, R15
	MOV.W	R15, 6(R8)
	ADD.W	#8, R8
	MOV.W	R8, 8(R1)
	CMP.W	#p521_sc_n+72, @R1 { JEQ	.L58
.L56:
	MOV.W	6(R1), R8
	MOV.W	@R8, 12(R1)
	MOV.W	2(R8), 14(R1)
	MOV.W	4(R8), 26(R1)
	MOV.W	6(R8), 28(R1)
	ADD.W	#8, R8
	MOV.W	R8, 6(R1)
	MOV.W	@R1, R10
	MOV.W	@R10, R4
	MOV.W	2(R10), 2(R1)
	MOV.W	4(R10), 36(R1)
	MOV.W	6(R10), 38(R1)
	ADD.W	#8, R10
	MOV.W	R10, @R1
	MOV.W	14(R1), R13
	MOV.W	12(R1), R7
	SUB.W	10(R1), R7
	MOV.B	#1, R12
	CMP.W	R7, 12(R1) { JLO	.L31
	MOV.B	#0, R12
.L31:
	MOV.W	14(R1), R14
	SUB.W	16(R1), R14
	MOV.B	#1, R9
	CMP.W	R14, R13 { JLO	.L32
	MOV.B	#0, R9
.L32:
	MOV.W	R14, R13 { SUB.W	R12, R13
	MOV.B	#1, R12
	CMP.W	R13, R14 { JLO	.L33
	MOV.B	#0, R12
.L33:
	BIS.W	R12, R9
	MOV.W	R13, R14
	MOV.B	#0, R15
	SUB.W	18(R1), R15
	MOV.B	#1, R10
	MOV.B	#0, R12
	CMP.W	R15, R12 { JLO	.L34
	MOV.B	#0, R10
.L34:
	MOV.W	R15, R12 { SUB.W	R9, R12
	MOV.B	#1, R9
	CMP.W	R12, R15 { JLO	.L35
	MOV.B	#0, R9
.L35:
	BIS.W	R9, R10
	MOV.W	R12, R15
	MOV.B	#0, R9
	SUB.W	32(R1), R9
	SUB.W	R10, R9
	MOV.W	R7, R8
	SUB.W	R4, R8
	MOV.W	R8, 20(R1)
	MOV.B	#1, R6
	CMP.W	R8, R7 { JLO	.L36
	MOV.B	#0, R6
.L36:
	SUB.W	2(R1), R13
	MOV.B	#1, R10
	CMP.W	R13, R14 { JLO	.L37
	MOV.B	#0, R10
.L37:
	MOV.W	R13, R7 { SUB.W	R6, R7
	MOV.B	#1, R14
	CMP.W	R7, R13 { JLO	.L38
	MOV.B	#0, R14
.L38:
	BIS.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R12, R15 { JLO	.L39
	MOV.B	#0, R14
.L39:
	MOV.W	R12, R13
	SUB.W	R10, R13
	MOV.W	R13, 4(R1)
	MOV.B	#1, R13
	CMP.W	4(R1), R12 { JLO	.L40
	MOV.B	#0, R13
.L40:
	BIS.W	R13, R14
	SUB.W	R14, R9
	MOV.W	R9, 16(R1)
	MOV.W	R7, 30(R1)
	MOV.W	12(R1), R8
	MOV.W	14(R1), R9
	MOV.W	26(R1), R10
	MOV.W	28(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 18(R1)
	MOV.W	R4, R8
	MOV.W	2(R1), R9
	MOV.W	36(R1), R10
	MOV.W	38(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R5, R8
	SUB.W	R12, R8
	MOV.W	R8, 10(R1)
	MOV.B	#1, R12
	CMP.W	R8, R5 { JLO	.L41
	MOV.B	#0, R12
.L41:
	MOV.W	R6, R4 { SUB.W	R13, R4
	MOV.B	#1, R13
	CMP.W	R4, R6 { JLO	.L42
	MOV.B	#0, R13
.L42:
	MOV.W	R4, R10
	SUB.W	R12, R10
	MOV.W	R10, 2(R1)
	MOV.B	#1, R12
	CMP.W	R10, R4 { JLO	.L43
	MOV.B	#0, R12
.L43:
	BIS.W	R12, R13
	MOV.W	2(R1), R4
	MOV.W	R7, R5 { SUB.W	R14, R5
	MOV.B	#1, R12
	CMP.W	R5, R7 { JLO	.L44
	MOV.B	#0, R12
.L44:
	MOV.W	R5, R7 { SUB.W	R13, R7
	MOV.B	#1, R13
	CMP.W	R7, R5 { JLO	.L45
	MOV.B	#0, R13
.L45:
	BIS.W	R13, R12
	MOV.W	R7, R5
	MOV.W	18(R1), R6
	SUB.W	R15, R6
	SUB.W	R12, R6
	MOV.W	20(R1), R8
	MOV.W	30(R1), R9
	MOV.W	4(R1), R10
	MOV.W	16(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	ADD.W	10(R1), R12
	MOV.W	R12, 4(R1)
	MOV.B	#1, R10
	CMP.W	10(R1), R12 { JLO	.L46
	MOV.B	#0, R10
.L46:
	ADD.W	2(R1), R13
	MOV.B	#1, R12
	CMP.W	R4, R13 { JLO	.L47
	MOV.B	#0, R12
.L47:
	MOV.W	R10, R4
	ADD.W	R13, R4
	MOV.B	#1, R10
	CMP.W	R13, R4 { JLO	.L48
	MOV.B	#0, R10
.L48:
	BIS.W	R10, R12
	ADD.W	R7, R14
	MOV.B	#1, R7
	CMP.W	R5, R14 { JLO	.L49
	MOV.B	#0, R7
.L49:
	MOV.W	R12, R5
	ADD.W	R14, R5
	MOV.B	#1, R12
	CMP.W	R14, R5 { JLO	.L50
	MOV.B	#0, R12
.L50:
	BIS.W	R12, R7
	ADD.W	R6, R15
	ADD.W	R15, R7
	MOV.W	4(R1), R8
	MOV.W	R4, R9
	MOV.W	R5, R10
	MOV.W	R7, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 10(R1)
	MOV.W	R13, 16(R1)
	MOV.W	R14, 18(R1)
	MOV.W	R15, 32(R1)
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	20(R1), R12
	BIS.W	30(R1), R13
	AND.W	46(R1), R12
	AND.W	48(R1), R13
	AND.W	50(R1), R14
	AND.W	52(R1), R15
	MOV.B	#1, R7
	CMP.W	42(R1), 34(R1) { JLO	.L51
	MOV.B	#0, R7
.L51:
	MOV.B	#1, R9
	CMP.W	40(R1), 22(R1) { JLO	.L52
	MOV.B	#0, R9
.L52:
	ADD.W	22(R1), R7
	MOV.B	#1, R10
	CMP.W	22(R1), R7 { JLO	.L53
	MOV.B	#0, R10
.L53:
	BIS.W	R10, R9
	MOV.B	#1, R10
	CMP.W	44(R1), 24(R1) { JLO	.L54
	MOV.B	#0, R10
.L54:
	ADD.W	24(R1), R9
	MOV.B	#1, R6
	CMP.W	24(R1), R9 { JLO	.L55
	MOV.B	#0, R6
	BR	#.L55
.L58:
	; start of epilogue
	ADD.W	#58, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.global	__mspabi_mpyll
	.balign 2
	.type	p521_scalar_set_b66, @function
p521_scalar_set_b66:
; start of function
; framesize_regs:     14
; framesize_locals:   190
; framesize_outgoing: 0
; framesize:          204
; elim ap -> fp       16
; elim fp -> sp       190
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#190, R1
	; end of prologue
	MOV.W	R12, 44(R1)
	MOV.W	R13, 6(R1)
	MOV.W	R14, 8(R1)
	ADD.W	#58, R13
	MOV.W	R13, 2(R1)
	MOV.W	R1, R10
	ADD.W	#118, R10
	MOV.W	R10, 4(R1)
	MOV.W	R1, R12
	ADD.W	#182, R12
	MOV.W	R12, 10(R1)
	MOV.W	R13, @R1
.L60:
	MOV.W	@R1, R13
	MOV.B	@R13, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#56, R12
	CALL	#__mspabi_sllll
	MOV.W	R12, R7
	MOV.W	R13, R4
	MOV.W	R14, R5
	MOV.W	R15, R6
	MOV.W	@R1, R14
	MOV.B	1(R14), R8
	MOV.B	#0, R11
	MOV.B	#48, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	@R1, R10
	MOV.B	7(R10), R10
	BIS.W	R10, R7
	MOV.W	@R1, R12
	MOV.B	2(R12), R8
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#40, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	@R1, R13
	MOV.B	3(R13), R8
	MOV.B	#0, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	@R1, R14
	MOV.B	4(R14), R8
	MOV.B	#0, R11
	MOV.B	#24, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	@R1, R10
	MOV.B	5(R10), R8
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#16, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	@R1, R12
	MOV.B	6(R12), R8
	MOV.B	#0, R11
	MOV.B	#8, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	MOV.W	4(R1), R10
	MOV.W	R7, @R10
	BIS.W	R4, R13
	MOV.W	R13, 2(R10)
	BIS.W	R14, R5
	MOV.W	R5, 4(R10)
	BIS.W	R15, R6
	MOV.W	R6, 6(R10)
	ADD.W	#8, R10
	MOV.W	R10, 4(R1)
	ADD.W	#-8, @R1
	CMP.W	10(R1), R10 { JNE	.L60
	MOV.W	6(R1), R12
	MOV.B	@R12, R8
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#8, R12
	CALL	#__mspabi_sllll
	MOV.W	R13, R9
	MOV.W	R14, R10
	MOV.W	R15, R7
	MOV.W	6(R1), R13
	MOV.B	1(R13), R8
	BIS.W	R12, R8
	MOV.W	R8, 182(R1)
	MOV.W	R9, 184(R1)
	MOV.W	R10, 186(R1)
	MOV.W	R7, 188(R1)
	CMP.W	#0, 8(R1) { JEQ	.L61
	MOV.W	R1, R12
	ADD.W	#118, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R4
	MOV.W	R7, R11
	MOV.B	#9, R12
	CALL	#__mspabi_srlll
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.W	R9, R8 { SUB.W	R12, R8
	MOV.B	#1, R5
	CMP.W	R12, R9 { JNE	.L62
	MOV.B	#0, R5
.L62:
	MOV.W	R9, R7 { SUB.W	R13, R7
	MOV.B	#1, R6
	CMP.W	R7, R9 { JLO	.L63
	MOV.B	#0, R6
.L63:
	MOV.W	R7, R9 { SUB.W	R5, R9
	MOV.B	#1, R5
	CMP.W	R9, R7 { JLO	.L64
	MOV.B	#0, R5
.L64:
	BIS.W	R5, R6
	MOV.W	R10, R5 { SUB.W	R14, R5
	MOV.B	#1, R7
	CMP.W	R5, R10 { JLO	.L65
	MOV.B	#0, R7
.L65:
	MOV.W	R5, R10 { SUB.W	R6, R10
	MOV.B	#1, R6
	CMP.W	R10, R5 { JLO	.L66
	MOV.B	#0, R6
.L66:
	BIS.W	R6, R7
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R7, R11
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R14, R10
	BIS.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	BIS.W	R4, R12
	MOV.W	8(R1), R14
	MOV.W	R12, @R14
.L61:
	MOV.W	R1, R10
	ADD.W	#110, R10
	MOV.W	R10, 4(R1)
	MOV.W	R1, R12
	ADD.W	#46, R12
	MOV.W	R12, @R1
.L67:
	MOV.W	2(R1), R13
	MOV.B	@R13, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#56, R12
	CALL	#__mspabi_sllll
	MOV.W	R12, R7
	MOV.W	R13, R4
	MOV.W	R14, R5
	MOV.W	R15, R6
	MOV.W	2(R1), R14
	MOV.B	1(R14), R8
	MOV.B	#0, R11
	MOV.B	#48, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	2(R1), R10
	MOV.B	7(R10), R10
	BIS.W	R10, R7
	MOV.W	2(R1), R12
	MOV.B	2(R12), R8
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#40, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	2(R1), R13
	MOV.B	3(R13), R8
	MOV.B	#0, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	2(R1), R14
	MOV.B	4(R14), R8
	MOV.B	#0, R11
	MOV.B	#24, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	2(R1), R10
	MOV.B	5(R10), R8
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#16, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	2(R1), R12
	MOV.B	6(R12), R8
	MOV.B	#0, R11
	MOV.B	#8, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	MOV.W	@R1, R10
	MOV.W	R7, @R10
	BIS.W	R4, R13
	MOV.W	R13, 2(R10)
	BIS.W	R14, R5
	MOV.W	R5, 4(R10)
	BIS.W	R15, R6
	MOV.W	R6, 6(R10)
	ADD.W	#8, R10
	MOV.W	R10, @R1
	ADD.W	#-8, 2(R1)
	CMP.W	4(R1), R10 { JNE	.L67
	MOV.W	6(R1), R12
	MOV.B	@R12, R8
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#8, R12
	CALL	#__mspabi_sllll
	MOV.W	6(R1), R10
	MOV.B	1(R10), R7
	BIS.W	R12, R7
	MOV.W	R7, R8
	MOV.W	R13, R9
	MOV.W	R14, R10
	MOV.W	R15, R11
	MOV.B	#9, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 30(R1)
	MOV.W	R13, 32(R1)
	MOV.W	R14, 34(R1)
	MOV.W	R15, 36(R1)
	AND.W	#511, R7
	MOV.W	R7, 110(R1)
	MOV.W	#0, 112(R1)
	MOV.W	#0, 114(R1)
	MOV.W	#0, 116(R1)
	MOV.W	#p521_sc_nc, @R1
	MOV.W	R1, R12
	ADD.W	#46, R12
	MOV.W	R12, 2(R1)
	MOV.W	#0, 6(R1)
	MOV.W	#0, 4(R1)
	MOV.W	#0, 8(R1)
	MOV.W	#0, 10(R1)
	MOV.B	#0, R5
	MOV.B	#0, R7
	BR	#.L103
.L102:
	BIS.W	R9, R14
	ADD.W	4(R1), R15
	MOV.W	R12, 6(R1)
	MOV.W	R10, R5
	MOV.W	R13, R7
	ADD.W	R15, R14
	MOV.W	R14, 10(R1)
	CMP.W	#p521_sc_nc+40, @R1 { JEQ	.L119
.L103:
	MOV.W	@R1, R13
	MOV.W	@R13, 8(R1)
	MOV.W	2(R13), 12(R1)
	MOV.W	4(R13), 18(R1)
	MOV.W	6(R13), 14(R1)
	ADD.W	#8, R13
	MOV.W	R13, @R1
	MOV.W	#__mspabi_mpyll, R6
	MOV.W	30(R1), R12
	MOV.W	32(R1), R13
	MOV.W	34(R1), R14
	MOV.W	36(R1), R15
	MOV.W	8(R1), R8
	MOV.W	12(R1), R9
	MOV.B	#0, R10
	MOV.B	#0, R11
	CALL	R6
	MOV.W	R12, R4
	MOV.W	R13, 4(R1)
	MOV.W	R14, 20(R1)
	MOV.W	R15, 16(R1)
	MOV.W	18(R1), R10
	MOV.W	14(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R8
	MOV.W	R13, R9
	MOV.W	R14, R10
	MOV.W	R15, R11
	MOV.W	30(R1), R12
	MOV.W	32(R1), R13
	MOV.W	34(R1), R14
	MOV.W	36(R1), R15
	CALL	R6
	MOV.W	R12, 26(R1)
	MOV.W	R13, 28(R1)
	MOV.W	R14, 40(R1)
	MOV.W	R15, 42(R1)
	MOV.W	R4, R8
	MOV.W	4(R1), R9
	MOV.W	20(R1), R10
	MOV.W	16(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	26(R1), R10
	ADD.W	R12, R10
	MOV.W	R10, 12(R1)
	MOV.B	#1, R9
	CMP.W	R12, R10 { JLO	.L68
	MOV.B	#0, R9
.L68:
	MOV.W	28(R1), R10
	ADD.W	R13, R10
	MOV.B	#1, R12
	CMP.W	R13, R10 { JLO	.L69
	MOV.B	#0, R12
.L69:
	ADD.W	R10, R9
	MOV.B	#1, R13
	CMP.W	R10, R9 { JLO	.L70
	MOV.B	#0, R13
.L70:
	BIS.W	R13, R12
	MOV.B	#0, R13
	ADD.W	R14, R12
	MOV.W	R12, 8(R1)
	MOV.B	#1, R12
	CMP.W	R14, 8(R1) { JLO	.L72
	MOV.B	#0, R12
.L72:
	BIS.W	R12, R13
	ADD.W	R15, R13
	MOV.W	R13, 20(R1)
	MOV.W	R9, 38(R1)
	MOV.W	12(R1), R8
	MOV.W	8(R1), R10
	MOV.W	R13, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	MOV.W	R14, 16(R1)
	MOV.W	R15, 22(R1)
	BIS.W	R12, R4
	BIS.W	4(R1), R13
	MOV.W	R13, 4(R1)
	MOV.W	2(R1), R12
	MOV.W	@R12, R8
	MOV.W	2(R12), R9
	MOV.W	4(R12), R10
	MOV.W	6(R12), R11
	ADD.W	#8, R12
	MOV.W	R12, 2(R1)
	MOV.W	R9, R15
	MOV.B	#0, R14
	MOV.W	6(R1), R12
	ADD.W	R8, R12
	MOV.B	#1, R6
	CMP.W	R8, R12 { JLO	.L73
	MOV.B	#0, R6
.L73:
	ADD.W	R9, R5
	MOV.B	#1, R13
	CMP.W	R15, R5 { JLO	.L74
	MOV.B	#0, R13
.L74:
	ADD.W	R5, R6
	MOV.B	#1, R15
	CMP.W	R5, R6 { JLO	.L75
	MOV.B	#0, R15
.L75:
	BIS.W	R15, R13
	MOV.W	R6, R5
	MOV.B	#1, R15
	CMP.W	R14, R7 { JLO	.L76
	MOV.B	#0, R15
.L76:
	ADD.W	R7, R13
	MOV.B	#1, R14
	CMP.W	R7, R13 { JLO	.L77
	MOV.B	#0, R14
.L77:
	BIS.W	R14, R15
	MOV.W	R13, R7
	ADD.W	10(R1), R15
	MOV.W	R12, R14
	ADD.W	R4, R14
	MOV.W	R14, 18(R1)
	MOV.B	#1, R14
	CMP.W	R12, 18(R1) { JLO	.L78
	MOV.B	#0, R14
.L78:
	MOV.W	4(R1), R12
	ADD.W	R6, R12
	MOV.B	#1, R6
	CMP.W	R5, R12 { JLO	.L79
	MOV.B	#0, R6
.L79:
	ADD.W	R12, R14
	MOV.B	#1, R5
	CMP.W	R12, R14 { JLO	.L80
	MOV.B	#0, R5
.L80:
	BIS.W	R5, R6
	MOV.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R7, R12 { JLO	.L81
	MOV.B	#0, R13
.L81:
	ADD.W	R12, R6
	MOV.W	R6, 10(R1)
	MOV.B	#1, R7
	CMP.W	R12, R6 { JLO	.L82
	MOV.B	#0, R7
.L82:
	BIS.W	R7, R13
	ADD.W	R15, R13
	MOV.W	R13, 14(R1)
	MOV.W	R14, 24(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 6(R1)
	MOV.W	R4, R8
	MOV.W	4(R1), R9
	MOV.W	16(R1), R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R13, R4
	ADD.W	R5, R12
	MOV.W	R12, 4(R1)
	MOV.B	#1, R13
	CMP.W	R5, R12 { JLO	.L83
	MOV.B	#0, R13
.L83:
	ADD.W	R6, R4
	MOV.B	#1, R10
	CMP.W	R6, R4 { JLO	.L84
	MOV.B	#0, R10
.L84:
	MOV.W	R13, R6
	ADD.W	R4, R6
	MOV.B	#1, R12
	CMP.W	R4, R6 { JLO	.L85
	MOV.B	#0, R12
.L85:
	BIS.W	R12, R10
	MOV.W	R6, R4
	MOV.W	R7, R5
	ADD.W	R14, R5
	MOV.B	#1, R12
	CMP.W	R7, R5 { JLO	.L86
	MOV.B	#0, R12
.L86:
	MOV.W	R10, R7
	ADD.W	R5, R7
	MOV.B	#1, R13
	CMP.W	R5, R7 { JLO	.L87
	MOV.B	#0, R13
.L87:
	BIS.W	R13, R12
	MOV.W	R7, R5
	ADD.W	6(R1), R15
	MOV.W	R15, 6(R1)
	ADD.W	R12, 6(R1)
	MOV.W	18(R1), R8
	MOV.W	24(R1), R9
	MOV.W	10(R1), R10
	MOV.W	14(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	4(R1), R12
	MOV.W	R12, 14(R1)
	MOV.B	#1, R9
	CMP.W	4(R1), R12 { JLO	.L88
	MOV.B	#0, R9
.L88:
	ADD.W	R13, R6
	MOV.B	#1, R13
	CMP.W	R4, R6 { JLO	.L89
	MOV.B	#0, R13
.L89:
	ADD.W	R6, R9
	MOV.B	#1, R12
	CMP.W	R6, R9 { JLO	.L90
	MOV.B	#0, R12
.L90:
	BIS.W	R12, R13
	ADD.W	R14, R7
	MOV.B	#1, R12
	CMP.W	R5, R7 { JLO	.L91
	MOV.B	#0, R12
.L91:
	ADD.W	R7, R13
	MOV.W	R13, 10(R1)
	MOV.B	#1, R13
	CMP.W	R7, 10(R1) { JLO	.L92
	MOV.B	#0, R13
.L92:
	BIS.W	R13, R12
	ADD.W	6(R1), R15
	ADD.W	R15, R12
	MOV.W	R12, 16(R1)
	MOV.W	R9, 22(R1)
	MOV.W	14(R1), R8
	MOV.W	10(R1), R10
	MOV.W	R12, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	18(R1), R12
	MOV.W	2(R1), R10
	MOV.W	R12, -8(R10)
	BIS.W	24(R1), R13
	MOV.W	R13, -6(R10)
	MOV.W	R14, -4(R10)
	MOV.W	R15, -2(R10)
	MOV.W	26(R1), R8
	MOV.W	28(R1), R9
	MOV.W	40(R1), R10
	MOV.W	42(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 4(R1)
	MOV.W	12(R1), R8
	MOV.W	38(R1), R9
	MOV.W	8(R1), R10
	MOV.W	20(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R13, R4
	ADD.W	R5, R12
	MOV.W	R12, 6(R1)
	MOV.B	#1, R13
	CMP.W	R5, R12 { JLO	.L93
	MOV.B	#0, R13
.L93:
	ADD.W	R6, R4
	MOV.B	#1, R10
	CMP.W	R6, R4 { JLO	.L94
	MOV.B	#0, R10
.L94:
	MOV.W	R13, R6
	ADD.W	R4, R6
	MOV.B	#1, R12
	CMP.W	R4, R6 { JLO	.L95
	MOV.B	#0, R12
.L95:
	BIS.W	R12, R10
	MOV.W	R6, R4
	MOV.W	R7, R5
	ADD.W	R14, R5
	MOV.B	#1, R12
	CMP.W	R7, R5 { JLO	.L96
	MOV.B	#0, R12
.L96:
	MOV.W	R10, R7
	ADD.W	R5, R7
	MOV.B	#1, R13
	CMP.W	R5, R7 { JLO	.L97
	MOV.B	#0, R13
.L97:
	BIS.W	R13, R12
	MOV.W	R7, R5
	ADD.W	4(R1), R15
	MOV.W	R15, 4(R1)
	ADD.W	R12, 4(R1)
	MOV.W	14(R1), R8
	MOV.W	22(R1), R9
	MOV.W	10(R1), R10
	MOV.W	16(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	6(R1), R12
	MOV.B	#1, R10
	CMP.W	6(R1), R12 { JLO	.L98
	MOV.B	#0, R10
.L98:
	ADD.W	R13, R6
	MOV.B	#1, R13
	CMP.W	R4, R6 { JLO	.L99
	MOV.B	#0, R13
.L99:
	ADD.W	R6, R10
	MOV.B	#1, R9
	CMP.W	R6, R10 { JLO	.L100
	MOV.B	#0, R9
.L100:
	BIS.W	R9, R13
	ADD.W	R14, R7
	MOV.B	#1, R14
	CMP.W	R5, R7 { JLO	.L101
	MOV.B	#0, R14
.L101:
	ADD.W	R7, R13
	MOV.B	#1, R9
	CMP.W	R7, R13 { JLO	.L102
	MOV.B	#0, R9
	BR	#.L102
.L119:
	MOV.W	R10, 4(R1)
	MOV.W	R13, 8(R1)
	MOV.W	R1, R5
	ADD.W	#86, R5
	MOV.B	#118, R12
	ADD.W	R1, R12
	MOV.W	R12, 18(R1)
	MOV.W	R5, R4
	BR	#.L114
.L113:
	BIS.W	R12, R6
	ADD.W	8(R1), R15
	ADD.W	R15, R6
	MOV.W	2(R1), R8
	MOV.W	R5, R9
	MOV.W	R7, R10
	MOV.W	R6, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 6(R1)
	MOV.W	R13, 4(R1)
	MOV.W	R14, 8(R1)
	MOV.W	R15, 10(R1)
	MOV.W	R6, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	@R1, R12
	MOV.W	R12, -8(R4)
	BIS.W	12(R1), R13
	MOV.W	R13, -6(R4)
	MOV.W	R14, -4(R4)
	MOV.W	R15, -2(R4)
	CMP.W	R4, 18(R1) { JEQ	.L120
.L114:
	MOV.W	@R4, R8
	MOV.W	2(R4), R9
	MOV.W	4(R4), R10
	MOV.W	6(R4), R11
	ADD.W	#8, R4
	MOV.W	R9, R12
	MOV.W	6(R1), R13
	ADD.W	R8, R13
	MOV.W	R13, @R1
	MOV.B	#1, R14
	CMP.W	R8, R13 { JLO	.L104
	MOV.B	#0, R14
.L104:
	MOV.W	4(R1), R13
	ADD.W	R9, R13
	MOV.B	#1, R7
	CMP.W	R12, R13 { JLO	.L105
	MOV.B	#0, R7
.L105:
	ADD.W	R13, R14
	MOV.W	R14, 2(R1)
	MOV.B	#1, R12
	CMP.W	R13, R14 { JLO	.L106
	MOV.B	#0, R12
.L106:
	BIS.W	R12, R7
	MOV.W	8(R1), R14
	MOV.B	#1, R5
	CMP.W	#0, R14 { JLO	.L107
	MOV.B	#0, R5
.L107:
	ADD.W	R14, R7
	MOV.B	#1, R12
	CMP.W	R14, R7 { JLO	.L108
	MOV.B	#0, R12
.L108:
	BIS.W	R12, R5
	ADD.W	10(R1), R5
	MOV.W	2(R1), 12(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, 4(R1)
	MOV.W	R14, 6(R1)
	MOV.W	R15, 8(R1)
	MOV.W	@R1, R8
	MOV.W	2(R1), R9
	MOV.W	R7, R10
	MOV.W	R5, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R6, R12
	MOV.W	R12, 2(R1)
	MOV.B	#1, R5
	CMP.W	R6, R12 { JLO	.L109
	MOV.B	#0, R5
.L109:
	ADD.W	4(R1), R13
	MOV.B	#1, R7
	CMP.W	4(R1), R13 { JLO	.L110
	MOV.B	#0, R7
.L110:
	ADD.W	R13, R5
	MOV.B	#1, R12
	CMP.W	R13, R5 { JLO	.L111
	MOV.B	#0, R12
.L111:
	BIS.W	R12, R7
	ADD.W	6(R1), R14
	MOV.B	#1, R6
	CMP.W	6(R1), R14 { JLO	.L112
	MOV.B	#0, R6
.L112:
	ADD.W	R14, R7
	MOV.B	#1, R12
	CMP.W	R14, R7 { JLO	.L113
	MOV.B	#0, R12
	BR	#.L113
.L120:
	MOV.W	R1, R10
	ADD.W	#46, R10
	MOV.W	R10, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R14
	MOV.W	R10, R13
	MOV.W	44(R1), R12
	CALL	#p521_sc_csub_n
	MOV.W	#memset, R9
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R10, R12
	CALL	R9
	ADD.W	#72, R10
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R10, R12
	CALL	R9
	; start of epilogue
	ADD.W	#190, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_scalar_set_b66, .-p521_scalar_set_b66
	.balign 2
	.global	w1425_probe_seckey
	.type	w1425_probe_seckey, @function
w1425_probe_seckey:
; start of function
; framesize_regs:     14
; framesize_locals:   16
; framesize_outgoing: 0
; framesize:          30
; elim ap -> fp       16
; elim fp -> sp       16
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#16, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	#0, 12(R1)
	MOV.W	R1, R14
	ADD.W	#12, R14
	CALL	#p521_scalar_set_b66
	MOV.W	12(R1), R4
	MOV.W	R10, R7
	MOV.W	R10, R9
	ADD.W	#72, R9
	MOV.W	R10, R12
	MOV.B	#0, R5
	MOV.B	#0, R6
	MOV.B	#0, R10
	MOV.B	#0, R11
.L122:
	MOV.W	@R12, R8
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R8, R5
	BIS.W	R15, R6
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R9, R12 { JNE	.L122
	MOV.W	R5, R8
	MOV.W	R6, R9
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R5, R12
	BIS.W	R13, R6
	BIS.W	R6, R12
	MOV.W	#0, R5 { SUB.W	R12, R5
	BIS.W	R5, R12
	INV.W	R12
	CALL	#__mspabi_srli_15
	BIS.W	R4, R12
	MOV.W	#0, R13 { SUB.W	R12, R13
	BIS.W	R13, R12
	CALL	#__mspabi_srli_15
	MOV.W	R12, 14(R1)
	MOV.W	14(R1), R10
	MOV.W	R10, R12
	CALL	#__mspabi_srai_15
	MOV.W	R12, R8
	MOV.W	R10, R9
	ADD.W	#-1, R9
	MOV.B	#1, R13
	CMP.W	#0, R10 { JNE	.L123
	MOV.B	#0, R13
.L123:
	MOV.W	R12, R14
	ADD.W	#-1, R14
	MOV.B	#1, R5
	CMP.W	#0, R12 { JNE	.L124
	MOV.B	#0, R5
.L124:
	ADD.W	R14, R13
	MOV.B	#1, R15
	CMP.W	R14, R13 { JLO	.L125
	MOV.B	#0, R15
.L125:
	BIS.W	R15, R5
	MOV.W	R12, R14
	ADD.W	#-1, R14
	MOV.B	#1, R4
	CMP.W	R8, R14 { JLO	.L126
	MOV.B	#0, R4
.L126:
	ADD.W	R14, R5
	MOV.B	#1, R15
	CMP.W	R14, R5 { JLO	.L127
	MOV.B	#0, R15
.L127:
	BIS.W	R15, R4
	MOV.W	R9, 2(R1)
	MOV.W	R13, 4(R1)
	MOV.W	R12, R13
	ADD.W	#-1, R13
	ADD.W	R13, R4
	MOV.B	#0, R13
	MOV.B	#0, R15
	MOV.W	R13, R8 { SUB.W	R10, R8
	MOV.B	#1, R9
	CMP.W	R10, R13 { JNE	.L128
	MOV.B	#0, R9
.L128:
	MOV.W	R13, R10 { SUB.W	R12, R10
	MOV.B	#1, R14
	CMP.W	R10, R13 { JLO	.L129
	MOV.B	#0, R14
.L129:
	MOV.W	R10, R13 { SUB.W	R9, R13
	MOV.B	#1, R9
	CMP.W	R13, R10 { JLO	.L130
	MOV.B	#0, R9
.L130:
	BIS.W	R9, R14
	MOV.W	R15, R9 { SUB.W	R12, R9
	MOV.B	#1, R10
	CMP.W	R9, R15 { JLO	.L131
	MOV.B	#0, R10
.L131:
	MOV.W	R9, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R9 { JLO	.L132
	MOV.B	#0, R14
.L132:
	BIS.W	R14, R10
	MOV.W	#0, R14 { SUB.W	R12, R14
	MOV.W	R8, @R1
	MOV.W	R13, 6(R1)
	MOV.W	R15, 8(R1)
	SUB.W	R10, R14
	MOV.W	R14, 10(R1)
	MOV.W	#p521_scalar_zero, R12
.L133:
	MOV.W	@R7, R11
	MOV.W	2(R7), R8
	MOV.W	4(R7), R10
	MOV.W	6(R7), R14
	ADD.W	#8, R7
	MOV.W	@R12, R6
	MOV.W	2(R12), R9
	MOV.W	4(R12), R15
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	AND.W	2(R1), R11
	AND.W	4(R1), R8
	AND.W	R5, R10
	AND.W	R4, R14
	AND.W	@R1, R6
	AND.W	6(R1), R9
	AND.W	8(R1), R15
	AND.W	10(R1), R13
	BIS.W	R6, R11
	MOV.W	R11, -8(R7)
	BIS.W	R9, R8
	MOV.W	R8, -6(R7)
	BIS.W	R15, R10
	MOV.W	R10, -4(R7)
	BIS.W	R13, R14
	MOV.W	R14, -2(R7)
	CMP.W	#p521_scalar_zero+72, R12 { JNE	.L133
	; start of epilogue
	ADD.W	#16, R1
	BR	#__mspabi_func_epilog_7
	.size	w1425_probe_seckey, .-w1425_probe_seckey
	.balign 2
	.global	w1425_probe_sz
	.type	w1425_probe_sz, @function
w1425_probe_sz:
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
	MOV.W	R12, R8
	ADD.W	#72, R8
	MOV.B	#0, R6
	MOV.B	#0, R7
	MOV.B	#0, R10
	MOV.B	#0, R11
.L137:
	MOV.W	@R12, R9
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R9, R6
	BIS.W	R15, R7
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R8, R12 { JNE	.L137
	MOV.W	R6, R8
	MOV.W	R7, R9
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R6, R12
	BIS.W	R13, R7
	BIS.W	R7, R12
	MOV.W	#0, R6 { SUB.W	R12, R6
	BIS.W	R6, R12
	INV.W	R12
	CALL	#__mspabi_srli_15
	; start of epilogue
	BR	#__mspabi_func_epilog_5
	.size	w1425_probe_sz, .-w1425_probe_sz
	.balign 2
	.global	w1425_probe_cmov
	.type	w1425_probe_cmov, @function
w1425_probe_cmov:
; start of function
; framesize_regs:     14
; framesize_locals:   16
; framesize_outgoing: 0
; framesize:          30
; elim ap -> fp       16
; elim fp -> sp       16
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#16, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R13, R9
	MOV.W	R14, 14(R1)
	MOV.W	14(R1), R8
	MOV.W	R8, R12
	CALL	#__mspabi_srai_15
	MOV.W	R12, R6
	MOV.W	R8, R5
	ADD.W	#-1, R5
	MOV.B	#1, R14
	CMP.W	#0, R8 { JNE	.L140
	MOV.B	#0, R14
.L140:
	MOV.W	R12, R15
	ADD.W	#-1, R15
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L141
	MOV.B	#0, R13
.L141:
	ADD.W	R15, R14
	MOV.B	#1, R7
	CMP.W	R15, R14 { JLO	.L142
	MOV.B	#0, R7
.L142:
	BIS.W	R7, R13
	MOV.W	R12, R7
	ADD.W	#-1, R7
	MOV.B	#1, R15
	CMP.W	R6, R7 { JLO	.L143
	MOV.B	#0, R15
.L143:
	ADD.W	R7, R13
	MOV.B	#1, R6
	CMP.W	R7, R13 { JLO	.L144
	MOV.B	#0, R6
.L144:
	BIS.W	R6, R15
	MOV.W	R5, 2(R1)
	MOV.W	R14, 4(R1)
	MOV.W	R13, 6(R1)
	MOV.W	R12, R13
	ADD.W	#-1, R13
	ADD.W	R13, R15
	MOV.W	R15, 8(R1)
	MOV.B	#0, R13
	MOV.B	#0, R15
	MOV.W	R13, R4 { SUB.W	R8, R4
	MOV.B	#1, R7
	CMP.W	R8, R13 { JNE	.L145
	MOV.B	#0, R7
.L145:
	MOV.W	R13, R8 { SUB.W	R12, R8
	MOV.B	#1, R14
	CMP.W	R8, R13 { JLO	.L146
	MOV.B	#0, R14
.L146:
	MOV.W	R8, R5 { SUB.W	R7, R5
	MOV.B	#1, R13
	CMP.W	R5, R8 { JLO	.L147
	MOV.B	#0, R13
.L147:
	BIS.W	R13, R14
	MOV.W	R15, R8 { SUB.W	R12, R8
	MOV.B	#1, R13
	CMP.W	R8, R15 { JLO	.L148
	MOV.B	#0, R13
.L148:
	MOV.W	R8, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R8 { JLO	.L149
	MOV.B	#0, R14
.L149:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R12, R14
	MOV.W	R15, 10(R1)
	SUB.W	R13, R14
	MOV.W	R14, 12(R1)
	MOV.W	R10, R14
	MOV.W	R9, R13
	ADD.W	#72, R10
	MOV.W	R10, @R1
.L150:
	MOV.W	@R14, R11
	MOV.W	2(R14), R7
	MOV.W	4(R14), R9
	MOV.W	6(R14), R15
	ADD.W	#8, R14
	MOV.W	@R13, R6
	MOV.W	2(R13), R8
	MOV.W	4(R13), R10
	MOV.W	6(R13), R12
	ADD.W	#8, R13
	AND.W	2(R1), R11
	AND.W	4(R1), R7
	AND.W	6(R1), R9
	AND.W	8(R1), R15
	AND.W	R4, R6
	AND.W	R5, R8
	AND.W	10(R1), R10
	AND.W	12(R1), R12
	BIS.W	R6, R11
	MOV.W	R11, -8(R14)
	BIS.W	R8, R7
	MOV.W	R7, -6(R14)
	BIS.W	R10, R9
	MOV.W	R9, -4(R14)
	BIS.W	R12, R15
	MOV.W	R15, -2(R14)
	CMP.W	@R1, R14 { JNE	.L150
	; start of epilogue
	ADD.W	#16, R1
	BR	#__mspabi_func_epilog_7
	.size	w1425_probe_cmov, .-w1425_probe_cmov
	.balign 2
	.global	w1425_probe_setb66
	.type	w1425_probe_setb66, @function
w1425_probe_setb66:
; start of function
; framesize_regs:     0
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          0
; elim ap -> fp       2
; elim fp -> sp       0
; saved regs:(none)
	; start of prologue
	; end of prologue
	CALL	#p521_scalar_set_b66
	; start of epilogue
	RET
	.size	w1425_probe_setb66, .-w1425_probe_setb66
	.balign 2
	.global	w1425_probe_add
	.type	w1425_probe_add, @function
w1425_probe_add:
; start of function
; framesize_regs:     14
; framesize_locals:   100
; framesize_outgoing: 0
; framesize:          114
; elim ap -> fp       16
; elim fp -> sp       100
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#100, R1
	; end of prologue
	MOV.W	R12, 26(R1)
	MOV.W	R13, 8(R1)
	MOV.W	R14, 6(R1)
	MOV.W	R1, R6
	ADD.W	#28, R6
	MOV.W	R6, @R1
	ADD.W	#72, R6
	MOV.W	R6, 24(R1)
	MOV.W	#0, 10(R1)
	MOV.B	#0, R5
	MOV.W	#0, 12(R1)
	MOV.B	#0, R4
	MOV.W	R5, R10
	MOV.W	R4, 14(R1)
	BR	#.L174
.L173:
	BIS.W	R12, R7
	ADD.W	R4, R15
	ADD.W	R15, R7
	MOV.W	4(R1), R8
	MOV.W	R5, R9
	MOV.W	R6, R10
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	10(R1), R12
	MOV.W	@R1, R10
	MOV.W	R12, @R10
	BIS.W	14(R1), R13
	MOV.W	R13, 2(R10)
	MOV.W	R14, 4(R10)
	MOV.W	R15, 6(R10)
	ADD.W	#8, R10
	MOV.W	R10, @R1
	MOV.W	R6, R10
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 10(R1)
	MOV.W	R13, R10
	MOV.W	R14, 12(R1)
	MOV.W	R15, 14(R1)
	CMP.W	24(R1), @R1 { JEQ	.L176
.L174:
	MOV.W	8(R1), R6
	MOV.W	@R6, R8
	MOV.W	2(R6), R9
	MOV.W	4(R6), 16(R1)
	MOV.W	6(R6), R11
	ADD.W	#8, R6
	MOV.W	R6, 8(R1)
	MOV.W	6(R1), R6
	MOV.W	@R6, R5
	MOV.W	2(R6), 2(R1)
	MOV.W	4(R6), 20(R1)
	MOV.W	6(R6), 22(R1)
	ADD.W	#8, R6
	MOV.W	R6, 6(R1)
	MOV.W	R9, R15
	MOV.W	R8, R4
	ADD.W	R5, R4
	MOV.B	#1, R13
	CMP.W	R8, R4 { JLO	.L154
	MOV.B	#0, R13
.L154:
	MOV.W	2(R1), R12
	ADD.W	R9, R12
	MOV.B	#1, R14
	CMP.W	R15, R12 { JLO	.L155
	MOV.B	#0, R14
.L155:
	ADD.W	R12, R13
	MOV.B	#1, R15
	CMP.W	R12, R13 { JLO	.L156
	MOV.B	#0, R15
.L156:
	BIS.W	R15, R14
	MOV.W	R13, R12
	MOV.B	#0, R15
	MOV.B	#1, R6
	CMP.W	#0, R14 { JLO	.L158
	MOV.B	#0, R6
.L158:
	MOV.W	R14, R7
	BIS.W	R6, R15
	MOV.W	10(R1), R6
	ADD.W	R4, R6
	MOV.W	R6, 10(R1)
	MOV.B	#1, R6
	CMP.W	R4, 10(R1) { JLO	.L159
	MOV.B	#0, R6
.L159:
	ADD.W	R10, R13
	MOV.B	#1, R10
	CMP.W	R12, R13 { JLO	.L160
	MOV.B	#0, R10
.L160:
	MOV.W	R6, R12
	ADD.W	R13, R12
	MOV.B	#1, R6
	CMP.W	R13, R12 { JLO	.L161
	MOV.B	#0, R6
.L161:
	BIS.W	R6, R10
	ADD.W	12(R1), R14
	MOV.B	#1, R13
	CMP.W	R7, R14 { JLO	.L162
	MOV.B	#0, R13
.L162:
	ADD.W	R14, R10
	MOV.W	R10, 4(R1)
	MOV.B	#1, R10
	CMP.W	R14, 4(R1) { JLO	.L163
	MOV.B	#0, R10
.L163:
	BIS.W	R10, R13
	ADD.W	14(R1), R15
	ADD.W	R15, R13
	MOV.W	R13, 18(R1)
	MOV.W	R12, 14(R1)
	MOV.W	16(R1), R10
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, R7
	MOV.W	R14, 16(R1)
	MOV.W	R15, R4
	MOV.W	R5, R8
	MOV.W	2(R1), R9
	MOV.W	20(R1), R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R13, R5
	ADD.W	R6, R12
	MOV.W	R12, 12(R1)
	MOV.B	#1, R13
	CMP.W	R6, R12 { JLO	.L164
	MOV.B	#0, R13
.L164:
	ADD.W	R7, R5
	MOV.B	#1, R10
	CMP.W	R7, R5 { JLO	.L165
	MOV.B	#0, R10
.L165:
	ADD.W	R5, R13
	MOV.W	R13, 2(R1)
	MOV.B	#1, R12
	CMP.W	R5, R13 { JLO	.L166
	MOV.B	#0, R12
.L166:
	BIS.W	R12, R10
	MOV.W	2(R1), R5
	MOV.W	16(R1), R6
	ADD.W	R14, R6
	MOV.B	#1, R12
	CMP.W	16(R1), R6 { JLO	.L167
	MOV.B	#0, R12
.L167:
	MOV.W	R10, R7
	ADD.W	R6, R7
	MOV.B	#1, R13
	CMP.W	R6, R7 { JLO	.L168
	MOV.B	#0, R13
.L168:
	BIS.W	R13, R12
	MOV.W	R7, R6
	ADD.W	R15, R4
	ADD.W	R12, R4
	MOV.W	10(R1), R8
	MOV.W	14(R1), R9
	MOV.W	4(R1), R10
	MOV.W	18(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	12(R1), R12
	MOV.W	R12, 4(R1)
	MOV.B	#1, R10
	CMP.W	12(R1), R12 { JLO	.L169
	MOV.B	#0, R10
.L169:
	ADD.W	2(R1), R13
	MOV.B	#1, R12
	CMP.W	R5, R13 { JLO	.L170
	MOV.B	#0, R12
.L170:
	MOV.W	R10, R5
	ADD.W	R13, R5
	MOV.B	#1, R10
	CMP.W	R13, R5 { JLO	.L171
	MOV.B	#0, R10
.L171:
	BIS.W	R10, R12
	ADD.W	R7, R14
	MOV.B	#1, R7
	CMP.W	R6, R14 { JLO	.L172
	MOV.B	#0, R7
.L172:
	MOV.W	R12, R6
	ADD.W	R14, R6
	MOV.B	#1, R12
	CMP.W	R14, R6 { JLO	.L173
	MOV.B	#0, R12
	BR	#.L173
.L176:
	MOV.W	R1, R9
	ADD.W	#28, R9
	MOV.W	R9, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R10
	MOV.W	R12, R14
	MOV.W	R9, R13
	MOV.W	26(R1), R12
	CALL	#p521_sc_csub_n
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R9, R12
	CALL	#memset
	MOV.W	R10, R12
	; start of epilogue
	ADD.W	#100, R1
	BR	#__mspabi_func_epilog_7
	.size	w1425_probe_add, .-w1425_probe_add
	.balign 2
	.global	w1425_probe_equal
	.type	w1425_probe_equal, @function
w1425_probe_equal:
; start of function
; framesize_regs:     14
; framesize_locals:   168
; framesize_outgoing: 0
; framesize:          182
; elim ap -> fp       16
; elim fp -> sp       168
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#168, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R1, R15
	MOV.W	R1, R9
	ADD.W	#80, R9
	MOV.W	R1, R14
.L178:
	MOV.W	#-4, R7
	MOV.W	#2047, R8
	SUB	@R10+, R7 { SUBC	@R10+, R8
	MOV.W	R7, @R14
	MOV.W	R8, 2(R14)
	ADD.W	#4, R14
	CMP.W	R9, R14 { JNE	.L178
	MOV.W	#-4, R8
	MOV.B	#127, R9
	SUB	80(R12), R8 { SUBC	82(R12), R9
	MOV.W	R8, 80(R1)
	MOV.W	R9, 82(R1)
	MOV.W	R15, R14
	ADD.W	#84, R14
	MOV.W	R15, R12
.L179:
	MOV.W	@R12+, R10
	MOV.W	@R12+, R11
	MOV.W	R10, R7
	MOV.W	R11, R8
	ADD	@R13+, R7 ; cy
	ADDC	@R13+, R8
	MOV.W	R7, -4(R12)
	MOV.W	R8, -2(R12)
	CMP.W	R14, R12 { JNE	.L179
	MOV.W	R1, R10
	ADD.W	#84, R10
	MOV.W	R10, R12
.L180:
	MOV.W	@R15+, @R12
	MOV.W	@R15+, 2(R12)
	ADD.W	#4, R12
	CMP.W	R14, R15 { JNE	.L180
	MOV.W	164(R1), R12
	MOV.W	166(R1), R13
	MOV.W	R13, R8
	AND.B	#31, R8
	MOV.W	R8, 166(R1)
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	84(R1), R14 ; cy
	ADDC	86(R1), R15
	MOV.W	R14, 84(R1)
	MOV.W	R15, 86(R1)
	MOV.W	R10, R4
	ADD.W	#80, R4
	MOV.W	#-1, R7
	MOV.W	#511, R5
	MOV.B	#0, R8
	MOV.B	#0, R6
.L181:
	MOV.W	R10, R9
	ADD.W	#4, R10
	MOV.W	@R9, R12
	MOV.W	2(R9), R13
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	4(R9), R14 ; cy
	ADDC	6(R9), R15
	MOV.W	R14, @R10
	MOV.W	R15, 2(R10)
	MOV.W	-4(R10), R13
	MOV.W	-2(R10), R12
	AND.W	#511, R12
	MOV.W	R12, -2(R10)
	BIS.W	R13, R8
	BIS.W	R12, R6
	AND.W	R13, R7
	AND.W	R12, R5
	CMP.W	R4, R10 { JNE	.L181
	MOV.W	164(R1), R9
	MOV.W	166(R1), R10
	MOV.W	R1, R4
	ADD.W	#84, R4
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R4, R12
	CALL	#memset
	INV.W	R7
	XOR.W	#511, R5
	BIS.W	R5, R7
	MOV.W	#0, R12 { SUB.W	R7, R12
	BIS.W	R7, R12
	INV.W	R12
	CALL	#__mspabi_srli_15
	MOV.W	R12, R7
	MOV.W	R9, R13
	INV.W	R13
	MOV.W	R10, R12
	XOR.W	#31, R12
	BIS.W	R12, R13
	MOV.W	#0, R12 { SUB.W	R13, R12
	BIS.W	R13, R12
	INV.W	R12
	CALL	#__mspabi_srli_15
	AND.B	R12, R7
	BIS.W	R9, R8
	BIS.W	R10, R6
	BIS.W	R6, R8
	MOV.W	#0, R12 { SUB.W	R8, R12
	BIS.W	R8, R12
	INV.W	R12
	CALL	#__mspabi_srli_15
	BIS.B	R7, R12
	AND	#0xff, R12
	; start of epilogue
	ADD.W	#168, R1
	BR	#__mspabi_func_epilog_7
	.size	w1425_probe_equal, .-w1425_probe_equal
	.section	.rodata
	.balign 2
	.type	p521_sc_nc, @object
	.size	p521_sc_nc, 40
p521_sc_nc:
	.short	-25609
	.short	28359
	.short	18657
	.short	17552
	.short	-18351
	.short	30307
	.short	13895
	.short	-15286
	.short	23087
	.short	2294
	.short	-329
	.short	-32717
	.short	27028
	.short	16592
	.short	30844
	.short	-20871
	.short	5
	.short	0
	.short	0
	.short	0
	.balign 2
	.type	p521_sc_n, @object
	.size	p521_sc_n, 72
p521_sc_n:
	.short	25609
	.short	-28360
	.short	-18658
	.short	-17553
	.short	18350
	.short	-30308
	.short	-13896
	.short	15285
	.short	-23088
	.short	-2295
	.short	328
	.short	32716
	.short	-27029
	.short	-16593
	.short	-30845
	.short	20870
	.short	-6
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	511
	.short	0
	.short	0
	.short	0
	.balign 2
	.type	p521_scalar_zero, @object
	.size	p521_scalar_zero, 72
p521_scalar_zero:
	.zero	72
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
