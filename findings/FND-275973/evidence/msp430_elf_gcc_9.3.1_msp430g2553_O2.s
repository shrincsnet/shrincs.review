// msp430_elf_gcc_9.3.1_msp430g2553_O2
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.file	"probe2.c"
.text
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
	MOV.W	R12, @R1
	MOV.W	#p521_sc_n+8, R5
	MOV.W	#25609, 4(R1)
	MOV.W	#-28360, 6(R1)
	MOV.W	#-18658, 16(R1)
	MOV.W	#-17553, 18(R1)
	MOV.B	#0, R12
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R15
	MOV.B	#1, R4
	BR	#.L23
.L25:
	MOV.W	@R5, 4(R1)
	MOV.W	2(R5), 6(R1)
	MOV.W	4(R5), 16(R1)
	MOV.W	6(R5), 18(R1)
	ADD.W	#8, R5
.L23:
	MOV.W	@R1, R10
	MOV.W	@R10, R6
	MOV.W	2(R10), R7
	MOV.W	4(R10), 2(R1)
	MOV.W	6(R10), 8(R1)
	ADD.W	#8, R10
	MOV.W	R10, @R1
	ADD.W	4(R1), R12
	MOV.W	R4, R11
	CMP.W	4(R1), R12 { JLO	.L2
	MOV.B	#0, R11
.L2:
	MOV.W	6(R1), R9
	ADD.W	R13, R9
	MOV.B	#1, R13
	CMP.W	6(R1), R9 { JLO	.L3
	MOV.B	#0, R13
.L3:
	ADD.W	R9, R11
	MOV.W	R4, R10
	CMP.W	R9, R11 { JLO	.L4
	MOV.B	#0, R10
.L4:
	BIS.W	R10, R13
	MOV.B	#0, R10
	ADD.W	R14, R13
	MOV.W	R4, R9
	CMP.W	R14, R13 { JLO	.L6
	MOV.B	#0, R9
.L6:
	BIS.W	R9, R10
	ADD.W	R10, R15
	MOV.W	R6, R8 { SUB.W	R12, R8
	MOV.W	R4, R10
	CMP.W	R8, R6 { JLO	.L7
	MOV.B	#0, R10
.L7:
	MOV.W	R7, R12 { SUB.W	R11, R12
	MOV.B	#1, R14
	CMP.W	R12, R7 { JLO	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R12, R9 { SUB.W	R10, R9
	MOV.W	R4, R10
	CMP.W	R9, R12 { JLO	.L9
	MOV.B	#0, R10
.L9:
	BIS.W	R10, R14
	MOV.W	#0, R11 { SUB.W	R13, R11
	MOV.B	#1, R12
	CMP.W	#0, R13 { JNE	.L10
	MOV.B	#0, R12
.L10:
	MOV.W	R11, R10 { SUB.W	R14, R10
	MOV.W	R4, R13
	CMP.W	R10, R11 { JLO	.L11
	MOV.B	#0, R13
.L11:
	BIS.W	R13, R12
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R12, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R12, 10(R1)
	MOV.W	R13, 12(R1)
	MOV.W	R14, 14(R1)
	MOV.W	R15, 20(R1)
	MOV.W	R6, R8
	MOV.W	R7, R9
	MOV.W	2(R1), R10
	MOV.W	8(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 2(R1)
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 8(R1)
	MOV.W	4(R1), R8
	MOV.W	6(R1), R9
	MOV.W	16(R1), R10
	MOV.W	18(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R15, R9
	MOV.W	2(R1), R8
	SUB.W	R12, R8
	MOV.W	R4, R15
	CMP.W	R8, 2(R1) { JLO	.L12
	MOV.B	#0, R15
.L12:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R10
	CMP.W	R12, R6 { JLO	.L13
	MOV.B	#0, R10
.L13:
	MOV.W	R12, R13 { SUB.W	R15, R13
	MOV.W	R4, R15
	CMP.W	R13, R12 { JLO	.L14
	MOV.B	#0, R15
.L14:
	BIS.W	R15, R10
	MOV.W	R7, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R7 { JLO	.L15
	MOV.B	#0, R14
.L15:
	MOV.W	R15, R12 { SUB.W	R10, R12
	MOV.W	R4, R10
	CMP.W	R12, R15 { JLO	.L16
	MOV.B	#0, R10
.L16:
	BIS.W	R10, R14
	MOV.W	8(R1), R15
	SUB.W	R9, R15
	SUB.W	R14, R15
	ADD.W	10(R1), R8
	MOV.W	R4, R9
	CMP.W	10(R1), R8 { JLO	.L17
	MOV.B	#0, R9
.L17:
	ADD.W	12(R1), R13
	MOV.B	#1, R10
	CMP.W	12(R1), R13 { JLO	.L18
	MOV.B	#0, R10
.L18:
	ADD.W	R13, R9
	MOV.W	R4, R14
	CMP.W	R13, R9 { JLO	.L19
	MOV.B	#0, R14
.L19:
	BIS.W	R14, R10
	ADD.W	14(R1), R12
	MOV.B	#1, R11
	CMP.W	14(R1), R12 { JLO	.L20
	MOV.B	#0, R11
.L20:
	ADD.W	R12, R10
	MOV.W	R4, R13
	CMP.W	R12, R10 { JLO	.L21
	MOV.B	#0, R13
.L21:
	BIS.W	R13, R11
	ADD.W	20(R1), R15
	ADD.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	#p521_sc_n+72, R10
	CMP.W	R5, R10 { JNE	.L25
	MOV.B	#1, R13
	SUB.W	R12, R13
	MOV.W	R13, R12
	; start of epilogue
	ADD.W	#22, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_gte_n, .-p521_sc_gte_n
	.balign 2
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
; start of function
; framesize_regs:     14
; framesize_locals:   50
; framesize_outgoing: 0
; framesize:          64
; elim ap -> fp       16
; elim fp -> sp       50
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#50, R1
	; end of prologue
	MOV.W	R14, 48(R1)
	MOV.W	48(R1), R10
	MOV.W	R10, R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	MOV.B	#0, R7
	SUB.W	R10, R7
	MOV.W	R7, 44(R1)
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L27
	MOV.B	#0, R9
.L27:
	MOV.W	#0, R14 { SUB.W	R15, R14
	MOV.B	#1, R8
	CMP.W	#0, R15 { JNE	.L28
	MOV.B	#0, R8
.L28:
	MOV.W	R14, R7
	SUB.W	R9, R7
	MOV.W	R7, 32(R1)
	MOV.B	#1, R9
	CMP.W	R7, R14 { JLO	.L29
	MOV.B	#0, R9
.L29:
	BIS.W	R9, R8
	MOV.B	#1, R9
	CMP.W	#0, R14 { JNE	.L30
	MOV.B	#0, R9
.L30:
	MOV.W	R14, R7
	SUB.W	R8, R7
	MOV.W	R7, 34(R1)
	MOV.B	#1, R8
	CMP.W	R7, R14 { JLO	.L31
	MOV.B	#0, R8
.L31:
	BIS.W	R8, R9
	SUB.W	R9, R14
	MOV.W	R14, 40(R1)
	MOV.W	R10, R7
	ADD.W	#-1, R7
	MOV.W	R7, 46(R1)
	MOV.B	#1, R8
	CMP.W	#0, R10 { JNE	.L32
	MOV.B	#0, R8
.L32:
	MOV.W	R15, R14
	ADD.W	#-1, R14
	MOV.B	#1, R9
	CMP.W	#0, R15 { JNE	.L33
	MOV.B	#0, R9
.L33:
	ADD.W	R14, R8
	MOV.W	R8, 36(R1)
	MOV.B	#1, R10
	CMP.W	R14, R8 { JLO	.L34
	MOV.B	#0, R10
.L34:
	BIS.W	R10, R9
	MOV.B	#1, R10
	CMP.W	R15, R14 { JLO	.L35
	MOV.B	#0, R10
.L35:
	ADD.W	R14, R9
	MOV.W	R9, 38(R1)
	MOV.B	#1, R15
	CMP.W	R14, R9 { JLO	.L36
	MOV.B	#0, R15
.L36:
	BIS.W	R15, R10
	ADD.W	R14, R10
	MOV.W	R10, 42(R1)
	MOV.W	R13, 6(R1)
	MOV.W	R12, 4(R1)
	MOV.W	#p521_sc_n+8, 2(R1)
	MOV.W	#25609, R10
	MOV.W	#-28360, @R1
	MOV.W	#-18658, 26(R1)
	MOV.W	#-17553, 28(R1)
	MOV.B	#0, R6
	MOV.W	#0, 8(R1)
	MOV.B	#0, R7
	MOV.W	#0, 10(R1)
	MOV.B	#1, R5
	MOV.W	R10, R4
	BR	#.L58
.L59:
	MOV.W	2(R1), R14
	MOV.W	@R14, R4
	MOV.W	2(R14), @R1
	MOV.W	4(R14), 26(R1)
	MOV.W	6(R14), 28(R1)
	ADD.W	#8, R14
	MOV.W	R14, 2(R1)
.L58:
	MOV.W	6(R1), R8
	MOV.W	@R8, 12(R1)
	MOV.W	2(R8), 14(R1)
	MOV.W	4(R8), 20(R1)
	MOV.W	6(R8), 22(R1)
	ADD.W	#8, R8
	MOV.W	R8, 6(R1)
	ADD.W	R4, R6
	MOV.W	R5, R14
	CMP.W	R4, R6 { JLO	.L37
	MOV.B	#0, R14
.L37:
	MOV.W	@R1, R13
	ADD.W	8(R1), R13
	MOV.B	#1, R10
	CMP.W	@R1, R13 { JLO	.L38
	MOV.B	#0, R10
.L38:
	ADD.W	R13, R14
	MOV.W	R5, R12
	CMP.W	R13, R14 { JLO	.L39
	MOV.B	#0, R12
.L39:
	BIS.W	R12, R10
	MOV.B	#0, R15
	ADD.W	R7, R10
	MOV.W	R5, R12
	CMP.W	R7, R10 { JLO	.L41
	MOV.B	#0, R12
.L41:
	BIS.W	R12, R15
	ADD.W	10(R1), R15
	MOV.W	12(R1), R7
	SUB.W	R6, R7
	MOV.W	R7, 18(R1)
	MOV.W	R5, R9
	CMP.W	R7, 12(R1) { JLO	.L42
	MOV.B	#0, R9
.L42:
	MOV.W	14(R1), R12
	SUB.W	R14, R12
	MOV.B	#1, R13
	CMP.W	R12, 14(R1) { JLO	.L43
	MOV.B	#0, R13
.L43:
	MOV.W	R12, R7
	SUB.W	R9, R7
	MOV.W	R7, 16(R1)
	MOV.W	R5, R14
	CMP.W	R7, R12 { JLO	.L44
	MOV.B	#0, R14
.L44:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R10, R14
	MOV.B	#1, R12
	CMP.W	#0, R10 { JNE	.L45
	MOV.B	#0, R12
.L45:
	MOV.W	R14, R7
	SUB.W	R13, R7
	MOV.W	R7, 8(R1)
	MOV.W	R5, R13
	CMP.W	R7, R14 { JLO	.L46
	MOV.B	#0, R13
.L46:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R15, R13
	SUB.W	R12, R13
	MOV.W	R13, 24(R1)
	MOV.W	12(R1), R8
	MOV.W	14(R1), R9
	MOV.W	20(R1), R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 10(R1)
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 30(R1)
	MOV.W	R4, R8
	MOV.W	@R1, R9
	MOV.W	26(R1), R10
	MOV.W	28(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	10(R1), R8
	SUB.W	R12, R8
	MOV.W	R8, @R1
	MOV.W	R5, R10
	CMP.W	R8, 10(R1) { JLO	.L47
	MOV.B	#0, R10
.L47:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L48
	MOV.B	#0, R13
.L48:
	MOV.W	R12, R6 { SUB.W	R10, R6
	MOV.W	R5, R10
	CMP.W	R6, R12 { JLO	.L49
	MOV.B	#0, R10
.L49:
	BIS.W	R10, R13
	MOV.W	R7, R10 { SUB.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R10, R7 { JLO	.L50
	MOV.B	#0, R12
.L50:
	MOV.W	R10, R7 { SUB.W	R13, R7
	MOV.W	R5, R13
	CMP.W	R7, R10 { JLO	.L51
	MOV.B	#0, R13
.L51:
	BIS.W	R13, R12
	MOV.W	30(R1), R4
	SUB.W	R15, R4
	SUB.W	R12, R4
	MOV.W	18(R1), R8
	MOV.W	16(R1), R9
	MOV.W	8(R1), R10
	MOV.W	24(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	@R1, R8
	ADD.W	R12, R8
	MOV.W	R5, R9
	CMP.W	@R1, R8 { JLO	.L52
	MOV.B	#0, R9
.L52:
	ADD.W	R6, R13
	MOV.B	#1, R10
	CMP.W	R6, R13 { JLO	.L53
	MOV.B	#0, R10
.L53:
	ADD.W	R13, R9
	MOV.W	R5, R12
	CMP.W	R13, R9 { JLO	.L54
	MOV.B	#0, R12
.L54:
	BIS.W	R12, R10
	ADD.W	R7, R14
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L55
	MOV.B	#0, R12
.L55:
	ADD.W	R14, R10
	MOV.W	R5, R13
	CMP.W	R14, R10 { JLO	.L56
	MOV.B	#0, R13
.L56:
	BIS.W	R13, R12
	ADD.W	R15, R4
	ADD.W	R12, R4
	MOV.W	R4, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, 8(R1)
	MOV.W	R14, R7
	MOV.W	R15, 10(R1)
	MOV.W	R4, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	18(R1), R12
	BIS.W	16(R1), R13
	AND.W	44(R1), R12
	AND.W	32(R1), R13
	AND.W	34(R1), R14
	AND.W	40(R1), R15
	MOV.W	12(R1), R9
	AND.W	46(R1), R9
	MOV.W	14(R1), R10
	AND.W	36(R1), R10
	MOV.W	20(R1), R11
	AND.W	38(R1), R11
	MOV.W	R11, R4
	MOV.W	22(R1), R8
	AND.W	42(R1), R8
	BIS.W	R9, R12
	MOV.W	4(R1), R11
	MOV.W	R12, @R11
	BIS.W	R10, R13
	MOV.W	R13, 2(R11)
	BIS.W	R4, R14
	MOV.W	R14, 4(R11)
	BIS.W	R8, R15
	MOV.W	R15, 6(R11)
	ADD.W	#8, R11
	MOV.W	R11, 4(R1)
	MOV.W	#p521_sc_n+72, R12
	CMP.W	2(R1), R12 { JNE	.L59
	; start of epilogue
	ADD.W	#50, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.global	__mspabi_mpyll
	.balign 2
	.type	p521_scalar_set_b66, @function
p521_scalar_set_b66:
; start of function
; framesize_regs:     14
; framesize_locals:   200
; framesize_outgoing: 0
; framesize:          214
; elim ap -> fp       16
; elim fp -> sp       200
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#200, R1
	; end of prologue
	MOV.W	R12, 54(R1)
	MOV.W	R13, 16(R1)
	MOV.W	R14, 12(R1)
	ADD.W	#58, R13
	MOV.W	R13, 6(R1)
	MOV.W	R1, R8
	ADD.W	#56, R8
	MOV.W	R8, 2(R1)
	MOV.W	R8, 8(R1)
	MOV.W	R1, R12
	ADD.W	#120, R12
	MOV.W	R12, 10(R1)
	MOV.W	R13, 4(R1)
.L61:
	MOV.W	4(R1), R13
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
	MOV.W	4(R1), R14
	MOV.B	1(R14), R8
	MOV.B	#0, R11
	MOV.B	#48, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	4(R1), R15
	MOV.B	7(R15), R15
	BIS.W	R15, R7
	MOV.W	4(R1), R12
	MOV.B	2(R12), R8
	MOV.B	#0, R11
	MOV.B	#40, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	4(R1), R13
	MOV.B	3(R13), R8
	MOV.B	#0, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	4(R1), R14
	MOV.B	4(R14), R8
	MOV.B	#0, R11
	MOV.B	#24, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	4(R1), R15
	MOV.B	5(R15), R8
	MOV.B	#0, R11
	MOV.B	#16, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	4(R1), R12
	MOV.B	6(R12), R8
	MOV.B	#0, R11
	MOV.B	#8, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	MOV.W	8(R1), R8
	MOV.W	R7, @R8
	BIS.W	R4, R13
	MOV.W	R13, 2(R8)
	BIS.W	R14, R5
	MOV.W	R5, 4(R8)
	BIS.W	R15, R6
	MOV.W	R6, 6(R8)
	ADD.W	#8, R8
	MOV.W	R8, 8(R1)
	ADD.W	#-8, 4(R1)
	CMP.W	R8, 10(R1) { JNE	.L61
	MOV.W	16(R1), R13
	MOV.B	@R13, R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	MOV.B	1(R13), R14
	BIS.W	R12, R14
	MOV.W	R14, 8(R1)
	MOV.W	R14, 120(R1)
	MOV.W	#0, 122(R1)
	MOV.W	#0, 124(R1)
	MOV.W	#0, 126(R1)
	MOV.W	R14, R8
	MOV.B	#0, R11
	MOV.B	#9, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 34(R1)
	MOV.W	R13, 36(R1)
	MOV.W	R14, 38(R1)
	MOV.W	R15, 40(R1)
	CMP.W	#0, 12(R1) { JEQ	.L62
	MOV.W	R1, R12
	ADD.W	#56, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R7
	MOV.B	#0, R8
	SUB.W	34(R1), R8
	MOV.B	#1, R14
	CMP.W	#0, 34(R1) { JEQ	.L123
	MOV.B	#0, R12
	SUB.W	36(R1), R12
	MOV.B	#1, R13
	CMP.W	#0, 36(R1) { JEQ	.L124
.L64:
	MOV.W	R12, R9 { SUB.W	R14, R9
	MOV.B	#1, R14
	CMP.W	R9, R12 { JHS	.L125
.L65:
	BIS.W	R14, R13
	MOV.B	#0, R14
	SUB.W	38(R1), R14
	MOV.B	#1, R12
	CMP.W	#0, 38(R1) { JEQ	.L126
.L66:
	MOV.W	R14, R10 { SUB.W	R13, R10
	MOV.B	#1, R13
	CMP.W	R10, R14 { JHS	.L127
.L67:
	BIS.W	R13, R12
	MOV.B	#0, R11
	SUB.W	40(R1), R11
	SUB.W	R12, R11
	BIS.W	34(R1), R8
	BIS.W	36(R1), R9
	BIS.W	38(R1), R10
	BIS.W	40(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	BIS.W	R7, R12
	MOV.W	12(R1), R15
	MOV.W	R12, @R15
	MOV.W	16(R1), R8
	MOV.B	@R8, R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	RLA.W	R12
	MOV.B	1(R8), R10
	BIS.W	R12, R10
	MOV.W	R10, 8(R1)
	MOV.W	R10, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#9, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 34(R1)
	MOV.W	R13, 36(R1)
	MOV.W	R14, 38(R1)
	MOV.W	R15, 40(R1)
.L62:
	MOV.W	R1, R12
	ADD.W	#128, R12
	MOV.W	R12, @R1
	MOV.W	R1, R13
	ADD.W	#192, R13
	MOV.W	R13, 10(R1)
	MOV.W	R12, 4(R1)
.L68:
	MOV.W	6(R1), R15
	MOV.B	@R15, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
	MOV.B	#56, R12
	CALL	#__mspabi_sllll
	MOV.W	R12, R7
	MOV.W	R13, R4
	MOV.W	R14, R5
	MOV.W	R15, R6
	MOV.W	6(R1), R12
	MOV.B	1(R12), R8
	MOV.B	#0, R11
	MOV.B	#48, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	6(R1), R13
	MOV.B	7(R13), R13
	BIS.W	R13, R7
	MOV.W	6(R1), R14
	MOV.B	2(R14), R8
	MOV.B	#0, R11
	MOV.B	#40, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	6(R1), R15
	MOV.B	3(R15), R8
	MOV.B	#0, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	6(R1), R12
	MOV.B	4(R12), R8
	MOV.B	#0, R11
	MOV.B	#24, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	6(R1), R13
	MOV.B	5(R13), R8
	MOV.B	#0, R11
	MOV.B	#16, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	BIS.W	R13, R4
	BIS.W	R14, R5
	BIS.W	R15, R6
	MOV.W	6(R1), R14
	MOV.B	6(R14), R8
	MOV.B	#0, R11
	MOV.B	#8, R12
	CALL	#__mspabi_sllll
	BIS.W	R12, R7
	MOV.W	4(R1), R8
	MOV.W	R7, @R8
	BIS.W	R4, R13
	MOV.W	R13, 2(R8)
	BIS.W	R14, R5
	MOV.W	R5, 4(R8)
	BIS.W	R15, R6
	MOV.W	R6, 6(R8)
	ADD.W	#8, R8
	MOV.W	R8, 4(R1)
	ADD.W	#-8, 6(R1)
	CMP.W	R8, 10(R1) { JNE	.L68
	MOV.W	8(R1), R10
	AND.W	#511, R10
	MOV.W	R10, 192(R1)
	MOV.W	#0, 194(R1)
	MOV.W	#0, 196(R1)
	MOV.W	#0, 198(R1)
	MOV.W	#p521_sc_nc+8, 16(R1)
	MOV.B	#168, R12
	ADD.W	R1, R12
	MOV.W	R12, 52(R1)
	MOV.W	R1, R13
	ADD.W	#128, R13
	MOV.W	R13, 6(R1)
	MOV.W	#-25609, R8
	MOV.W	#28359, R9
	MOV.W	#18657, R4
	MOV.W	#17552, 12(R1)
	MOV.W	#0, 4(R1)
	MOV.W	#0, 14(R1)
	MOV.W	#0, 10(R1)
	MOV.W	#0, 8(R1)
	MOV.B	#1, R5
	MOV.W	R4, 22(R1)
.L105:
	MOV.W	34(R1), R12
	MOV.W	36(R1), R13
	MOV.W	38(R1), R14
	MOV.W	40(R1), R15
	MOV.B	#0, R10
	MOV.B	#0, R11
	CALL	#__mspabi_mpyll
	MOV.W	R12, R4
	MOV.W	R13, R6
	MOV.W	R14, 18(R1)
	MOV.W	R15, R7
	MOV.W	22(R1), R10
	MOV.W	12(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R8
	MOV.W	R13, R9
	MOV.W	R14, R10
	MOV.W	R15, R11
	MOV.W	34(R1), R12
	MOV.W	36(R1), R13
	MOV.W	38(R1), R14
	MOV.W	40(R1), R15
	CALL	#__mspabi_mpyll
	MOV.W	R12, 24(R1)
	MOV.W	R13, 28(R1)
	MOV.W	R14, 42(R1)
	MOV.W	R15, 44(R1)
	MOV.W	R4, R8
	MOV.W	R6, R9
	MOV.W	18(R1), R10
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	24(R1), R8
	ADD.W	R12, R8
	MOV.W	R8, 22(R1)
	MOV.W	R5, R9
	CMP.W	R12, R8 { JLO	.L69
	MOV.B	#0, R9
.L69:
	MOV.W	28(R1), R10
	ADD.W	R13, R10
	MOV.B	#1, R12
	CMP.W	R13, R10 { JLO	.L70
	MOV.B	#0, R12
.L70:
	ADD.W	R10, R9
	MOV.W	R9, 12(R1)
	MOV.W	R5, R13
	CMP.W	R10, R9 { JLO	.L71
	MOV.B	#0, R13
.L71:
	BIS.W	R13, R12
	MOV.B	#0, R13
	ADD.W	R14, R12
	MOV.W	R12, 18(R1)
	MOV.W	R5, R12
	CMP.W	R14, 18(R1) { JLO	.L73
	MOV.B	#0, R12
.L73:
	BIS.W	R12, R13
	ADD.W	R15, R13
	MOV.W	R13, 26(R1)
	MOV.W	22(R1), R8
	MOV.W	12(R1), R9
	MOV.W	18(R1), R10
	MOV.W	R13, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	MOV.W	R14, 46(R1)
	MOV.W	R15, 48(R1)
	BIS.W	R12, R4
	BIS.W	R13, R6
	MOV.W	6(R1), R10
	MOV.W	@R10, R8
	MOV.W	2(R10), R9
	MOV.W	R10, R12
	MOV.W	4(R10), R10
	MOV.W	6(R12), R11
	ADD.W	#8, R12
	MOV.W	R12, 6(R1)
	MOV.W	R8, R14
	ADD.W	R4, R14
	MOV.W	R5, R12
	CMP.W	R8, R14 { JLO	.L74
	MOV.B	#0, R12
.L74:
	MOV.W	R9, R15
	ADD.W	R6, R15
	MOV.B	#1, R13
	CMP.W	R9, R15 { JLO	.L75
	MOV.B	#0, R13
.L75:
	ADD.W	R15, R12
	MOV.W	R5, R7
	CMP.W	R15, R12 { JLO	.L76
	MOV.B	#0, R7
.L76:
	BIS.W	R7, R13
	MOV.W	4(R1), R15
	ADD.W	R14, R15
	MOV.W	R15, 4(R1)
	MOV.W	R5, R7
	CMP.W	R14, R15 { JLO	.L79
	MOV.B	#0, R7
.L79:
	MOV.W	14(R1), R15
	ADD.W	R12, R15
	MOV.B	#1, R14
	CMP.W	R12, R15 { JLO	.L80
	MOV.B	#0, R14
.L80:
	ADD.W	R15, R7
	MOV.W	R7, 14(R1)
	MOV.W	R5, R12
	CMP.W	R15, R7 { JLO	.L81
	MOV.B	#0, R12
.L81:
	BIS.W	R12, R14
	MOV.W	10(R1), R12
	ADD.W	R13, R12
	MOV.B	#1, R15
	CMP.W	R13, R12 { JLO	.L82
	MOV.B	#0, R15
.L82:
	ADD.W	R12, R14
	MOV.W	R14, 20(R1)
	MOV.W	R5, R13
	CMP.W	R12, R14 { JLO	.L83
	MOV.B	#0, R13
.L83:
	BIS.W	R13, R15
	ADD.W	8(R1), R15
	MOV.W	R15, 8(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 10(R1)
	MOV.W	R13, 30(R1)
	MOV.W	R14, 32(R1)
	MOV.W	R15, 50(R1)
	MOV.W	R4, R8
	MOV.W	R6, R9
	MOV.W	46(R1), R10
	MOV.W	48(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	10(R1), R7
	ADD.W	R12, R7
	MOV.W	R5, R12
	CMP.W	10(R1), R7 { JLO	.L84
	MOV.B	#0, R12
.L84:
	ADD.W	30(R1), R13
	MOV.B	#1, R4
	CMP.W	30(R1), R13 { JLO	.L85
	MOV.B	#0, R4
.L85:
	ADD.W	R13, R12
	MOV.W	R12, 10(R1)
	MOV.W	R5, R12
	CMP.W	R13, 10(R1) { JLO	.L86
	MOV.B	#0, R12
.L86:
	BIS.W	R12, R4
	ADD.W	32(R1), R14
	MOV.B	#1, R12
	CMP.W	32(R1), R14 { JLO	.L87
	MOV.B	#0, R12
.L87:
	ADD.W	R14, R4
	MOV.W	R5, R13
	CMP.W	R14, R4 { JLO	.L88
	MOV.B	#0, R13
.L88:
	BIS.W	R13, R12
	MOV.W	50(R1), R6
	ADD.W	R15, R6
	ADD.W	R12, R6
	MOV.W	4(R1), R8
	MOV.W	14(R1), R9
	MOV.W	20(R1), R10
	MOV.W	8(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R7, R12
	MOV.W	R12, 20(R1)
	MOV.W	R5, R12
	CMP.W	R7, 20(R1) { JLO	.L89
	MOV.B	#0, R12
.L89:
	ADD.W	10(R1), R13
	MOV.B	#1, R7
	CMP.W	10(R1), R13 { JLO	.L90
	MOV.B	#0, R7
.L90:
	ADD.W	R13, R12
	MOV.W	R12, 8(R1)
	MOV.W	R5, R12
	CMP.W	R13, 8(R1) { JLO	.L91
	MOV.B	#0, R12
.L91:
	BIS.W	R12, R7
	ADD.W	R4, R14
	MOV.B	#1, R12
	CMP.W	R4, R14 { JLO	.L92
	MOV.B	#0, R12
.L92:
	ADD.W	R14, R7
	MOV.W	R5, R13
	CMP.W	R14, R7 { JLO	.L93
	MOV.B	#0, R13
.L93:
	BIS.W	R13, R12
	ADD.W	R6, R15
	ADD.W	R15, R12
	MOV.W	R12, 10(R1)
	MOV.W	20(R1), R8
	MOV.W	8(R1), R9
	MOV.W	R7, R10
	MOV.W	R12, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	4(R1), R12
	MOV.W	6(R1), R8
	MOV.W	R12, -8(R8)
	BIS.W	14(R1), R13
	MOV.W	R13, -6(R8)
	MOV.W	R14, -4(R8)
	MOV.W	R15, -2(R8)
	MOV.W	24(R1), R8
	MOV.W	28(R1), R9
	MOV.W	42(R1), R10
	MOV.W	44(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R4
	MOV.W	R13, R6
	MOV.W	R14, 14(R1)
	MOV.W	R15, 24(R1)
	MOV.W	22(R1), R8
	MOV.W	12(R1), R9
	MOV.W	18(R1), R10
	MOV.W	26(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R4, R12
	MOV.W	R12, 12(R1)
	MOV.W	R5, R12
	CMP.W	R4, 12(R1) { JLO	.L94
	MOV.B	#0, R12
.L94:
	ADD.W	R6, R13
	MOV.B	#1, R4
	CMP.W	R6, R13 { JLO	.L95
	MOV.B	#0, R4
.L95:
	ADD.W	R13, R12
	MOV.W	R12, 4(R1)
	MOV.W	R5, R12
	CMP.W	R13, 4(R1) { JLO	.L96
	MOV.B	#0, R12
.L96:
	BIS.W	R12, R4
	ADD.W	14(R1), R14
	MOV.B	#1, R12
	CMP.W	14(R1), R14 { JLO	.L97
	MOV.B	#0, R12
.L97:
	ADD.W	R14, R4
	MOV.W	R5, R13
	CMP.W	R14, R4 { JLO	.L98
	MOV.B	#0, R13
.L98:
	BIS.W	R13, R12
	MOV.W	24(R1), R6
	ADD.W	R15, R6
	ADD.W	R12, R6
	MOV.W	20(R1), R8
	MOV.W	8(R1), R9
	MOV.W	R7, R10
	MOV.W	10(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R13, R9
	MOV.W	R14, R10
	MOV.W	R15, R14
	ADD.W	12(R1), R12
	MOV.W	R5, R15
	CMP.W	12(R1), R12 { JLO	.L99
	MOV.B	#0, R15
.L99:
	ADD.W	4(R1), R9
	MOV.B	#1, R13
	CMP.W	4(R1), R9 { JLO	.L100
	MOV.B	#0, R13
.L100:
	ADD.W	R9, R15
	MOV.W	R5, R8
	CMP.W	R9, R15 { JLO	.L101
	MOV.B	#0, R8
.L101:
	BIS.W	R8, R13
	ADD.W	R4, R10
	MOV.B	#1, R9
	CMP.W	R4, R10 { JLO	.L102
	MOV.B	#0, R9
.L102:
	ADD.W	R10, R13
	MOV.W	R5, R8
	CMP.W	R10, R13 { JLO	.L103
	MOV.B	#0, R8
.L103:
	BIS.W	R8, R9
	ADD.W	R6, R14
	MOV.W	R12, 4(R1)
	MOV.W	R15, 14(R1)
	MOV.W	R13, 10(R1)
	ADD.W	R14, R9
	MOV.W	R9, 8(R1)
	CMP.W	6(R1), 52(R1) { JEQ	.L104
	MOV.W	16(R1), R10
	MOV.W	@R10, R8
	MOV.W	2(R10), R9
	MOV.W	4(R10), 22(R1)
	MOV.W	6(R10), 12(R1)
	ADD.W	#8, R10
	MOV.W	R10, 16(R1)
	BR	#.L105
.L104:
	MOV.W	R1, R4
	ADD.W	#168, R4
	MOV.B	#200, R12
	ADD.W	R1, R12
	MOV.W	R12, 18(R1)
	MOV.W	14(R1), R6
	MOV.W	10(R1), R5
.L116:
	MOV.W	@R4, R8
	MOV.W	2(R4), R9
	MOV.W	4(R4), R10
	MOV.W	6(R4), R11
	ADD.W	#8, R4
	MOV.W	4(R1), R13
	ADD.W	R8, R13
	MOV.W	R13, 16(R1)
	MOV.B	#1, R12
	CMP.W	R8, R13 { JLO	.L106
	MOV.B	#0, R12
.L106:
	ADD.W	R9, R6
	MOV.B	#1, R7
	CMP.W	R9, R6 { JLO	.L107
	MOV.B	#0, R7
.L107:
	ADD.W	R6, R12
	MOV.W	R12, 6(R1)
	MOV.B	#1, R12
	CMP.W	R6, 6(R1) { JLO	.L108
	MOV.B	#0, R12
.L108:
	BIS.W	R12, R7
	MOV.B	#0, R6
	ADD.W	R5, R7
	MOV.B	#1, R12
	CMP.W	R5, R7 { JLO	.L110
	MOV.B	#0, R12
.L110:
	BIS.W	R12, R6
	ADD.W	8(R1), R6
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 4(R1)
	MOV.W	R13, R5
	MOV.W	R14, 8(R1)
	MOV.W	R15, 12(R1)
	MOV.W	16(R1), R8
	MOV.W	6(R1), R9
	MOV.W	R7, R10
	MOV.W	R6, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	4(R1), R8
	ADD.W	R12, R8
	MOV.B	#1, R9
	CMP.W	4(R1), R8 { JLO	.L111
	MOV.B	#0, R9
.L111:
	ADD.W	R5, R13
	MOV.B	#1, R10
	CMP.W	R5, R13 { JLO	.L112
	MOV.B	#0, R10
.L112:
	ADD.W	R13, R9
	MOV.B	#1, R12
	CMP.W	R13, R9 { JLO	.L113
	MOV.B	#0, R12
.L113:
	BIS.W	R12, R10
	ADD.W	8(R1), R14
	MOV.B	#1, R7
	CMP.W	8(R1), R14 { JLO	.L114
	MOV.B	#0, R7
.L114:
	ADD.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R14, R10 { JLO	.L115
	MOV.B	#0, R12
.L115:
	BIS.W	R12, R7
	ADD.W	12(R1), R15
	ADD.W	R15, R7
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 4(R1)
	MOV.W	R13, R6
	MOV.W	R14, R5
	MOV.W	R15, 8(R1)
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	16(R1), R12
	MOV.W	R12, -8(R4)
	BIS.W	6(R1), R13
	MOV.W	R13, -6(R4)
	MOV.W	R14, -4(R4)
	MOV.W	R15, -2(R4)
	CMP.W	R4, 18(R1) { JNE	.L116
	MOV.W	R1, R12
	ADD.W	#128, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R14
	MOV.W	R1, R13
	ADD.W	#128, R13
	MOV.W	54(R1), R12
	CALL	#p521_sc_csub_n
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#128, R12
	CALL	#memset
	MOV.W	@R1, R14
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#56, R12
	CALL	#memset
	MOV.W	2(R1), R15
	; start of epilogue
	ADD.W	#200, R1
	BR	#__mspabi_func_epilog_7
.L127:
	MOV.B	#0, R13
	BR	#.L67
.L126:
	MOV.B	#0, R12
	MOV.W	R14, R10 { SUB.W	R13, R10
	MOV.B	#1, R13
	CMP.W	R10, R14 { JLO	.L67
	BR	#.L127
.L125:
	MOV.B	#0, R14
	BIS.W	R14, R13
	MOV.B	#0, R14
	SUB.W	38(R1), R14
	MOV.B	#1, R12
	CMP.W	#0, 38(R1) { JNE	.L66
	BR	#.L126
.L124:
	MOV.B	#0, R13
	MOV.W	R12, R9 { SUB.W	R14, R9
	MOV.B	#1, R14
	CMP.W	R9, R12 { JLO	.L65
	BR	#.L125
.L123:
	MOV.B	#0, R14
	MOV.B	#0, R12
	SUB.W	36(R1), R12
	MOV.B	#1, R13
	CMP.W	#0, 36(R1) { JNE	.L64
	BR	#.L124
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
	MOV.W	R12, R7
	MOV.W	#0, 12(R1)
	MOV.W	R1, R14
	ADD.W	#12, R14
	CALL	#p521_scalar_set_b66
	MOV.W	12(R1), R6
	ADD.W	#-1, R6
	BIC.W	12(R1), R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	MOV.W	R7, R4
	ADD.W	#72, R4
	MOV.W	R7, R12
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L129:
	MOV.W	@R12, R5
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R5, R8
	BIS.W	R15, R9
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R12, R4 { JNE	.L129
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R9, R8
	MOV.W	#0, R9 { SUB.W	R8, R9
	BIS.W	R8, R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	AND.B	R9, R6
	XOR.B	#1, R6
	MOV.W	R6, R12
	AND.B	#1, R12
	MOV.W	R12, 14(R1)
	MOV.W	14(R1), R14
	MOV.W	R14, R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	MOV.W	R14, R12
	ADD.W	#-1, R12
	MOV.W	R12, 8(R1)
	MOV.B	#1, R15
	CMP.W	#0, R14 { JNE	.L130
	MOV.B	#0, R15
.L130:
	MOV.W	R13, R12
	ADD.W	#-1, R12
	MOV.B	#1, R10
	CMP.W	#0, R13 { JNE	.L131
	MOV.B	#0, R10
.L131:
	ADD.W	R12, R15
	MOV.W	R15, @R1
	MOV.B	#1, R15
	CMP.W	R12, @R1 { JLO	.L132
	MOV.B	#0, R15
.L132:
	BIS.W	R15, R10
	MOV.B	#1, R15
	CMP.W	R13, R12 { JLO	.L133
	MOV.B	#0, R15
.L133:
	ADD.W	R12, R10
	MOV.W	R10, 2(R1)
	MOV.B	#1, R10
	CMP.W	R12, 2(R1) { JLO	.L134
	MOV.B	#0, R10
.L134:
	BIS.W	R10, R15
	ADD.W	R12, R15
	MOV.W	R15, 4(R1)
	MOV.B	#0, R12
	SUB.W	R14, R12
	MOV.W	R12, 10(R1)
	MOV.B	#1, R15
	CMP.W	#0, R14 { JNE	.L135
	MOV.B	#0, R15
.L135:
	MOV.W	#0, R12 { SUB.W	R13, R12
	MOV.B	#1, R14
	CMP.W	#0, R13 { JNE	.L136
	MOV.B	#0, R14
.L136:
	MOV.W	R12, R5 { SUB.W	R15, R5
	MOV.B	#1, R13
	CMP.W	R5, R12 { JLO	.L137
	MOV.B	#0, R13
.L137:
	BIS.W	R13, R14
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L138
	MOV.B	#0, R13
.L138:
	MOV.W	R12, R4 { SUB.W	R14, R4
	MOV.B	#1, R14
	CMP.W	R4, R12 { JLO	.L139
	MOV.B	#0, R14
.L139:
	BIS.W	R14, R13
	SUB.W	R13, R12
	MOV.W	R12, 6(R1)
	MOV.W	#p521_scalar_zero+8, R12
	MOV.B	#0, R11
	MOV.B	#0, R15
	MOV.B	#0, R14
	MOV.B	#0, R13
	BR	#.L141
.L143:
	MOV.W	@R12, R11
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
.L141:
	MOV.W	@R7, R6
	MOV.W	2(R7), R8
	MOV.W	4(R7), R9
	MOV.W	6(R7), R10
	ADD.W	#8, R7
	AND.W	8(R1), R6
	AND.W	@R1, R8
	AND.W	2(R1), R9
	AND.W	4(R1), R10
	AND.W	10(R1), R11
	AND.W	R5, R15
	AND.W	R4, R14
	AND.W	6(R1), R13
	BIS.W	R11, R6
	MOV.W	R6, -8(R7)
	BIS.W	R15, R8
	MOV.W	R8, -6(R7)
	BIS.W	R14, R9
	MOV.W	R9, -4(R7)
	BIS.W	R13, R10
	MOV.W	R10, -2(R7)
	MOV.W	#p521_scalar_zero+72, R13
	CMP.W	R12, R13 { JNE	.L143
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
	MOV.W	R12, R6
	ADD.W	#72, R6
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L145:
	MOV.W	@R12, R7
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R7, R8
	BIS.W	R15, R9
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R12, R6 { JNE	.L145
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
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
	MOV.W	R14, 14(R1)
	MOV.W	14(R1), R10
	MOV.W	R10, R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	MOV.W	R10, R14
	ADD.W	#-1, R14
	MOV.W	R14, 10(R1)
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L148
	MOV.B	#0, R9
.L148:
	MOV.W	R15, R14
	ADD.W	#-1, R14
	MOV.B	#1, R8
	CMP.W	#0, R15 { JNE	.L149
	MOV.B	#0, R8
.L149:
	ADD.W	R14, R9
	MOV.W	R9, @R1
	MOV.B	#1, R9
	CMP.W	R14, @R1 { JLO	.L150
	MOV.B	#0, R9
.L150:
	BIS.W	R9, R8
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L151
	MOV.B	#0, R9
.L151:
	ADD.W	R14, R8
	MOV.W	R8, 2(R1)
	MOV.B	#1, R8
	CMP.W	R14, 2(R1) { JLO	.L152
	MOV.B	#0, R8
.L152:
	BIS.W	R8, R9
	ADD.W	R14, R9
	MOV.W	R9, 6(R1)
	MOV.B	#0, R14
	SUB.W	R10, R14
	MOV.W	R14, 12(R1)
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L153
	MOV.B	#0, R9
.L153:
	MOV.W	#0, R14 { SUB.W	R15, R14
	MOV.B	#1, R10
	CMP.W	#0, R15 { JNE	.L154
	MOV.B	#0, R10
.L154:
	MOV.W	R14, R5 { SUB.W	R9, R5
	MOV.B	#1, R15
	CMP.W	R5, R14 { JLO	.L155
	MOV.B	#0, R15
.L155:
	BIS.W	R15, R10
	MOV.B	#1, R15
	CMP.W	#0, R14 { JNE	.L156
	MOV.B	#0, R15
.L156:
	MOV.W	R14, R4 { SUB.W	R10, R4
	MOV.B	#1, R10
	CMP.W	R4, R14 { JLO	.L157
	MOV.B	#0, R10
.L157:
	BIS.W	R10, R15
	SUB.W	R15, R14
	MOV.W	R14, 8(R1)
	MOV.W	R12, R14
	ADD.W	#72, R14
	MOV.W	R14, 4(R1)
.L158:
	MOV.W	@R12, R11
	MOV.W	2(R12), R7
	MOV.W	4(R12), R9
	MOV.W	6(R12), R15
	ADD.W	#8, R12
	MOV.W	@R13, R6
	MOV.W	2(R13), R8
	MOV.W	4(R13), R10
	MOV.W	6(R13), R14
	ADD.W	#8, R13
	AND.W	10(R1), R11
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	6(R1), R15
	AND.W	12(R1), R6
	AND.W	R5, R8
	AND.W	R4, R10
	AND.W	8(R1), R14
	BIS.W	R6, R11
	MOV.W	R11, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R14, R15
	MOV.W	R15, -2(R12)
	CMP.W	4(R1), R12 { JNE	.L158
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
; framesize_locals:   102
; framesize_outgoing: 0
; framesize:          116
; elim ap -> fp       16
; elim fp -> sp       102
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#102, R1
	; end of prologue
	MOV.W	R12, 28(R1)
	MOV.W	R13, 8(R1)
	MOV.W	R14, 6(R1)
	MOV.W	R1, R7
	ADD.W	#30, R7
	MOV.W	R7, @R1
	MOV.W	R7, 2(R1)
	ADD.W	#72, R7
	MOV.W	R7, 26(R1)
	MOV.B	#0, R6
	MOV.B	#0, R5
	MOV.W	#0, 10(R1)
	MOV.W	#0, 12(R1)
	MOV.B	#1, R4
	MOV.W	R6, R12
.L182:
	MOV.W	8(R1), R7
	MOV.W	@R7, R8
	MOV.W	2(R7), R9
	MOV.W	4(R7), R10
	MOV.W	6(R7), R11
	ADD.W	#8, R7
	MOV.W	R7, 8(R1)
	MOV.W	6(R1), R7
	MOV.W	@R7, 4(R1)
	MOV.W	2(R7), 18(R1)
	MOV.W	4(R7), 20(R1)
	MOV.W	6(R7), 22(R1)
	ADD.W	#8, R7
	MOV.W	R7, 6(R1)
	MOV.W	4(R1), R13
	ADD.W	R8, R13
	MOV.W	R4, R14
	CMP.W	R8, R13 { JLO	.L162
	MOV.B	#0, R14
.L162:
	MOV.W	18(R1), R15
	ADD.W	R9, R15
	MOV.B	#1, R7
	CMP.W	R9, R15 { JLO	.L163
	MOV.B	#0, R7
.L163:
	ADD.W	R15, R14
	MOV.W	R4, R6
	CMP.W	R15, R14 { JLO	.L164
	MOV.B	#0, R6
.L164:
	BIS.W	R6, R7
	ADD.W	R13, R12
	MOV.W	R12, 16(R1)
	MOV.W	R4, R15
	CMP.W	R13, R12 { JLO	.L167
	MOV.B	#0, R15
.L167:
	MOV.W	R14, R13
	ADD.W	R5, R13
	MOV.B	#1, R12
	CMP.W	R14, R13 { JLO	.L168
	MOV.B	#0, R12
.L168:
	ADD.W	R13, R15
	MOV.W	R15, 14(R1)
	MOV.W	R4, R14
	CMP.W	R13, R15 { JLO	.L169
	MOV.B	#0, R14
.L169:
	BIS.W	R14, R12
	MOV.W	10(R1), R14
	ADD.W	R7, R14
	MOV.B	#1, R15
	CMP.W	R7, R14 { JLO	.L170
	MOV.B	#0, R15
.L170:
	ADD.W	R14, R12
	MOV.W	R12, 10(R1)
	MOV.W	R4, R12
	CMP.W	R14, 10(R1) { JLO	.L171
	MOV.B	#0, R12
.L171:
	BIS.W	R12, R15
	ADD.W	12(R1), R15
	MOV.W	R15, 12(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 24(R1)
	MOV.W	4(R1), R8
	MOV.W	18(R1), R9
	MOV.W	20(R1), R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R5, R12
	MOV.W	R12, 4(R1)
	MOV.W	R4, R12
	CMP.W	R5, 4(R1) { JLO	.L172
	MOV.B	#0, R12
.L172:
	ADD.W	R6, R13
	MOV.B	#1, R10
	CMP.W	R6, R13 { JLO	.L173
	MOV.B	#0, R10
.L173:
	MOV.W	R12, R6
	ADD.W	R13, R6
	MOV.W	R4, R12
	CMP.W	R13, R6 { JLO	.L174
	MOV.B	#0, R12
.L174:
	BIS.W	R12, R10
	ADD.W	R7, R14
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L175
	MOV.B	#0, R12
.L175:
	MOV.W	R10, R7
	ADD.W	R14, R7
	MOV.W	R4, R13
	CMP.W	R14, R7 { JLO	.L176
	MOV.B	#0, R13
.L176:
	BIS.W	R13, R12
	MOV.W	24(R1), R5
	ADD.W	R15, R5
	ADD.W	R12, R5
	MOV.W	16(R1), R8
	MOV.W	14(R1), R9
	MOV.W	10(R1), R10
	MOV.W	12(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	4(R1), R8
	ADD.W	R12, R8
	MOV.W	R4, R9
	CMP.W	4(R1), R8 { JLO	.L177
	MOV.B	#0, R9
.L177:
	ADD.W	R6, R13
	MOV.B	#1, R10
	CMP.W	R6, R13 { JLO	.L178
	MOV.B	#0, R10
.L178:
	ADD.W	R13, R9
	MOV.W	R4, R12
	CMP.W	R13, R9 { JLO	.L179
	MOV.B	#0, R12
.L179:
	BIS.W	R12, R10
	ADD.W	R7, R14
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L180
	MOV.B	#0, R12
.L180:
	ADD.W	R14, R10
	MOV.W	R4, R13
	CMP.W	R14, R10 { JLO	.L181
	MOV.B	#0, R13
.L181:
	BIS.W	R13, R12
	ADD.W	R15, R5
	ADD.W	R12, R5
	MOV.W	R5, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	16(R1), R12
	MOV.W	2(R1), R7
	MOV.W	R12, @R7
	BIS.W	14(R1), R13
	MOV.W	R13, 2(R7)
	MOV.W	R14, 4(R7)
	MOV.W	R15, 6(R7)
	ADD.W	#8, R7
	MOV.W	R7, 2(R1)
	MOV.W	R5, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R13, R5
	MOV.W	R14, 10(R1)
	MOV.W	R15, 12(R1)
	CMP.W	R7, 26(R1) { JNE	.L182
	MOV.W	R1, R12
	ADD.W	#30, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R10
	MOV.W	R12, R14
	MOV.W	R1, R13
	ADD.W	#30, R13
	MOV.W	28(R1), R12
	CALL	#p521_sc_csub_n
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#30, R12
	CALL	#memset
	MOV.W	@R1, R7
	MOV.W	R10, R12
	; start of epilogue
	ADD.W	#102, R1
	BR	#__mspabi_func_epilog_7
	.size	w1425_probe_add, .-w1425_probe_add
	.balign 2
	.global	w1425_probe_equal
	.type	w1425_probe_equal, @function
w1425_probe_equal:
; start of function
; framesize_regs:     14
; framesize_locals:   172
; framesize_outgoing: 0
; framesize:          186
; elim ap -> fp       16
; elim fp -> sp       172
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#172, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R1, R15
	ADD.W	#4, R15
	MOV.W	R1, R9
	ADD.W	#84, R9
	MOV.W	R15, R14
.L185:
	MOV.W	#-4, R7
	MOV.W	#2047, R8
	SUB	@R10+, R7 { SUBC	@R10+, R8
	MOV.W	R7, @R14
	MOV.W	R8, 2(R14)
	ADD.W	#4, R14
	CMP.W	R9, R14 { JNE	.L185
	MOV.W	#-4, R8
	MOV.B	#127, R9
	SUB	80(R12), R8 { SUBC	82(R12), R9
	MOV.W	R8, 84(R1)
	MOV.W	R9, 86(R1)
	MOV.W	R15, R14
	ADD.W	#84, R14
	MOV.W	R15, R12
.L186:
	MOV.W	@R12+, R10
	MOV.W	@R12+, R11
	MOV.W	R10, R7
	MOV.W	R11, R8
	ADD	@R13+, R7 ; cy
	ADDC	@R13+, R8
	MOV.W	R7, -4(R12)
	MOV.W	R8, -2(R12)
	CMP.W	R14, R12 { JNE	.L186
	MOV.W	R1, R8
	ADD.W	#88, R8
	MOV.W	R8, @R1
	MOV.W	R8, R4
	MOV.W	R8, R12
.L187:
	MOV.W	@R15+, @R12
	MOV.W	@R15+, 2(R12)
	ADD.W	#4, R12
	CMP.W	R14, R15 { JNE	.L187
	MOV.W	170(R1), R13
	MOV.W	R13, R9
	AND.B	#31, R9
	MOV.W	R9, 170(R1)
	MOV.W	168(R1), R12
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	ADD	88(R1), R12 ; cy
	ADDC	90(R1), R13
	MOV.W	R12, 88(R1)
	MOV.W	R13, 90(R1)
	MOV.B	#168, R10
	ADD.W	R1, R10
	MOV.W	R10, 2(R1)
	MOV.W	#-1, R9
	MOV.W	#511, R5
	MOV.B	#0, R10
	MOV.B	#0, R8
	MOV.B	#25, R6
	BR	#.L189
.L193:
	MOV.W	@R4, R12
	MOV.W	2(R4), R13
.L189:
	MOV.W	R6, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	4(R4), R14 ; cy
	ADDC	6(R4), R15
	MOV.W	R14, 4(R4)
	MOV.W	R15, 6(R4)
	MOV.W	@R4, R13
	MOV.W	2(R4), R12
	AND.W	#511, R12
	MOV.W	R12, 2(R4)
	ADD.W	#4, R4
	BIS.W	R13, R10
	BIS.W	R12, R8
	AND.W	R13, R9
	AND.W	R12, R5
	CMP.W	2(R1), R4 { JNE	.L193
	MOV.W	168(R1), R6
	MOV.W	170(R1), R7
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#88, R12
	CALL	#memset
	MOV.W	@R1, R11
	INV.W	R9
	XOR.W	#511, R5
	BIS.W	R5, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	MOV.W	R12, R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	MOV.W	R6, R14
	INV.W	R14
	MOV.W	R7, R12
	XOR.W	#31, R12
	BIS.W	R12, R14
	MOV.W	R14, R12
	ADD.W	#-1, R12
	BIC.W	R14, R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	AND.B	R13, R12
	BIS.W	R6, R10
	BIS.W	R7, R8
	BIS.W	R8, R10
	MOV.W	R10, R13
	ADD.W	#-1, R13
	BIC.W	R10, R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	BIS.B	R13, R12
	AND.B	#1, R12
	; start of epilogue
	ADD.W	#172, R1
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
