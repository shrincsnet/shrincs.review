// msp430_elf_gcc_9.3.1_msp430g2553_Os
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -Os
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.file	"probe2.c"
.text
	.balign 2
	.type	secp256k1_read_be64, @function
secp256k1_read_be64:
; start of function
; framesize_regs:     14
; framesize_locals:   2
; framesize_outgoing: 0
; framesize:          16
; elim ap -> fp       16
; elim fp -> sp       2
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#2, R1
	; end of prologue
	MOV.W	R12, R7
	MOV.B	@R12, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#56, R12
	CALL	#__mspabi_sllll
	MOV.W	R12, R4
	MOV.W	R13, R5
	MOV.W	R14, R6
	MOV.W	R15, @R1
	MOV.B	1(R7), R8
	MOV.B	#0, R11
	MOV.B	#48, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R4
	BIS.W	R13, R5
	BIS.W	R14, R6
	BIS.W	@R1, R15
	MOV.W	R15, @R1
	MOV.B	7(R7), R12
	BIS.W	R12, R4
	MOV.B	2(R7), R8
	MOV.B	#0, R11
	MOV.B	#40, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R4
	BIS.W	R13, R5
	BIS.W	R14, R6
	BIS.W	@R1, R15
	MOV.W	R15, @R1
	MOV.B	3(R7), R8
	MOV.B	#0, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R4
	BIS.W	R13, R5
	BIS.W	R14, R6
	BIS.W	@R1, R15
	MOV.W	R15, @R1
	MOV.B	4(R7), R8
	MOV.B	#0, R11
	MOV.B	#24, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R4
	BIS.W	R13, R5
	BIS.W	R14, R6
	BIS.W	@R1, R15
	MOV.W	R15, @R1
	MOV.B	5(R7), R8
	MOV.B	#0, R11
	MOV.B	#16, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R4
	BIS.W	R13, R5
	BIS.W	R14, R6
	BIS.W	@R1, R15
	MOV.W	R15, @R1
	MOV.B	6(R7), R8
	MOV.B	#0, R11
	MOV.B	#8, R12
	CALL	#__mspabi_sllll
	BIS.W	R4, R12
	BIS.W	R5, R13
	BIS.W	R6, R14
	BIS.W	@R1, R15
	; start of epilogue
	ADD.W	#2, R1
	BR	#__mspabi_func_epilog_7
	.size	secp256k1_read_be64, .-secp256k1_read_be64
	.balign 2
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
; start of function
; framesize_regs:     14
; framesize_locals:   46
; framesize_outgoing: 0
; framesize:          60
; elim ap -> fp       16
; elim fp -> sp       46
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#46, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R13, R9
	MOV.W	R14, 44(R1)
	MOV.W	44(R1), 10(R1)
	MOV.W	10(R1), R12
	MOV.B	#15, R13
	CALL	#__mspabi_srai
	MOV.W	R12, @R1
	MOV.B	#0, R8
	SUB.W	10(R1), R8
	MOV.W	R8, 40(R1)
	MOV.B	#1, R13
	CMP.W	#0, 10(R1) { JNE	.L3
	MOV.B	#0, R13
.L3:
	MOV.B	#0, R14
	SUB.W	@R1, R14
	MOV.B	#1, R12
	CMP.W	#0, @R1 { JNE	.L4
	MOV.B	#0, R12
.L4:
	MOV.W	R14, R15
	SUB.W	R13, R15
	MOV.W	R15, 22(R1)
	MOV.B	#1, R13
	CMP.W	R15, R14 { JLO	.L5
	MOV.B	#0, R13
.L5:
	BIS.W	R13, R12
	MOV.B	#0, R13
	SUB.W	@R1, R13
	MOV.B	#1, R14
	CMP.W	#0, @R1 { JNE	.L6
	MOV.B	#0, R14
.L6:
	MOV.W	R13, R8
	SUB.W	R12, R8
	MOV.W	R8, 24(R1)
	MOV.B	#1, R12
	CMP.W	R8, R13 { JLO	.L7
	MOV.B	#0, R12
.L7:
	BIS.W	R12, R14
	MOV.B	#0, R12
	SUB.W	@R1, R12
	SUB.W	R14, R12
	MOV.W	R12, 32(R1)
	MOV.W	R9, 2(R1)
	MOV.W	#p521_sc_n, 6(R1)
	MOV.W	R10, 4(R1)
	MOV.W	R9, R10
	ADD.W	#72, R10
	MOV.W	R10, 30(R1)
	MOV.W	#0, 12(R1)
	MOV.W	#0, 14(R1)
	MOV.B	#0, R7
	MOV.B	#0, R6
.L33:
	MOV.W	2(R1), R12
	MOV.W	@R12, 16(R1)
	MOV.W	2(R12), 18(R1)
	MOV.W	4(R12), 26(R1)
	MOV.W	6(R12), 28(R1)
	ADD.W	#8, R12
	MOV.W	R12, 2(R1)
	MOV.W	6(R1), R15
	MOV.W	@R15, 8(R1)
	MOV.W	2(R15), R5
	MOV.W	4(R15), 36(R1)
	MOV.W	6(R15), 38(R1)
	ADD.W	#8, R15
	MOV.W	R15, 6(R1)
	MOV.W	16(R1), R15
	SUB.W	12(R1), R15
	MOV.B	#1, R14
	CMP.W	R15, 16(R1) { JLO	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	18(R1), R12
	SUB.W	14(R1), R12
	MOV.B	#1, R13
	CMP.W	R12, 18(R1) { JLO	.L9
	MOV.B	#0, R13
.L9:
	MOV.W	R12, R10 { SUB.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R10, R12 { JLO	.L10
	MOV.B	#0, R14
.L10:
	BIS.W	R14, R13
	MOV.W	#0, R9 { SUB.W	R7, R9
	MOV.B	#1, R12
	CMP.W	#0, R7 { JNE	.L11
	MOV.B	#0, R12
.L11:
	MOV.W	R9, R14 { SUB.W	R13, R14
	MOV.B	#1, R13
	CMP.W	R14, R9 { JLO	.L12
	MOV.B	#0, R13
.L12:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R6, R13
	SUB.W	R12, R13
	MOV.W	R15, R8
	SUB.W	8(R1), R8
	MOV.W	R8, 20(R1)
	MOV.B	#1, R9
	CMP.W	R8, R15 { JLO	.L13
	MOV.B	#0, R9
.L13:
	MOV.W	R10, R15 { SUB.W	R5, R15
	MOV.B	#1, R12
	CMP.W	R15, R10 { JLO	.L14
	MOV.B	#0, R12
.L14:
	MOV.W	R15, R4 { SUB.W	R9, R4
	MOV.B	#1, R10
	CMP.W	R4, R15 { JLO	.L15
	MOV.B	#0, R10
.L15:
	BIS.W	R10, R12
	MOV.W	R14, R10
	SUB.W	R12, R10
	MOV.W	R10, 12(R1)
	MOV.B	#1, R12
	CMP.W	R10, R14 { JLO	.L17
	MOV.B	#0, R12
.L17:
	SUB.W	R12, R13
	MOV.W	R13, 34(R1)
	MOV.W	16(R1), R8
	MOV.W	18(R1), R9
	MOV.W	26(R1), R10
	MOV.W	28(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 14(R1)
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 42(R1)
	MOV.W	8(R1), R8
	MOV.W	R5, R9
	MOV.W	36(R1), R10
	MOV.W	38(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	14(R1), R8
	SUB.W	R12, R8
	MOV.W	R8, 8(R1)
	MOV.B	#1, R10
	CMP.W	R8, 14(R1) { JLO	.L18
	MOV.B	#0, R10
.L18:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L19
	MOV.B	#0, R13
.L19:
	MOV.W	R12, R6 { SUB.W	R10, R6
	MOV.B	#1, R10
	CMP.W	R6, R12 { JLO	.L20
	MOV.B	#0, R10
.L20:
	BIS.W	R10, R13
	MOV.W	R7, R10 { SUB.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R10, R7 { JLO	.L21
	MOV.B	#0, R12
.L21:
	MOV.W	R10, R7 { SUB.W	R13, R7
	MOV.B	#1, R13
	CMP.W	R7, R10 { JLO	.L22
	MOV.B	#0, R13
.L22:
	BIS.W	R13, R12
	MOV.W	42(R1), R5
	SUB.W	R15, R5
	SUB.W	R12, R5
	MOV.W	20(R1), R8
	MOV.W	R4, R9
	MOV.W	12(R1), R10
	MOV.W	34(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	8(R1), R8
	ADD.W	R12, R8
	MOV.B	#1, R9
	CMP.W	8(R1), R8 { JLO	.L23
	MOV.B	#0, R9
.L23:
	ADD.W	R6, R13
	MOV.B	#1, R10
	CMP.W	R6, R13 { JLO	.L24
	MOV.B	#0, R10
.L24:
	ADD.W	R13, R9
	MOV.B	#1, R12
	CMP.W	R13, R9 { JLO	.L25
	MOV.B	#0, R12
.L25:
	BIS.W	R12, R10
	ADD.W	R7, R14
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L26
	MOV.B	#0, R12
.L26:
	ADD.W	R14, R10
	MOV.B	#1, R13
	CMP.W	R14, R10 { JLO	.L27
	MOV.B	#0, R13
.L27:
	BIS.W	R13, R12
	ADD.W	R15, R5
	ADD.W	R12, R5
	MOV.W	R5, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 12(R1)
	MOV.W	R13, 14(R1)
	MOV.W	R14, R7
	MOV.W	R15, R6
	MOV.W	R5, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	20(R1), R12
	BIS.W	R4, R13
	AND.W	40(R1), R12
	AND.W	22(R1), R13
	AND.W	24(R1), R14
	AND.W	32(R1), R15
	MOV.W	10(R1), R9
	ADD.W	#-1, R9
	MOV.B	#1, R4
	CMP.W	#0, 10(R1) { JNE	.L28
	MOV.B	#0, R4
.L28:
	MOV.W	@R1, R11
	ADD.W	#-1, R11
	MOV.B	#1, R5
	CMP.W	#0, @R1 { JNE	.L29
	MOV.B	#0, R5
.L29:
	ADD.W	R11, R4
	MOV.B	#1, R10
	CMP.W	R11, R4 { JLO	.L30
	MOV.B	#0, R10
.L30:
	BIS.W	R10, R5
	MOV.B	#1, R10
	CMP.W	@R1, R11 { JLO	.L31
	MOV.B	#0, R10
.L31:
	ADD.W	R11, R5
	MOV.B	#1, R8
	CMP.W	R11, R5 { JLO	.L32
	MOV.B	#0, R8
.L32:
	BIS.W	R8, R10
	MOV.W	@R1, R8
	ADD.W	#-1, R8
	ADD.W	R8, R10
	AND.W	16(R1), R9
	AND.W	18(R1), R4
	AND.W	26(R1), R5
	AND.W	28(R1), R10
	BIS.W	R9, R12
	MOV.W	4(R1), R8
	MOV.W	R12, @R8
	BIS.W	R4, R13
	MOV.W	R13, 2(R8)
	BIS.W	R5, R14
	MOV.W	R14, 4(R8)
	BIS.W	R10, R15
	MOV.W	R15, 6(R8)
	ADD.W	#8, R8
	MOV.W	R8, 4(R1)
	CMP.W	2(R1), 30(R1) { JNE	.L33
	; start of epilogue
	ADD.W	#46, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.balign 2
	.type	p521_sc_gte_n, @function
p521_sc_gte_n:
; start of function
; framesize_regs:     14
; framesize_locals:   22
; framesize_outgoing: 0
; framesize:          36
; elim ap -> fp       16
; elim fp -> sp       22
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#22, R1
	; end of prologue
	MOV.W	R12, R7
	MOV.W	#p521_sc_n, R4
	ADD.W	#72, R12
	MOV.W	R12, 14(R1)
	MOV.B	#0, R12
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R15
.L56:
	MOV.W	@R7, R5
	MOV.W	2(R7), R6
	MOV.W	4(R7), @R1
	MOV.W	6(R7), 2(R1)
	ADD.W	#8, R7
	MOV.W	@R4, 4(R1)
	MOV.W	2(R4), 6(R1)
	MOV.W	4(R4), 16(R1)
	MOV.W	6(R4), 18(R1)
	ADD.W	#8, R4
	MOV.W	R5, R10 { SUB.W	R12, R10
	MOV.B	#1, R8
	CMP.W	R10, R5 { JLO	.L36
	MOV.B	#0, R8
.L36:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L37
	MOV.B	#0, R13
.L37:
	MOV.W	R12, R9 { SUB.W	R8, R9
	MOV.B	#1, R8
	CMP.W	R9, R12 { JLO	.L38
	MOV.B	#0, R8
.L38:
	BIS.W	R8, R13
	MOV.W	#0, R8 { SUB.W	R14, R8
	MOV.B	#1, R12
	CMP.W	#0, R14 { JNE	.L39
	MOV.B	#0, R12
.L39:
	MOV.W	R8, R14 { SUB.W	R13, R14
	MOV.B	#1, R13
	CMP.W	R14, R8 { JLO	.L40
	MOV.B	#0, R13
.L40:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R15, R13
	SUB.W	R12, R13
	MOV.W	R10, R8 { SUB.W	4(R1), R8
	MOV.B	#1, R15
	CMP.W	R8, R10 { JLO	.L41
	MOV.B	#0, R15
.L41:
	MOV.W	R9, R10 { SUB.W	6(R1), R10
	MOV.B	#1, R12
	CMP.W	R10, R9 { JLO	.L42
	MOV.B	#0, R12
.L42:
	MOV.W	R10, R9 { SUB.W	R15, R9
	MOV.B	#1, R15
	CMP.W	R9, R10 { JLO	.L43
	MOV.B	#0, R15
.L43:
	BIS.W	R15, R12
	MOV.W	R14, R10 { SUB.W	R12, R10
	MOV.B	#1, R11
	CMP.W	R10, R14 { JLO	.L45
	MOV.B	#0, R11
.L45:
	SUB.W	R11, R13
	MOV.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R12, 8(R1)
	MOV.W	R13, 10(R1)
	MOV.W	R14, 12(R1)
	MOV.W	R15, 20(R1)
	MOV.W	R5, R8
	MOV.W	R6, R9
	MOV.W	@R1, R10
	MOV.W	2(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, @R1
	MOV.W	R13, R5
	MOV.W	R14, R6
	MOV.W	R15, 2(R1)
	MOV.W	4(R1), R8
	MOV.W	6(R1), R9
	MOV.W	16(R1), R10
	MOV.W	18(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	@R1, R8
	SUB.W	R12, R8
	MOV.B	#1, R9
	CMP.W	R8, @R1 { JLO	.L46
	MOV.B	#0, R9
.L46:
	MOV.W	R5, R12 { SUB.W	R13, R12
	MOV.B	#1, R10
	CMP.W	R12, R5 { JLO	.L47
	MOV.B	#0, R10
.L47:
	MOV.W	R12, R13 { SUB.W	R9, R13
	MOV.B	#1, R9
	CMP.W	R13, R12 { JLO	.L48
	MOV.B	#0, R9
.L48:
	BIS.W	R9, R10
	MOV.W	R6, R9 { SUB.W	R14, R9
	MOV.B	#1, R14
	CMP.W	R9, R6 { JLO	.L49
	MOV.B	#0, R14
.L49:
	MOV.W	R9, R12 { SUB.W	R10, R12
	MOV.B	#1, R10
	CMP.W	R12, R9 { JLO	.L50
	MOV.B	#0, R10
.L50:
	BIS.W	R10, R14
	MOV.W	2(R1), R11
	SUB.W	R15, R11
	SUB.W	R14, R11
	ADD.W	8(R1), R8
	MOV.B	#1, R9
	CMP.W	8(R1), R8 { JLO	.L51
	MOV.B	#0, R9
.L51:
	ADD.W	10(R1), R13
	MOV.B	#1, R10
	CMP.W	10(R1), R13 { JLO	.L52
	MOV.B	#0, R10
.L52:
	ADD.W	R13, R9
	MOV.B	#1, R14
	CMP.W	R13, R9 { JLO	.L53
	MOV.B	#0, R14
.L53:
	BIS.W	R14, R10
	ADD.W	12(R1), R12
	MOV.B	#1, R13
	CMP.W	12(R1), R12 { JLO	.L54
	MOV.B	#0, R13
.L54:
	ADD.W	R12, R10
	MOV.B	#1, R14
	CMP.W	R12, R10 { JLO	.L55
	MOV.B	#0, R14
.L55:
	BIS.W	R14, R13
	ADD.W	20(R1), R11
	ADD.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	CMP.W	R7, 14(R1) { JNE	.L56
	MOV.B	#1, R13
	SUB.W	R12, R13
	MOV.W	R13, R12
	; start of epilogue
	ADD.W	#22, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_gte_n, .-p521_sc_gte_n
	.global	__mspabi_mpyll
	.balign 2
	.type	p521_scalar_set_b66, @function
p521_scalar_set_b66:
; start of function
; framesize_regs:     14
; framesize_locals:   192
; framesize_outgoing: 0
; framesize:          206
; elim ap -> fp       16
; elim fp -> sp       192
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#192, R1
	; end of prologue
	MOV.W	R12, 34(R1)
	MOV.W	R13, R7
	MOV.W	R14, 2(R1)
	MOV.W	R13, R6
	ADD.W	#58, R6
	MOV.W	R1, R10
	ADD.W	#48, R10
	MOV.W	R1, R8
	ADD.W	#112, R8
	MOV.W	R6, R5
	MOV.W	R10, R9
.L59:
	MOV.W	R5, R12
	CALL	#secp256k1_read_be64
	MOV.W	R12, @R10
	MOV.W	R13, 2(R10)
	MOV.W	R14, 4(R10)
	MOV.W	R15, 6(R10)
	ADD.W	#8, R10
	ADD.W	#-8, R5
	CMP.W	R10, R8 { JNE	.L59
	MOV.B	@R7, R10
	MOV.B	1(R7), R12
	MOV.B	#8, R13
	CALL	#__mspabi_slli
	BIS.W	R12, R10
	MOV.W	R10, R12
	MOV.B	#8, R13
	CALL	#__mspabi_slli
	MOV.W	R12, R8
	MOV.W	R10, R12
	MOV.B	#8, R13
	CALL	#__mspabi_srli
	BIS.W	R12, R8
	MOV.W	R8, 112(R1)
	MOV.W	#0, 114(R1)
	MOV.W	#0, 116(R1)
	MOV.W	#0, 118(R1)
	CMP.W	#0, 2(R1) { JEQ	.L60
	MOV.W	R9, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, @R1
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#9, R12
	CALL	#__mspabi_srlll
	MOV.W	#0, R8 { SUB.W	R12, R8
	MOV.B	#1, R10
	CMP.W	#0, R12 { JNE	.L61
	MOV.B	#0, R10
.L61:
	MOV.W	#0, R5 { SUB.W	R13, R5
	MOV.B	#1, R4
	CMP.W	#0, R13 { JNE	.L62
	MOV.B	#0, R4
.L62:
	MOV.W	R5, R9 { SUB.W	R10, R9
	MOV.B	#1, R10
	CMP.W	R9, R5 { JLO	.L63
	MOV.B	#0, R10
.L63:
	BIS.W	R10, R4
	MOV.W	#0, R11 { SUB.W	R14, R11
	MOV.B	#1, R5
	CMP.W	#0, R14 { JNE	.L64
	MOV.B	#0, R5
.L64:
	MOV.W	R11, R10 { SUB.W	R4, R10
	MOV.B	#1, R4
	CMP.W	R10, R11 { JLO	.L65
	MOV.B	#0, R4
.L65:
	BIS.W	R4, R5
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R5, R11
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R14, R10
	BIS.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	BIS.W	@R1, R12
	MOV.W	2(R1), R10
	MOV.W	R12, @R10
.L60:
	MOV.W	R1, R9
	ADD.W	#184, R9
	MOV.W	R1, R10
	ADD.W	#120, R10
.L66:
	MOV.W	R6, R12
	CALL	#secp256k1_read_be64
	MOV.W	R12, @R10
	MOV.W	R13, 2(R10)
	MOV.W	R14, 4(R10)
	MOV.W	R15, 6(R10)
	ADD.W	#8, R10
	ADD.W	#-8, R6
	CMP.W	R10, R9 { JNE	.L66
	MOV.B	@R7, R10
	MOV.B	1(R7), R12
	MOV.B	#8, R13
	CALL	#__mspabi_slli
	BIS.W	R12, R10
	MOV.W	R10, R12
	MOV.B	#8, R13
	CALL	#__mspabi_slli
	MOV.W	R12, R8
	MOV.W	R10, R12
	MOV.B	#8, R13
	CALL	#__mspabi_srli
	BIS.W	R12, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#9, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 22(R1)
	MOV.W	R13, 24(R1)
	MOV.W	R14, 26(R1)
	MOV.W	R15, 28(R1)
	AND.W	#511, R8
	MOV.W	R8, 184(R1)
	MOV.W	#0, 186(R1)
	MOV.W	#0, 188(R1)
	MOV.W	#0, 190(R1)
	MOV.W	#p521_sc_nc, 8(R1)
	MOV.W	R1, R12
	ADD.W	#120, R12
	MOV.W	R12, 2(R1)
	MOV.W	#0, @R1
	MOV.W	#0, 6(R1)
	MOV.W	#0, 4(R1)
	MOV.B	#0, R5
.L102:
	MOV.W	8(R1), R13
	MOV.W	@R13, R8
	MOV.W	2(R13), R9
	MOV.W	4(R13), 12(R1)
	MOV.W	6(R13), 14(R1)
	ADD.W	#8, R13
	MOV.W	R13, 8(R1)
	MOV.W	#__mspabi_mpyll, R7
	MOV.W	22(R1), R12
	MOV.W	24(R1), R13
	MOV.W	26(R1), R14
	MOV.W	28(R1), R15
	MOV.B	#0, R10
	MOV.B	#0, R11
	CALL	R7
	MOV.W	R12, R4
	MOV.W	R13, R6
	MOV.W	R14, 16(R1)
	MOV.W	R15, 10(R1)
	MOV.W	12(R1), R10
	MOV.W	14(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R8
	MOV.W	R13, R9
	MOV.W	R14, R10
	MOV.W	R15, R11
	MOV.W	22(R1), R12
	MOV.W	24(R1), R13
	MOV.W	26(R1), R14
	MOV.W	28(R1), R15
	CALL	R7
	MOV.W	R12, 18(R1)
	MOV.W	R13, 30(R1)
	MOV.W	R14, 38(R1)
	MOV.W	R15, 40(R1)
	MOV.W	R4, R8
	MOV.W	R6, R9
	MOV.W	16(R1), R10
	MOV.W	10(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	18(R1), R10
	ADD.W	R12, R10
	MOV.W	R10, 16(R1)
	MOV.B	#1, R9
	CMP.W	R12, R10 { JLO	.L67
	MOV.B	#0, R9
.L67:
	MOV.W	30(R1), R10
	ADD.W	R13, R10
	MOV.B	#1, R12
	CMP.W	R13, R10 { JLO	.L68
	MOV.B	#0, R12
.L68:
	ADD.W	R10, R9
	MOV.W	R9, 12(R1)
	MOV.B	#1, R13
	CMP.W	R10, R9 { JLO	.L69
	MOV.B	#0, R13
.L69:
	BIS.W	R13, R12
	ADD.W	R14, R12
	MOV.W	R12, 14(R1)
	MOV.B	#1, R12
	CMP.W	R14, 14(R1) { JLO	.L71
	MOV.B	#0, R12
.L71:
	ADD.W	R15, R12
	MOV.W	R12, 20(R1)
	MOV.W	16(R1), R8
	MOV.W	12(R1), R9
	MOV.W	14(R1), R10
	MOV.W	R12, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	MOV.W	R14, 42(R1)
	MOV.W	R15, 44(R1)
	BIS.W	R12, R4
	BIS.W	R13, R6
	MOV.W	2(R1), R12
	MOV.W	@R12, R8
	MOV.W	2(R12), R9
	MOV.W	4(R12), R10
	MOV.W	6(R12), R11
	ADD.W	#8, R12
	MOV.W	R12, 2(R1)
	MOV.W	R8, R13
	ADD.W	R4, R13
	MOV.B	#1, R12
	CMP.W	R8, R13 { JLO	.L72
	MOV.B	#0, R12
.L72:
	MOV.W	R9, R14
	ADD.W	R6, R14
	MOV.B	#1, R7
	CMP.W	R9, R14 { JLO	.L73
	MOV.B	#0, R7
.L73:
	ADD.W	R14, R12
	MOV.B	#1, R15
	CMP.W	R14, R12 { JLO	.L74
	MOV.B	#0, R15
.L74:
	BIS.W	R15, R7
	MOV.W	@R1, R14
	ADD.W	R13, R14
	MOV.W	R14, @R1
	MOV.B	#1, R15
	CMP.W	R13, R14 { JLO	.L77
	MOV.B	#0, R15
.L77:
	MOV.W	6(R1), R14
	ADD.W	R12, R14
	MOV.B	#1, R13
	CMP.W	R12, R14 { JLO	.L78
	MOV.B	#0, R13
.L78:
	ADD.W	R14, R15
	MOV.W	R15, 6(R1)
	MOV.B	#1, R12
	CMP.W	R14, R15 { JLO	.L79
	MOV.B	#0, R12
.L79:
	BIS.W	R12, R13
	MOV.W	4(R1), R14
	ADD.W	R7, R14
	MOV.B	#1, R15
	CMP.W	R7, R14 { JLO	.L80
	MOV.B	#0, R15
.L80:
	ADD.W	R14, R13
	MOV.W	R13, 4(R1)
	MOV.B	#1, R12
	CMP.W	R14, R13 { JLO	.L81
	MOV.B	#0, R12
.L81:
	BIS.W	R12, R15
	ADD.W	R5, R15
	MOV.W	R15, 36(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, 10(R1)
	MOV.W	R14, 32(R1)
	MOV.W	R15, 46(R1)
	MOV.W	R4, R8
	MOV.W	R6, R9
	MOV.W	42(R1), R10
	MOV.W	44(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R15, R6
	MOV.W	R5, R7
	ADD.W	R12, R7
	MOV.B	#1, R4
	CMP.W	R5, R7 { JLO	.L82
	MOV.B	#0, R4
.L82:
	ADD.W	10(R1), R13
	MOV.B	#1, R5
	CMP.W	10(R1), R13 { JLO	.L83
	MOV.B	#0, R5
.L83:
	ADD.W	R13, R4
	MOV.B	#1, R12
	CMP.W	R13, R4 { JLO	.L84
	MOV.B	#0, R12
.L84:
	BIS.W	R12, R5
	ADD.W	32(R1), R14
	MOV.B	#1, R12
	CMP.W	32(R1), R14 { JLO	.L85
	MOV.B	#0, R12
.L85:
	ADD.W	R14, R5
	MOV.B	#1, R13
	CMP.W	R14, R5 { JLO	.L86
	MOV.B	#0, R13
.L86:
	BIS.W	R13, R12
	ADD.W	46(R1), R6
	ADD.W	R12, R6
	MOV.W	@R1, R8
	MOV.W	6(R1), R9
	MOV.W	4(R1), R10
	MOV.W	36(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R7, R12
	MOV.W	R12, 10(R1)
	MOV.B	#1, R12
	CMP.W	R7, 10(R1) { JLO	.L87
	MOV.B	#0, R12
.L87:
	ADD.W	R4, R13
	MOV.B	#1, R7
	CMP.W	R4, R13 { JLO	.L88
	MOV.B	#0, R7
.L88:
	ADD.W	R13, R12
	MOV.W	R12, 4(R1)
	MOV.B	#1, R12
	CMP.W	R13, 4(R1) { JLO	.L89
	MOV.B	#0, R12
.L89:
	BIS.W	R12, R7
	ADD.W	R5, R14
	MOV.B	#1, R12
	CMP.W	R5, R14 { JLO	.L90
	MOV.B	#0, R12
.L90:
	ADD.W	R14, R7
	MOV.B	#1, R13
	CMP.W	R14, R7 { JLO	.L91
	MOV.B	#0, R13
.L91:
	BIS.W	R13, R12
	ADD.W	R15, R6
	ADD.W	R12, R6
	MOV.W	10(R1), R8
	MOV.W	4(R1), R9
	MOV.W	R7, R10
	MOV.W	R6, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	@R1, R12
	MOV.W	2(R1), R10
	MOV.W	R12, -8(R10)
	BIS.W	6(R1), R13
	MOV.W	R13, -6(R10)
	MOV.W	R14, -4(R10)
	MOV.W	R15, -2(R10)
	MOV.W	18(R1), R8
	MOV.W	30(R1), R9
	MOV.W	38(R1), R10
	MOV.W	40(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R4
	MOV.W	R13, @R1
	MOV.W	R14, 18(R1)
	MOV.W	R15, R5
	MOV.W	16(R1), R8
	MOV.W	12(R1), R9
	MOV.W	14(R1), R10
	MOV.W	20(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R4, R12
	MOV.W	R12, 6(R1)
	MOV.B	#1, R12
	CMP.W	R4, 6(R1) { JLO	.L92
	MOV.B	#0, R12
.L92:
	ADD.W	@R1, R13
	MOV.B	#1, R10
	CMP.W	@R1, R13 { JLO	.L93
	MOV.B	#0, R10
.L93:
	MOV.W	R12, R4
	ADD.W	R13, R4
	MOV.B	#1, R12
	CMP.W	R13, R4 { JLO	.L94
	MOV.B	#0, R12
.L94:
	BIS.W	R12, R10
	ADD.W	18(R1), R14
	MOV.B	#1, R12
	CMP.W	18(R1), R14 { JLO	.L95
	MOV.B	#0, R12
.L95:
	ADD.W	R14, R10
	MOV.W	R10, @R1
	MOV.B	#1, R13
	CMP.W	R14, R10 { JLO	.L96
	MOV.B	#0, R13
.L96:
	BIS.W	R13, R12
	ADD.W	R15, R5
	ADD.W	R12, R5
	MOV.W	10(R1), R8
	MOV.W	4(R1), R9
	MOV.W	R7, R10
	MOV.W	R6, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R14, R9
	ADD.W	6(R1), R12
	MOV.B	#1, R14
	CMP.W	6(R1), R12 { JLO	.L97
	MOV.B	#0, R14
.L97:
	ADD.W	R4, R13
	MOV.B	#1, R10
	CMP.W	R4, R13 { JLO	.L98
	MOV.B	#0, R10
.L98:
	ADD.W	R13, R14
	MOV.B	#1, R8
	CMP.W	R13, R14 { JLO	.L99
	MOV.B	#0, R8
.L99:
	BIS.W	R8, R10
	ADD.W	@R1, R9
	MOV.B	#1, R4
	CMP.W	@R1, R9 { JLO	.L100
	MOV.B	#0, R4
.L100:
	ADD.W	R9, R10
	MOV.B	#1, R13
	CMP.W	R9, R10 { JLO	.L101
	MOV.B	#0, R13
.L101:
	BIS.W	R13, R4
	ADD.W	R15, R5
	MOV.W	R12, @R1
	MOV.W	R14, 6(R1)
	MOV.W	R10, 4(R1)
	ADD.W	R4, R5
	MOV.W	#p521_sc_nc+40, R12
	CMP.W	8(R1), R12 { JNE	.L102
	MOV.W	R1, R7
	ADD.W	#160, R7
	MOV.B	#192, R13
	ADD.W	R1, R13
	MOV.W	R13, 12(R1)
.L113:
	MOV.W	@R7, R8
	MOV.W	2(R7), R9
	MOV.W	4(R7), R10
	MOV.W	6(R7), R11
	ADD.W	#8, R7
	MOV.W	@R1, R14
	ADD.W	R8, R14
	MOV.W	R14, 8(R1)
	MOV.B	#1, R12
	CMP.W	R8, R14 { JLO	.L103
	MOV.B	#0, R12
.L103:
	MOV.W	6(R1), R14
	ADD.W	R9, R14
	MOV.B	#1, R6
	CMP.W	R9, R14 { JLO	.L104
	MOV.B	#0, R6
.L104:
	ADD.W	R14, R12
	MOV.W	R12, 2(R1)
	MOV.B	#1, R12
	CMP.W	R14, 2(R1) { JLO	.L105
	MOV.B	#0, R12
.L105:
	BIS.W	R12, R6
	ADD.W	4(R1), R6
	MOV.B	#1, R4
	CMP.W	4(R1), R6 { JLO	.L107
	MOV.B	#0, R4
.L107:
	ADD.W	R5, R4
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, @R1
	MOV.W	R13, 4(R1)
	MOV.W	R14, R5
	MOV.W	R15, 6(R1)
	MOV.W	8(R1), R8
	MOV.W	2(R1), R9
	MOV.W	R6, R10
	MOV.W	R4, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	@R1, R8
	ADD.W	R12, R8
	MOV.B	#1, R9
	CMP.W	@R1, R8 { JLO	.L108
	MOV.B	#0, R9
.L108:
	ADD.W	4(R1), R13
	MOV.B	#1, R10
	CMP.W	4(R1), R13 { JLO	.L109
	MOV.B	#0, R10
.L109:
	ADD.W	R13, R9
	MOV.B	#1, R12
	CMP.W	R13, R9 { JLO	.L110
	MOV.B	#0, R12
.L110:
	BIS.W	R12, R10
	ADD.W	R5, R14
	MOV.B	#1, R6
	CMP.W	R5, R14 { JLO	.L111
	MOV.B	#0, R6
.L111:
	ADD.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R14, R10 { JLO	.L112
	MOV.B	#0, R12
.L112:
	BIS.W	R12, R6
	ADD.W	6(R1), R15
	ADD.W	R15, R6
	MOV.W	R6, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, @R1
	MOV.W	R13, 6(R1)
	MOV.W	R14, 4(R1)
	MOV.W	R15, R5
	MOV.W	R6, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	8(R1), R12
	MOV.W	R12, -8(R7)
	BIS.W	2(R1), R13
	MOV.W	R13, -6(R7)
	MOV.W	R14, -4(R7)
	MOV.W	R15, -2(R7)
	CMP.W	R7, 12(R1) { JNE	.L113
	MOV.W	R1, R10
	ADD.W	#120, R10
	MOV.W	R10, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R14
	MOV.W	R10, R13
	MOV.W	34(R1), R12
	CALL	#p521_sc_csub_n
	MOV.W	#memset, R9
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R10, R12
	CALL	R9
	MOV.W	R1, R15
	ADD.W	#48, R15
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R15, R12
	CALL	R9
	; start of epilogue
	ADD.W	#192, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_scalar_set_b66, .-p521_scalar_set_b66
	.balign 2
	.global	w1425_probe_seckey
	.type	w1425_probe_seckey, @function
w1425_probe_seckey:
; start of function
; framesize_regs:     14
; framesize_locals:   18
; framesize_outgoing: 0
; framesize:          32
; elim ap -> fp       16
; elim fp -> sp       18
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#18, R1
	; end of prologue
	MOV.W	R12, R7
	MOV.W	#0, 14(R1)
	MOV.W	R1, R14
	ADD.W	#14, R14
	CALL	#p521_scalar_set_b66
	MOV.W	14(R1), R6
	MOV.W	R7, R8
	ADD.W	#72, R8
	MOV.W	R8, @R1
	MOV.W	R7, R13
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L122:
	MOV.W	@R13, R5
	MOV.W	2(R13), R15
	MOV.W	4(R13), R14
	MOV.W	6(R13), R12
	ADD.W	#8, R13
	BIS.W	R5, R8
	BIS.W	R15, R9
	BIS.W	R14, R10
	BIS.W	R12, R11
	CMP.W	R13, @R1 { JNE	.L122
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	BIS.W	R6, R12
	MOV.W	#0, R13 { SUB.W	R12, R13
	BIS.W	R13, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	MOV.W	R12, 16(R1)
	MOV.W	16(R1), R10
	MOV.W	R10, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srai
	MOV.W	R10, R13
	ADD.W	#-1, R13
	MOV.W	R13, 10(R1)
	MOV.B	#1, R14
	CMP.W	#0, R10 { JNE	.L123
	MOV.B	#0, R14
.L123:
	MOV.W	R12, R15
	ADD.W	#-1, R15
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L124
	MOV.B	#0, R13
.L124:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L125
	MOV.B	#0, R9
.L125:
	BIS.W	R9, R13
	MOV.B	#1, R9
	CMP.W	R12, R15 { JLO	.L126
	MOV.B	#0, R9
.L126:
	ADD.W	R15, R13
	MOV.B	#1, R8
	CMP.W	R15, R13 { JLO	.L127
	MOV.B	#0, R8
.L127:
	BIS.W	R8, R9
	ADD.W	R15, R9
	MOV.W	R9, 6(R1)
	MOV.B	#0, R15
	SUB.W	R10, R15
	MOV.W	R15, 12(R1)
	MOV.B	#1, R15
	CMP.W	#0, R10 { JNE	.L128
	MOV.B	#0, R15
.L128:
	MOV.W	#0, R9 { SUB.W	R12, R9
	MOV.B	#1, R10
	CMP.W	#0, R12 { JNE	.L129
	MOV.B	#0, R10
.L129:
	MOV.W	R9, R8
	SUB.W	R15, R8
	MOV.W	R8, 2(R1)
	MOV.B	#1, R15
	CMP.W	R8, R9 { JLO	.L130
	MOV.B	#0, R15
.L130:
	BIS.W	R15, R10
	MOV.W	#0, R9 { SUB.W	R12, R9
	MOV.B	#1, R15
	CMP.W	#0, R12 { JNE	.L131
	MOV.B	#0, R15
.L131:
	MOV.W	R9, R8
	SUB.W	R10, R8
	MOV.W	R8, 4(R1)
	MOV.B	#1, R10
	CMP.W	R8, R9 { JLO	.L132
	MOV.B	#0, R10
.L132:
	BIS.W	R10, R15
	MOV.W	#0, R10 { SUB.W	R12, R10
	SUB.W	R15, R10
	MOV.W	R10, 8(R1)
	MOV.W	#p521_scalar_zero, R12
.L133:
	MOV.W	@R7, R4
	MOV.W	2(R7), R6
	MOV.W	4(R7), R9
	MOV.W	6(R7), R11
	ADD.W	#8, R7
	MOV.W	@R12, R5
	MOV.W	2(R12), R8
	MOV.W	4(R12), R10
	MOV.W	6(R12), R15
	ADD.W	#8, R12
	AND.W	10(R1), R4
	AND.W	R14, R6
	AND.W	R13, R9
	AND.W	6(R1), R11
	AND.W	12(R1), R5
	AND.W	2(R1), R8
	AND.W	4(R1), R10
	AND.W	8(R1), R15
	BIS.W	R5, R4
	MOV.W	R4, -8(R7)
	BIS.W	R8, R6
	MOV.W	R6, -6(R7)
	BIS.W	R10, R9
	MOV.W	R9, -4(R7)
	BIS.W	R15, R11
	MOV.W	R11, -2(R7)
	CMP.W	R7, @R1 { JNE	.L133
	; start of epilogue
	ADD.W	#18, R1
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
	MOV.W	R12, R13
	ADD.W	#72, R13
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L137:
	MOV.W	@R12, R6
	MOV.W	2(R12), R7
	MOV.W	4(R12), R15
	MOV.W	6(R12), R14
	ADD.W	#8, R12
	BIS.W	R6, R8
	BIS.W	R7, R9
	BIS.W	R15, R10
	BIS.W	R14, R11
	CMP.W	R12, R13 { JNE	.L137
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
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
	MOV.W	R12, R9
	MOV.W	R13, R10
	MOV.W	R14, 14(R1)
	MOV.W	14(R1), R8
	MOV.W	R8, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srai
	MOV.W	R8, R6
	ADD.W	#-1, R6
	MOV.W	R6, 10(R1)
	MOV.B	#1, R15
	CMP.W	#0, R8 { JNE	.L140
	MOV.B	#0, R15
.L140:
	MOV.W	R12, R13
	ADD.W	#-1, R13
	MOV.B	#1, R14
	CMP.W	#0, R12 { JNE	.L141
	MOV.B	#0, R14
.L141:
	ADD.W	R13, R15
	MOV.B	#1, R7
	CMP.W	R13, R15 { JLO	.L142
	MOV.B	#0, R7
.L142:
	BIS.W	R7, R14
	MOV.B	#1, R7
	CMP.W	R12, R13 { JLO	.L143
	MOV.B	#0, R7
.L143:
	ADD.W	R13, R14
	MOV.B	#1, R6
	CMP.W	R13, R14 { JLO	.L144
	MOV.B	#0, R6
.L144:
	BIS.W	R6, R7
	ADD.W	R13, R7
	MOV.W	R7, 6(R1)
	MOV.B	#0, R13
	SUB.W	R8, R13
	MOV.W	R13, 12(R1)
	MOV.B	#1, R13
	CMP.W	#0, R8 { JNE	.L145
	MOV.B	#0, R13
.L145:
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R8
	CMP.W	#0, R12 { JNE	.L146
	MOV.B	#0, R8
.L146:
	MOV.W	R7, R6
	SUB.W	R13, R6
	MOV.W	R6, @R1
	MOV.B	#1, R13
	CMP.W	R6, R7 { JLO	.L147
	MOV.B	#0, R13
.L147:
	BIS.W	R13, R8
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L148
	MOV.B	#0, R13
.L148:
	MOV.W	R7, R6
	SUB.W	R8, R6
	MOV.W	R6, 2(R1)
	MOV.B	#1, R8
	CMP.W	R6, R7 { JLO	.L149
	MOV.B	#0, R8
.L149:
	BIS.W	R8, R13
	MOV.W	#0, R8 { SUB.W	R12, R8
	SUB.W	R13, R8
	MOV.W	R8, 8(R1)
	MOV.W	R9, R12
	MOV.W	R10, R13
	MOV.W	R9, R10
	ADD.W	#72, R10
	MOV.W	R10, 4(R1)
.L150:
	MOV.W	@R12, R4
	MOV.W	2(R12), R6
	MOV.W	4(R12), R8
	MOV.W	6(R12), R10
	ADD.W	#8, R12
	MOV.W	@R13, R5
	MOV.W	2(R13), R7
	MOV.W	4(R13), R9
	MOV.W	6(R13), R11
	ADD.W	#8, R13
	AND.W	10(R1), R4
	AND.W	R15, R6
	AND.W	R14, R8
	AND.W	6(R1), R10
	AND.W	12(R1), R5
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	8(R1), R11
	BIS.W	R5, R4
	MOV.W	R4, -8(R12)
	BIS.W	R7, R6
	MOV.W	R6, -6(R12)
	BIS.W	R9, R8
	MOV.W	R8, -4(R12)
	BIS.W	R11, R10
	MOV.W	R10, -2(R12)
	CMP.W	4(R1), R12 { JNE	.L150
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
	MOV.W	R12, 20(R1)
	MOV.W	R13, @R1
	MOV.W	R14, 6(R1)
	MOV.W	R1, R6
	ADD.W	#28, R6
	MOV.W	R6, 4(R1)
	MOV.W	R13, R6
	ADD.W	#72, R6
	MOV.W	R6, 18(R1)
	MOV.B	#0, R12
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R6
.L174:
	MOV.W	@R1, R15
	MOV.W	@R15, R8
	MOV.W	2(R15), R9
	MOV.W	4(R15), R10
	MOV.W	6(R15), R11
	ADD.W	#8, R15
	MOV.W	R15, @R1
	MOV.W	6(R1), R15
	MOV.W	@R15, 8(R1)
	MOV.W	2(R15), 12(R1)
	MOV.W	4(R15), 24(R1)
	MOV.W	6(R15), 26(R1)
	ADD.W	#8, R15
	MOV.W	R15, 6(R1)
	MOV.W	8(R1), R15
	ADD.W	R8, R15
	MOV.W	R15, 2(R1)
	MOV.B	#1, R15
	CMP.W	R8, 2(R1) { JLO	.L154
	MOV.B	#0, R15
.L154:
	MOV.W	12(R1), R5
	ADD.W	R9, R5
	MOV.B	#1, R7
	CMP.W	R9, R5 { JLO	.L155
	MOV.B	#0, R7
.L155:
	ADD.W	R5, R15
	MOV.B	#1, R4
	CMP.W	R5, R15 { JLO	.L156
	MOV.B	#0, R4
.L156:
	BIS.W	R4, R7
	ADD.W	2(R1), R12
	MOV.W	R12, 10(R1)
	MOV.B	#1, R12
	CMP.W	2(R1), 10(R1) { JLO	.L159
	MOV.B	#0, R12
.L159:
	ADD.W	R15, R13
	MOV.B	#1, R5
	CMP.W	R15, R13 { JLO	.L160
	MOV.B	#0, R5
.L160:
	ADD.W	R13, R12
	MOV.W	R12, 2(R1)
	MOV.B	#1, R12
	CMP.W	R13, 2(R1) { JLO	.L161
	MOV.B	#0, R12
.L161:
	BIS.W	R12, R5
	ADD.W	R7, R14
	MOV.B	#1, R15
	CMP.W	R7, R14 { JLO	.L162
	MOV.B	#0, R15
.L162:
	ADD.W	R14, R5
	MOV.B	#1, R12
	CMP.W	R14, R5 { JLO	.L163
	MOV.B	#0, R12
.L163:
	BIS.W	R12, R15
	ADD.W	R6, R15
	MOV.W	R15, 22(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, 14(R1)
	MOV.W	R14, 16(R1)
	MOV.W	R15, R7
	MOV.W	8(R1), R8
	MOV.W	12(R1), R9
	MOV.W	24(R1), R10
	MOV.W	26(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R6, R12
	MOV.W	R12, 8(R1)
	MOV.B	#1, R4
	CMP.W	R6, R12 { JLO	.L164
	MOV.B	#0, R4
.L164:
	ADD.W	14(R1), R13
	MOV.B	#1, R6
	CMP.W	14(R1), R13 { JLO	.L165
	MOV.B	#0, R6
.L165:
	ADD.W	R13, R4
	MOV.B	#1, R12
	CMP.W	R13, R4 { JLO	.L166
	MOV.B	#0, R12
.L166:
	BIS.W	R12, R6
	ADD.W	16(R1), R14
	MOV.B	#1, R12
	CMP.W	16(R1), R14 { JLO	.L167
	MOV.B	#0, R12
.L167:
	ADD.W	R14, R6
	MOV.B	#1, R13
	CMP.W	R14, R6 { JLO	.L168
	MOV.B	#0, R13
.L168:
	BIS.W	R13, R12
	ADD.W	R15, R7
	ADD.W	R12, R7
	MOV.W	10(R1), R8
	MOV.W	2(R1), R9
	MOV.W	R5, R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	8(R1), R8
	ADD.W	R12, R8
	MOV.B	#1, R9
	CMP.W	8(R1), R8 { JLO	.L169
	MOV.B	#0, R9
.L169:
	ADD.W	R4, R13
	MOV.B	#1, R10
	CMP.W	R4, R13 { JLO	.L170
	MOV.B	#0, R10
.L170:
	ADD.W	R13, R9
	MOV.B	#1, R12
	CMP.W	R13, R9 { JLO	.L171
	MOV.B	#0, R12
.L171:
	BIS.W	R12, R10
	ADD.W	R6, R14
	MOV.B	#1, R12
	CMP.W	R6, R14 { JLO	.L172
	MOV.B	#0, R12
.L172:
	ADD.W	R14, R10
	MOV.B	#1, R13
	CMP.W	R14, R10 { JLO	.L173
	MOV.B	#0, R13
.L173:
	BIS.W	R13, R12
	ADD.W	R15, R7
	ADD.W	R12, R7
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	10(R1), R12
	MOV.W	4(R1), R6
	MOV.W	R12, @R6
	BIS.W	2(R1), R13
	MOV.W	R13, 2(R6)
	MOV.W	R14, 4(R6)
	MOV.W	R15, 6(R6)
	ADD.W	#8, R6
	MOV.W	R6, 4(R1)
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R15, R6
	CMP.W	@R1, 18(R1) { JNE	.L174
	MOV.W	R1, R9
	ADD.W	#28, R9
	MOV.W	R9, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R10
	MOV.W	R12, R14
	MOV.W	R9, R13
	MOV.W	20(R1), R12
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
; framesize_locals:   170
; framesize_outgoing: 0
; framesize:          184
; elim ap -> fp       16
; elim fp -> sp       170
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#170, R1
	; end of prologue
	MOV.W	R12, R15
	MOV.W	R1, R14
	ADD.W	#2, R14
	MOV.W	R12, R9
	ADD.W	#80, R9
	MOV.W	R14, R10
.L177:
	MOV.W	#-4, R7
	MOV.W	#2047, R8
	SUB	@R15+, R7 { SUBC	@R15+, R8
	MOV.W	R7, @R10
	MOV.W	R8, 2(R10)
	ADD.W	#4, R10
	CMP.W	R9, R15 { JNE	.L177
	MOV.W	#-4, R8
	MOV.B	#127, R9
	SUB	80(R12), R8 { SUBC	82(R12), R9
	MOV.W	R8, 82(R1)
	MOV.W	R9, 84(R1)
	MOV.W	R13, R15
	ADD.W	#84, R15
	MOV.W	R14, R12
.L178:
	MOV.W	@R12+, R10
	MOV.W	@R12+, R11
	MOV.W	R10, R7
	MOV.W	R11, R8
	ADD	@R13+, R7 ; cy
	ADDC	@R13+, R8
	MOV.W	R7, -4(R12)
	MOV.W	R8, -2(R12)
	CMP.W	R15, R13 { JNE	.L178
	MOV.W	R1, R10
	ADD.W	#86, R10
	MOV.W	R14, R13
	ADD.W	#84, R13
	MOV.W	R10, R12
	MOV.W	R10, R5
.L179:
	MOV.W	@R14+, @R12
	MOV.W	@R14+, 2(R12)
	ADD.W	#4, R12
	CMP.W	R13, R14 { JNE	.L179
	MOV.W	168(R1), R13
	MOV.W	R13, R8
	AND.B	#31, R8
	MOV.W	R8, 168(R1)
	MOV.W	166(R1), R12
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	86(R1), R14 ; cy
	ADDC	88(R1), R15
	MOV.W	R14, 86(R1)
	MOV.W	R15, 88(R1)
	MOV.W	R10, R7
	ADD.W	#80, R7
	MOV.W	R7, @R1
	MOV.W	#-1, R8
	MOV.W	#511, R6
	MOV.B	#0, R9
	MOV.B	#0, R7
.L180:
	MOV.W	R10, R4
	ADD.W	#4, R10
	MOV.W	@R4, R12
	MOV.W	2(R4), R13
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	4(R4), R14 ; cy
	ADDC	6(R4), R15
	MOV.W	R14, @R10
	MOV.W	R15, 2(R10)
	MOV.W	-4(R10), R13
	MOV.W	-2(R10), R12
	AND.W	#511, R12
	MOV.W	R12, -2(R10)
	BIS.W	R13, R9
	BIS.W	R12, R7
	AND.W	R13, R8
	AND.W	R12, R6
	CMP.W	@R1, R10 { JNE	.L180
	MOV.W	166(R1), R4
	MOV.W	168(R1), R10
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R5, R12
	CALL	#memset
	INV.W	R8
	XOR.W	#511, R6
	BIS.W	R8, R6
	MOV.W	R6, R12
	ADD.W	#-1, R12
	BIC.W	R6, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	MOV.W	R12, R8
	MOV.W	R4, R13
	INV.W	R13
	MOV.W	R10, R12
	XOR.W	#31, R12
	BIS.W	R12, R13
	MOV.W	R13, R12
	ADD.W	#-1, R12
	BIC.W	R13, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	AND.B	R12, R8
	BIS.W	R4, R9
	BIS.W	R10, R7
	BIS.W	R7, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	BIS.B	R8, R12
	AND	#0xff, R12
	; start of epilogue
	ADD.W	#170, R1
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
