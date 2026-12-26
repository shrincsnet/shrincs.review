// msp430_elf_gcc_9.3.1_msp430g2553_O2_verbose
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -I... -O2 -g -fverbose-asm -S probe2.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
p521_scalar_set_b66:
.LFB80:
	.loc 1 209 90 is_stmt 1
; start of function
; framesize_regs:     14
; framesize_locals:   200
; framesize_outgoing: 0
; framesize:          214
; elim ap -> fp       16
; elim fp -> sp       200
; saved regs: R4 R5 R6 R7 R8 R9 R10
.LVL33:
	; start of prologue
	PUSH	R10		 ;
.LCFI20:
	PUSH	R9		 ;
.LCFI21:
	PUSH	R8		 ;
.LCFI22:
	PUSH	R7		 ;
.LCFI23:
	PUSH	R6		 ;
.LCFI24:
	PUSH	R5		 ;
.LCFI25:
	PUSH	R4		 ;
.LCFI26:
	SUB.W	#200, R1	 ;,
.LCFI27:
	; end of prologue
	MOV.W	R12, 54(R1)	 ; tmp835, %sfp
	MOV.W	R13, 16(R1)	 ; tmp836, %sfp
	MOV.W	R14, 12(R1)	 ; tmp837, %sfp
	.loc 1 210 5
	.loc 1 211 5
	.loc 1 212 5
	.loc 1 213 5
.LVL34:
	.loc 1 213 17
	ADD.W	#58, R13	 ;, tmp836
.LVL35:
	MOV.W	R13, 6(R1)	 ; tmp836, %sfp
	MOV.W	R1, R8	 ;,
	ADD.W	#56, R8	 ;,
	MOV.W	R8, 2(R1)	 ;, %sfp
	MOV.W	R8, 8(R1)	 ; tmp10, %sfp
	MOV.W	R1, R12	 ;,
.LVL36:
	ADD.W	#120, R12	 ;,
	MOV.W	R12, 10(R1)	 ;, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:209: static void p521_scalar_set_b66(p521_scalar *r, const unsigned char *bin, int *overflow) {
	.loc 1 209 90 is_stmt 0
	MOV.W	R13, 4(R1)	 ; tmp836, %sfp
.LVL37:
.L61:
	.loc 1 214 9 is_stmt 1 discriminator 3
.LBB87:
.LBB88:
	.file 2 "/home/marian/.hermes/cache/scratch/w1373/repo/src/util.h"
	.loc 2 429 5 discriminator 3
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:429:     return (uint64_t)p[0] << 56 |
	.loc 2 429 27 is_stmt 0 discriminator 3
	MOV.W	4(R1), R13	 ; %sfp,
	MOV.B	@R13, R8	 ; MEM[base: _398, offset: 0B],
	MOV.B	#0, R9	 ;,
	MOV.B	#0, R10	 ;,
	MOV.B	#0, R11	 ;,
	MOV.B	#56, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL38:
	MOV.W	R12, R7	 ; tmp838, tmp471
	MOV.W	R13, R4	 ; tmp839, tmp472
	MOV.W	R14, R5	 ; tmp840, tmp473
	MOV.W	R15, R6	 ; tmp841, tmp474
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:430:            (uint64_t)p[1] << 48 |
	.loc 2 430 27 discriminator 3
	MOV.W	4(R1), R14	 ; %sfp,
	MOV.B	1(R14), R8	 ; MEM[base: _398, offset: 1B],
	MOV.B	#0, R11	 ;,
	MOV.B	#48, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL39:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:429:     return (uint64_t)p[0] << 56 |
	.loc 2 429 33 discriminator 3
	BIS.W	R12, R7	 ; tmp483, tmp842
	BIS.W	R13, R4	 ; tmp484, tmp843
	BIS.W	R14, R5	 ; tmp485, tmp844
	BIS.W	R15, R6	 ; tmp486, tmp845
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33 discriminator 3
	MOV.W	4(R1), R15	 ; %sfp,
	MOV.B	7(R15), R15	 ; MEM[base: _398, offset: 7B],
	BIS.W	R15, R7	 ; tmp491,
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:431:            (uint64_t)p[2] << 40 |
	.loc 2 431 27 discriminator 3
	MOV.W	4(R1), R12	 ; %sfp,
	MOV.B	2(R12), R8	 ; MEM[base: _398, offset: 2B],
	MOV.B	#0, R11	 ;,
	MOV.B	#40, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL40:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33 discriminator 3
	BIS.W	R12, R7	 ; tmp503, tmp846
	BIS.W	R13, R4	 ; tmp504, tmp847
	BIS.W	R14, R5	 ; tmp505, tmp848
	BIS.W	R15, R6	 ; tmp506, tmp849
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:432:            (uint64_t)p[3] << 32 |
	.loc 2 432 27 discriminator 3
	MOV.W	4(R1), R13	 ; %sfp,
	MOV.B	3(R13), R8	 ; MEM[base: _398, offset: 3B],
	MOV.B	#0, R11	 ;,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL41:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33 discriminator 3
	BIS.W	R12, R7	 ; tmp515, tmp850
	BIS.W	R13, R4	 ; tmp516, tmp851
	BIS.W	R14, R5	 ; tmp517, tmp852
	BIS.W	R15, R6	 ; tmp518, tmp853
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:433:            (uint64_t)p[4] << 24 |
	.loc 2 433 27 discriminator 3
	MOV.W	4(R1), R14	 ; %sfp,
	MOV.B	4(R14), R8	 ; MEM[base: _398, offset: 4B],
	MOV.B	#0, R11	 ;,
	MOV.B	#24, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL42:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33 discriminator 3
	BIS.W	R12, R7	 ; tmp527, tmp854
	BIS.W	R13, R4	 ; tmp528, tmp855
	BIS.W	R14, R5	 ; tmp529, tmp856
	BIS.W	R15, R6	 ; tmp530, tmp857
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:434:            (uint64_t)p[5] << 16 |
	.loc 2 434 27 discriminator 3
	MOV.W	4(R1), R15	 ; %sfp,
	MOV.B	5(R15), R8	 ; MEM[base: _398, offset: 5B],
	MOV.B	#0, R11	 ;,
	MOV.B	#16, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL43:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33 discriminator 3
	BIS.W	R12, R7	 ; tmp539, tmp858
	BIS.W	R13, R4	 ; tmp540, tmp859
	BIS.W	R14, R5	 ; tmp541, tmp860
	BIS.W	R15, R6	 ; tmp542, tmp861
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 27 discriminator 3
	MOV.W	4(R1), R12	 ; %sfp,
	MOV.B	6(R12), R8	 ; MEM[base: _398, offset: 6B],
	MOV.B	#0, R11	 ;,
	MOV.B	#8, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL44:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33 discriminator 3
	BIS.W	R12, R7	 ; tmp539, tmp862
	MOV.W	8(R1), R8	 ; %sfp,
	MOV.W	R7, @R8	 ; tmp539, MEM[base: _390, offset: 0B]
	BIS.W	R4, R13	 ; tmp863, tmp540
	MOV.W	R13, 2(R8)	 ; tmp863, MEM[base: _390, offset: 0B]
	BIS.W	R14, R5	 ; tmp541, tmp864
	MOV.W	R5, 4(R8)	 ; tmp541, MEM[base: _390, offset: 0B]
	BIS.W	R15, R6	 ; tmp542, tmp865
	MOV.W	R6, 6(R8)	 ; tmp542, MEM[base: _390, offset: 0B]
	ADD.W	#8, R8	 ;,
	MOV.W	R8, 8(R1)	 ;, %sfp
.LBE88:
.LBE87:
	.loc 1 213 24 is_stmt 1 discriminator 3
	.loc 1 213 17 discriminator 3
	ADD.W	#-8, 4(R1)	 ;, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:213:     for (i = 0; i < 8; i++) {
	.loc 1 213 5 is_stmt 0 discriminator 3
	CMP.W	R8, 10(R1) { JNE	.L61	 ;, %sfp,,
	.loc 1 216 5 is_stmt 1
	MOV.W	16(R1), R13	 ; %sfp,
	MOV.B	@R13, R12	 ; MEM[(const unsigned char *)bin_20(D)],
	RLA.W	R12		 ; tmp200
	RLA.W	R12		 ; tmp200
	RLA.W	R12		 ; tmp200
	RLA.W	R12		 ; tmp200
	RLA.W	R12		 ; tmp200
	RLA.W	R12		 ; tmp200
	RLA.W	R12		 ; tmp200
	RLA.W	R12		 ; tmp200
	MOV.B	1(R13), R14	 ; MEM[(const unsigned char *)bin_20(D)],
	BIS.W	R12, R14	 ;, tmp200
	MOV.W	R14, 8(R1)	 ;, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:216:     w[8] = ((uint64_t)bin[0] << 8) | (uint64_t)bin[1];
	.loc 1 216 10 is_stmt 0
	MOV.W	R14, 120(R1)	 ;, w
	MOV.W	#0, 122(R1)	 ;, w
	MOV.W	#0, 124(R1)	 ;, w
	MOV.W	#0, 126(R1)	 ;, w
	.loc 1 217 5 is_stmt 1
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:217:     hi = w[8] >> 9;
	.loc 1 217 8 is_stmt 0
	MOV.W	R14, R8	 ;,
	MOV.B	#0, R11	 ;,
	MOV.B	#9, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL45:
	MOV.W	R12, 34(R1)	 ; tmp866, %sfp
	MOV.W	R13, 36(R1)	 ; tmp867, %sfp
	MOV.W	R14, 38(R1)	 ; tmp868, %sfp
	MOV.W	R15, 40(R1)	 ; tmp869, %sfp
.LVL46:
	.loc 1 218 5 is_stmt 1
	.loc 1 219 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:219:     if (overflow != NULL) {
	.loc 1 219 8 is_stmt 0
	CMP.W	#0, 12(R1) { JEQ	.L62	 ;, %sfp,,
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:218:     ov = (int)(hi != 0) | p521_sc_gte_n(w);
	.loc 1 218 27
	MOV.W	R1, R12	 ;,
.LVL47:
	ADD.W	#56, R12	 ;,
	CALL	#p521_sc_gte_n	 ;,
.LVL48:
	MOV.W	R12, R7	 ; tmp870, _15
	.loc 1 220 9 is_stmt 1
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:218:     ov = (int)(hi != 0) | p521_sc_gte_n(w);
	.loc 1 218 10 is_stmt 0
	MOV.B	#0, R8	 ;, tmp555
	SUB.W	34(R1), R8	 ; %sfp, tmp555
	MOV.B	#1, R14	 ;, tmp207
	CMP.W	#0, 34(R1) { JEQ	.L123	 ;, %sfp,,
	MOV.B	#0, R12	 ;, tmp556
	SUB.W	36(R1), R12	 ; %sfp, tmp556
	MOV.B	#1, R13	 ;, tmp209
	CMP.W	#0, 36(R1) { JEQ	.L124	 ;, %sfp,,
.L64:
	MOV.W	R12, R9 { SUB.W	R14, R9	 ; tmp207, tmp556, tmp211
	MOV.B	#1, R14	 ;, tmp212
	CMP.W	R9, R12 { JHS	.L125	 ; tmp211, tmp556,,
.L65:
	BIS.W	R14, R13	 ; tmp209, tmp212
	MOV.B	#0, R14	 ;, tmp557
	SUB.W	38(R1), R14	 ; %sfp, tmp557
	MOV.B	#1, R12	 ;, tmp214
	CMP.W	#0, 38(R1) { JEQ	.L126	 ;, %sfp,,
.L66:
	MOV.W	R14, R10 { SUB.W	R13, R10	 ; tmp209, tmp557, tmp216
	MOV.B	#1, R13	 ;, tmp217
	CMP.W	R10, R14 { JHS	.L127	 ; tmp216, tmp557,,
.L67:
	BIS.W	R13, R12	 ; tmp214, tmp217
	MOV.B	#0, R11	 ;, tmp558
	SUB.W	40(R1), R11	 ; %sfp, tmp558
	SUB.W	R12, R11	 ; tmp214, tmp219
	BIS.W	34(R1), R8	 ;, %sfp
	BIS.W	36(R1), R9	 ;, %sfp
	BIS.W	38(R1), R10	 ;, %sfp
	BIS.W	40(R1), R11	 ;, %sfp
	MOV.B	#63, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL49:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:218:     ov = (int)(hi != 0) | p521_sc_gte_n(w);
	.loc 1 218 8
	BIS.W	R7, R12	 ; tmp871, _15
	MOV.W	12(R1), R15	 ; %sfp,
	MOV.W	R12, @R15	 ; tmp871, *overflow_25(D)
	MOV.W	16(R1), R8	 ; %sfp,
	MOV.B	@R8, R12	 ; MEM[(const unsigned char *)bin_20(D)],
	RLA.W	R12		 ; tmp226
	RLA.W	R12		 ; tmp226
	RLA.W	R12		 ; tmp226
	RLA.W	R12		 ; tmp226
	RLA.W	R12		 ; tmp226
	RLA.W	R12		 ; tmp226
	RLA.W	R12		 ; tmp226
	RLA.W	R12		 ; tmp226
	MOV.B	1(R8), R10	 ; MEM[(const unsigned char *)bin_20(D)],
	BIS.W	R12, R10	 ;, tmp226
	MOV.W	R10, 8(R1)	 ;, %sfp
	MOV.W	R10, R8	 ;,
	MOV.B	#0, R9	 ;,
	MOV.B	#0, R10	 ;,
	MOV.B	#0, R11	 ;,
	MOV.B	#9, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL50:
	MOV.W	R12, 34(R1)	 ; tmp872, %sfp
.LVL51:
	MOV.W	R13, 36(R1)	 ; tmp873, %sfp
	MOV.W	R14, 38(R1)	 ; tmp874, %sfp
	MOV.W	R15, 40(R1)	 ; tmp875, %sfp
.L62:
	MOV.W	R1, R12	 ;,
	ADD.W	#128, R12	 ;,
	MOV.W	R12, @R1	 ;, %sfp
	MOV.W	R1, R13	 ;,
	ADD.W	#192, R13	 ;,
	MOV.W	R13, 10(R1)	 ;, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:209: static void p521_scalar_set_b66(p521_scalar *r, const unsigned char *bin, int *overflow) {
	.loc 1 209 90
	MOV.W	R12, 4(R1)	 ; tmp14, %sfp
.L68:
.LBB89:
.LBB90:
	.loc 1 181 9 is_stmt 1
.LVL52:
.LBB91:
.LBB92:
	.loc 2 429 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:429:     return (uint64_t)p[0] << 56 |
	.loc 2 429 27 is_stmt 0
	MOV.W	6(R1), R15	 ; %sfp,
	MOV.B	@R15, R8	 ; MEM[base: _416, offset: 0B],
	MOV.B	#0, R9	 ;,
	MOV.B	#0, R10	 ;,
	MOV.B	#0, R11	 ;,
	MOV.B	#56, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL53:
	MOV.W	R12, R7	 ; tmp876, tmp571
	MOV.W	R13, R4	 ; tmp877, tmp572
	MOV.W	R14, R5	 ; tmp878, tmp573
	MOV.W	R15, R6	 ; tmp879, tmp574
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:430:            (uint64_t)p[1] << 48 |
	.loc 2 430 27
	MOV.W	6(R1), R12	 ; %sfp,
	MOV.B	1(R12), R8	 ; MEM[base: _416, offset: 1B],
	MOV.B	#0, R11	 ;,
	MOV.B	#48, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL54:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:429:     return (uint64_t)p[0] << 56 |
	.loc 2 429 33
	BIS.W	R12, R7	 ; tmp583, tmp880
	BIS.W	R13, R4	 ; tmp584, tmp881
	BIS.W	R14, R5	 ; tmp585, tmp882
	BIS.W	R15, R6	 ; tmp586, tmp883
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33
	MOV.W	6(R1), R13	 ; %sfp,
	MOV.B	7(R13), R13	 ; MEM[base: _416, offset: 7B],
	BIS.W	R13, R7	 ; tmp591,
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:431:            (uint64_t)p[2] << 40 |
	.loc 2 431 27
	MOV.W	6(R1), R14	 ; %sfp,
	MOV.B	2(R14), R8	 ; MEM[base: _416, offset: 2B],
	MOV.B	#0, R11	 ;,
	MOV.B	#40, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL55:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33
	BIS.W	R12, R7	 ; tmp603, tmp884
	BIS.W	R13, R4	 ; tmp604, tmp885
	BIS.W	R14, R5	 ; tmp605, tmp886
	BIS.W	R15, R6	 ; tmp606, tmp887
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:432:            (uint64_t)p[3] << 32 |
	.loc 2 432 27
	MOV.W	6(R1), R15	 ; %sfp,
	MOV.B	3(R15), R8	 ; MEM[base: _416, offset: 3B],
	MOV.B	#0, R11	 ;,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL56:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33
	BIS.W	R12, R7	 ; tmp615, tmp888
	BIS.W	R13, R4	 ; tmp616, tmp889
	BIS.W	R14, R5	 ; tmp617, tmp890
	BIS.W	R15, R6	 ; tmp618, tmp891
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:433:            (uint64_t)p[4] << 24 |
	.loc 2 433 27
	MOV.W	6(R1), R12	 ; %sfp,
	MOV.B	4(R12), R8	 ; MEM[base: _416, offset: 4B],
	MOV.B	#0, R11	 ;,
	MOV.B	#24, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL57:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33
	BIS.W	R12, R7	 ; tmp627, tmp892
	BIS.W	R13, R4	 ; tmp628, tmp893
	BIS.W	R14, R5	 ; tmp629, tmp894
	BIS.W	R15, R6	 ; tmp630, tmp895
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:434:            (uint64_t)p[5] << 16 |
	.loc 2 434 27
	MOV.W	6(R1), R13	 ; %sfp,
	MOV.B	5(R13), R8	 ; MEM[base: _416, offset: 5B],
	MOV.B	#0, R11	 ;,
	MOV.B	#16, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL58:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33
	BIS.W	R12, R7	 ; tmp639, tmp896
	BIS.W	R13, R4	 ; tmp640, tmp897
	BIS.W	R14, R5	 ; tmp641, tmp898
	BIS.W	R15, R6	 ; tmp642, tmp899
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 27
	MOV.W	6(R1), R14	 ; %sfp,
	MOV.B	6(R14), R8	 ; MEM[base: _416, offset: 6B],
	MOV.B	#0, R11	 ;,
	MOV.B	#8, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL59:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/src/util.h:435:            (uint64_t)p[6] << 8  |
	.loc 2 435 33
	BIS.W	R12, R7	 ; tmp639, tmp900
	MOV.W	4(R1), R8	 ; %sfp,
	MOV.W	R7, @R8	 ; tmp639, MEM[base: _408, offset: 0B]
	BIS.W	R4, R13	 ; tmp901, tmp640
	MOV.W	R13, 2(R8)	 ; tmp901, MEM[base: _408, offset: 0B]
	BIS.W	R14, R5	 ; tmp641, tmp902
	MOV.W	R5, 4(R8)	 ; tmp641, MEM[base: _408, offset: 0B]
	BIS.W	R15, R6	 ; tmp642, tmp903
	MOV.W	R6, 6(R8)	 ; tmp642, MEM[base: _408, offset: 0B]
	ADD.W	#8, R8	 ;,
	MOV.W	R8, 4(R1)	 ;, %sfp
.LBE92:
.LBE91:
	.loc 1 180 24 is_stmt 1
	.loc 1 180 17
	ADD.W	#-8, 6(R1)	 ;, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:180:     for (i = 0; i < 8; i++) {
	.loc 1 180 5 is_stmt 0
	CMP.W	R8, 10(R1) { JNE	.L68	 ;, %sfp,,
	.loc 1 183 5 is_stmt 1
	.loc 1 184 5
.LVL60:
	.loc 1 185 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:185:     w[8] &= 0x1ffULL;
	.loc 1 185 10 is_stmt 0
	MOV.W	8(R1), R10	 ; %sfp,
	AND.W	#511, R10	 ;,
	MOV.W	R10, 192(R1)	 ;, w
	MOV.W	#0, 194(R1)	 ;, w
	MOV.W	#0, 196(R1)	 ;, w
	MOV.W	#0, 198(R1)	 ;, w
	.loc 1 189 5 is_stmt 1
.LVL61:
	.loc 1 189 17
	MOV.W	#p521_sc_nc+8, 16(R1)	 ;, %sfp
.LVL62:
	MOV.B	#168, R12	 ;,
	ADD.W	R1, R12	 ;,
	MOV.W	R12, 52(R1)	 ;, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:185:     w[8] &= 0x1ffULL;
	.loc 1 185 10 is_stmt 0
	MOV.W	R1, R13	 ;,
	ADD.W	#128, R13	 ;,
	MOV.W	R13, 6(R1)	 ;, %sfp
	MOV.W	#-25609, R8	 ;, pretmp_481
	MOV.W	#28359, R9	 ;, pretmp_481
	MOV.W	#18657, R4	 ;, pretmp_481
	MOV.W	#17552, 12(R1)	 ;, %sfp
.LVL63:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:178:     uint64_t hi, carry = 0;
	.loc 1 178 18
	MOV.W	#0, 4(R1)	 ;, %sfp
	MOV.W	#0, 14(R1)	 ;, %sfp
	MOV.W	#0, 10(R1)	 ;, %sfp
	MOV.W	#0, 8(R1)	 ;, %sfp
.LBB93:
.LBB94:
.LBB95:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:122:     uint64_t mid = (p00 >> 32) + (p01 & 0xffffffffULL) + (p10 & 0xffffffffULL);
	.loc 1 122 32
	MOV.B	#1, R5	 ;, tmp833
	MOV.W	R4, 22(R1)	 ; pretmp_481, %sfp
.LVL64:
.L105:
.LBE95:
.LBE94:
	.loc 1 190 9 is_stmt 1
	.loc 1 191 9
.LBB98:
.LBB96:
	.loc 1 116 5
	.loc 1 117 5
	.loc 1 118 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:118:     uint64_t p00 = (uint64_t)a0 * b0;
	.loc 1 118 14 is_stmt 0
	MOV.W	34(R1), R12	 ; %sfp,
	MOV.W	36(R1), R13	 ; %sfp,
	MOV.W	38(R1), R14	 ; %sfp,
	MOV.W	40(R1), R15	 ; %sfp,
	MOV.B	#0, R10	 ;,
	MOV.B	#0, R11	 ;,
	CALL	#__mspabi_mpyll	 ;,
.LVL65:
	MOV.W	R12, R4	 ; tmp904, tmp659
	MOV.W	R13, R6	 ; tmp905, tmp660
	MOV.W	R14, 18(R1)	 ; tmp906, %sfp
	MOV.W	R15, R7	 ; tmp907, tmp662
.LVL66:
	.loc 1 119 5 is_stmt 1
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:117:     uint32_t b0 = (uint32_t)b, b1 = (uint32_t)(b >> 32);
	.loc 1 117 50 is_stmt 0
	MOV.W	22(R1), R10	 ; %sfp,
	MOV.W	12(R1), R11	 ; %sfp,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL67:
	MOV.W	R12, R8	 ;, tmp908
.LVL68:
	MOV.W	R13, R9	 ;, tmp909
	MOV.W	R14, R10	 ;, tmp910
	MOV.W	R15, R11	 ;, tmp911
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:119:     uint64_t p01 = (uint64_t)a0 * b1;
	.loc 1 119 14
	MOV.W	34(R1), R12	 ; %sfp,
	MOV.W	36(R1), R13	 ; %sfp,
	MOV.W	38(R1), R14	 ; %sfp,
	MOV.W	40(R1), R15	 ; %sfp,
	CALL	#__mspabi_mpyll	 ;,
.LVL69:
	MOV.W	R12, 24(R1)	 ; tmp912, %sfp
	MOV.W	R13, 28(R1)	 ; tmp913, %sfp
	MOV.W	R14, 42(R1)	 ; tmp914, %sfp
	MOV.W	R15, 44(R1)	 ; tmp915, %sfp
.LVL70:
	.loc 1 120 5 is_stmt 1
	.loc 1 121 5
	.loc 1 122 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:122:     uint64_t mid = (p00 >> 32) + (p01 & 0xffffffffULL) + (p10 & 0xffffffffULL);
	.loc 1 122 25 is_stmt 0
	MOV.W	R4, R8	 ; tmp659,
	MOV.W	R6, R9	 ; tmp660,
	MOV.W	18(R1), R10	 ; %sfp,
	MOV.W	R7, R11	 ; tmp662,
	MOV.B	#32, R12	 ;,
.LVL71:
	CALL	#__mspabi_srlll	 ;,
.LVL72:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:122:     uint64_t mid = (p00 >> 32) + (p01 & 0xffffffffULL) + (p10 & 0xffffffffULL);
	.loc 1 122 32
	MOV.W	24(R1), R8	 ; %sfp,
	ADD.W	R12, R8	 ; tmp671,
	MOV.W	R8, 22(R1)	 ;, %sfp
	MOV.W	R5, R9	 ; tmp833, tmp274
	CMP.W	R12, R8 { JLO	.L69	 ; tmp671,,,
	MOV.B	#0, R9	 ;, tmp274
.L69:
	MOV.W	28(R1), R10	 ; %sfp, tmp680
	ADD.W	R13, R10	 ; tmp672, tmp680
	MOV.B	#1, R12	 ;, tmp276
	CMP.W	R13, R10 { JLO	.L70	 ; tmp672, tmp680,,
	MOV.B	#0, R12	 ;, tmp276
.L70:
	ADD.W	R10, R9	 ; tmp680, tmp274
	MOV.W	R9, 12(R1)	 ; tmp274, %sfp
	MOV.W	R5, R13	 ; tmp833, tmp279
	CMP.W	R10, R9 { JLO	.L71	 ; tmp680,,,
	MOV.B	#0, R13	 ;, tmp279
.L71:
	BIS.W	R13, R12	 ; tmp276, tmp279
	MOV.B	#0, R13	 ;, tmp280
	ADD.W	R14, R12	 ; tmp673, tmp276
	MOV.W	R12, 18(R1)	 ; tmp276, %sfp
.LVL73:
	MOV.W	R5, R12	 ; tmp833, tmp283
	CMP.W	R14, 18(R1) { JLO	.L73	 ; tmp673, %sfp,,
	MOV.B	#0, R12	 ;, tmp283
.L73:
	BIS.W	R12, R13	 ; tmp280, tmp283
	ADD.W	R15, R13	 ; tmp674, tmp280
	MOV.W	R13, 26(R1)	 ; tmp280, %sfp
.LVL74:
	.loc 1 123 5 is_stmt 1
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:123:     *lo = (p00 & 0xffffffffULL) | (mid << 32);
	.loc 1 123 40 is_stmt 0
	MOV.W	22(R1), R8	 ; %sfp,
	MOV.W	12(R1), R9	 ; %sfp,
.LVL75:
	MOV.W	18(R1), R10	 ; %sfp,
	MOV.W	R13, R11	 ; tmp280,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_sllll	 ;,
.LVL76:
	MOV.W	R14, 46(R1)	 ; tmp922, %sfp
	MOV.W	R15, 48(R1)	 ; tmp923, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:123:     *lo = (p00 & 0xffffffffULL) | (mid << 32);
	.loc 1 123 33
	BIS.W	R12, R4	 ; _166, tmp920
	BIS.W	R13, R6	 ; _166, tmp921
.LVL77:
	.loc 1 124 5 is_stmt 1
.LBE96:
.LBE98:
	.loc 1 192 9
	MOV.W	6(R1), R10	 ; %sfp,
	MOV.W	@R10, R8	 ; MEM[base: _428, offset: 0B], _81
	MOV.W	2(R10), R9	 ; MEM[base: _428, offset: 0B], _81
	MOV.W	R10, R12	 ;,
	MOV.W	4(R10), R10	 ; MEM[base: _428, offset: 0B], _81
	MOV.W	6(R12), R11	 ; MEM[base: _428, offset: 0B], _81
	ADD.W	#8, R12	 ;,
	MOV.W	R12, 6(R1)	 ;, %sfp
.LVL78:
.LBB99:
.LBB100:
	.loc 1 51 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:51:     uint64_t lo = (a & 0xffffffffULL) + (b & 0xffffffffULL) + (c & 0xffffffffULL);
	.loc 1 51 14 is_stmt 0
	MOV.W	R8, R14	 ; _81, tmp699
.LVL79:
	ADD.W	R4, R14	 ; _166, tmp699
	MOV.W	R5, R12	 ; tmp833, tmp290
	CMP.W	R8, R14 { JLO	.L74	 ; _81, tmp699,,
	MOV.B	#0, R12	 ;, tmp290
.L74:
	MOV.W	R9, R15	 ; _81, tmp700
.LVL80:
	ADD.W	R6, R15	 ; _166, tmp700
	MOV.B	#1, R13	 ;, tmp292
	CMP.W	R9, R15 { JLO	.L75	 ; _81, tmp700,,
	MOV.B	#0, R13	 ;, tmp292
.L75:
	ADD.W	R15, R12	 ; tmp700, tmp294
	MOV.W	R5, R7	 ; tmp833, tmp295
	CMP.W	R15, R12 { JLO	.L76	 ; tmp700, tmp294,,
	MOV.B	#0, R7	 ;, tmp295
.L76:
	BIS.W	R7, R13	 ; tmp292, tmp295
	MOV.W	4(R1), R15	 ; %sfp,
	ADD.W	R14, R15	 ; tmp699,
	MOV.W	R15, 4(R1)	 ;, %sfp
.LVL81:
	MOV.W	R5, R7	 ; tmp833, tmp302
	CMP.W	R14, R15 { JLO	.L79	 ; tmp699,,,
	MOV.B	#0, R7	 ;, tmp302
.L79:
	MOV.W	14(R1), R15	 ; %sfp, tmp704
	ADD.W	R12, R15	 ; tmp294, tmp704
	MOV.B	#1, R14	 ;, tmp304
	CMP.W	R12, R15 { JLO	.L80	 ; tmp294, tmp704,,
	MOV.B	#0, R14	 ;, tmp304
.L80:
	ADD.W	R15, R7	 ; tmp704, tmp302
	MOV.W	R7, 14(R1)	 ; tmp302, %sfp
	MOV.W	R5, R12	 ; tmp833, tmp307
	CMP.W	R15, R7 { JLO	.L81	 ; tmp704,,,
	MOV.B	#0, R12	 ;, tmp307
.L81:
	BIS.W	R12, R14	 ; tmp304, tmp307
	MOV.W	10(R1), R12	 ; %sfp, tmp705
	ADD.W	R13, R12	 ; tmp292, tmp705
	MOV.B	#1, R15	 ;, tmp308
	CMP.W	R13, R12 { JLO	.L82	 ; tmp292, tmp705,,
	MOV.B	#0, R15	 ;, tmp308
.L82:
	ADD.W	R12, R14	 ; tmp705, tmp304
	MOV.W	R14, 20(R1)	 ; tmp304, %sfp
	MOV.W	R5, R13	 ; tmp833, tmp311
	CMP.W	R12, R14 { JLO	.L83	 ; tmp705, tmp304,,
	MOV.B	#0, R13	 ;, tmp311
.L83:
	BIS.W	R13, R15	 ; tmp308, tmp311
	ADD.W	8(R1), R15	 ; %sfp, tmp308
	MOV.W	R15, 8(R1)	 ; tmp308, %sfp
.LVL82:
	.loc 1 52 5 is_stmt 1
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:52:     uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
	.loc 1 52 22 is_stmt 0
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL83:
	MOV.W	R12, 10(R1)	 ; tmp924, %sfp
	MOV.W	R13, 30(R1)	 ; tmp925, %sfp
	MOV.W	R14, 32(R1)	 ; tmp926, %sfp
	MOV.W	R15, 50(R1)	 ; tmp927, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:52:     uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
	.loc 1 52 34
	MOV.W	R4, R8	 ; _166,
	MOV.W	R6, R9	 ; _166,
	MOV.W	46(R1), R10	 ; %sfp,
	MOV.W	48(R1), R11	 ; %sfp,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL84:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:52:     uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
	.loc 1 52 41
	MOV.W	10(R1), R7	 ; %sfp, tmp715
.LVL85:
	ADD.W	R12, R7	 ; tmp928, tmp715
	MOV.W	R5, R12	 ; tmp833, tmp316
	CMP.W	10(R1), R7 { JLO	.L84	 ; %sfp, tmp715,,
	MOV.B	#0, R12	 ;, tmp316
.L84:
	ADD.W	30(R1), R13	 ; %sfp, tmp716
	MOV.B	#1, R4	 ;, tmp318
.LVL86:
	CMP.W	30(R1), R13 { JLO	.L85	 ; %sfp, tmp716,,
	MOV.B	#0, R4	 ;, tmp318
.L85:
	ADD.W	R13, R12	 ; tmp716, tmp316
	MOV.W	R12, 10(R1)	 ; tmp316, %sfp
	MOV.W	R5, R12	 ; tmp833, tmp321
	CMP.W	R13, 10(R1) { JLO	.L86	 ; tmp716, %sfp,,
	MOV.B	#0, R12	 ;, tmp321
.L86:
	BIS.W	R12, R4	 ; tmp318, tmp321
	ADD.W	32(R1), R14	 ; %sfp, tmp717
	MOV.B	#1, R12	 ;, tmp322
	CMP.W	32(R1), R14 { JLO	.L87	 ; %sfp, tmp717,,
	MOV.B	#0, R12	 ;, tmp322
.L87:
	ADD.W	R14, R4	 ; tmp717, tmp324
	MOV.W	R5, R13	 ; tmp833, tmp325
	CMP.W	R14, R4 { JLO	.L88	 ; tmp717, tmp324,,
	MOV.B	#0, R13	 ;, tmp325
.L88:
	BIS.W	R13, R12	 ; tmp322, tmp325
	MOV.W	50(R1), R6	 ; %sfp, tmp718
.LVL87:
	ADD.W	R15, R6	 ; tmp714, tmp718
	ADD.W	R12, R6	 ; tmp322, tmp718
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:52:     uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
	.loc 1 52 59
	MOV.W	4(R1), R8	 ; %sfp,
.LVL88:
	MOV.W	14(R1), R9	 ; %sfp,
	MOV.W	20(R1), R10	 ; %sfp,
	MOV.W	8(R1), R11	 ; %sfp,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL89:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:52:     uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
	.loc 1 52 14
	ADD.W	R7, R12	 ; tmp715, tmp932
	MOV.W	R12, 20(R1)	 ; tmp932, %sfp
.LVL90:
	MOV.W	R5, R12	 ; tmp833, tmp329
	CMP.W	R7, 20(R1) { JLO	.L89	 ; tmp715, %sfp,,
	MOV.B	#0, R12	 ;, tmp329
.L89:
	ADD.W	10(R1), R13	 ; %sfp, tmp724
	MOV.B	#1, R7	 ;, tmp331
	CMP.W	10(R1), R13 { JLO	.L90	 ; %sfp, tmp724,,
	MOV.B	#0, R7	 ;, tmp331
.L90:
	ADD.W	R13, R12	 ; tmp724, tmp329
	MOV.W	R12, 8(R1)	 ; tmp329, %sfp
	MOV.W	R5, R12	 ; tmp833, tmp334
	CMP.W	R13, 8(R1) { JLO	.L91	 ; tmp724, %sfp,,
	MOV.B	#0, R12	 ;, tmp334
.L91:
	BIS.W	R12, R7	 ; tmp331, tmp334
	ADD.W	R4, R14	 ; tmp324, tmp725
	MOV.B	#1, R12	 ;, tmp335
	CMP.W	R4, R14 { JLO	.L92	 ; tmp324, tmp725,,
	MOV.B	#0, R12	 ;, tmp335
.L92:
	ADD.W	R14, R7	 ; tmp725, tmp337
	MOV.W	R5, R13	 ; tmp833, tmp338
	CMP.W	R14, R7 { JLO	.L93	 ; tmp725, tmp337,,
	MOV.B	#0, R13	 ;, tmp338
.L93:
	BIS.W	R13, R12	 ; tmp335, tmp338
	ADD.W	R6, R15	 ; tmp718, tmp726
	ADD.W	R15, R12	 ; tmp726, tmp335
	MOV.W	R12, 10(R1)	 ; tmp335, %sfp
.LVL91:
	.loc 1 53 5 is_stmt 1
	.loc 1 54 5
.LBE100:
.LBE99:
	.loc 1 193 9
.LBB103:
.LBB101:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:53:     *sum = (lo & 0xffffffffULL) | (hi << 32);
	.loc 1 53 39 is_stmt 0
	MOV.W	20(R1), R8	 ; %sfp,
	MOV.W	8(R1), R9	 ; %sfp,
	MOV.W	R7, R10	 ; tmp337,
	MOV.W	R12, R11	 ; tmp335,
	MOV.B	#32, R12	 ;,
.LVL92:
	CALL	#__mspabi_sllll	 ;,
.LVL93:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:53:     *sum = (lo & 0xffffffffULL) | (hi << 32);
	.loc 1 53 33
	BIS.W	4(R1), R12	 ; tmp936, %sfp
	MOV.W	6(R1), R8	 ; %sfp,
	MOV.W	R12, -8(R8)	 ; tmp936, MEM[base: _427, offset: 65528B]
	BIS.W	14(R1), R13	 ; tmp937, %sfp
	MOV.W	R13, -6(R8)	 ; tmp937, MEM[base: _427, offset: 65528B]
	MOV.W	R14, -4(R8)	 ; tmp938, MEM[base: _427, offset: 65528B]
	MOV.W	R15, -2(R8)	 ; tmp939, MEM[base: _427, offset: 65528B]
.LBE101:
.LBE103:
	.loc 1 194 9 is_stmt 1
.LBB104:
.LBB97:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:124:     *hi = p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);
	.loc 1 124 22 is_stmt 0
	MOV.W	24(R1), R8	 ; %sfp,
	MOV.W	28(R1), R9	 ; %sfp,
	MOV.W	42(R1), R10	 ; %sfp,
	MOV.W	44(R1), R11	 ; %sfp,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL94:
	MOV.W	R12, R4	 ; tmp940, tmp735
	MOV.W	R13, R6	 ; tmp941, tmp736
	MOV.W	R14, 14(R1)	 ; tmp942, %sfp
	MOV.W	R15, 24(R1)	 ; tmp943, %sfp
.LVL95:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:124:     *hi = p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);
	.loc 1 124 50
	MOV.W	22(R1), R8	 ; %sfp,
	MOV.W	12(R1), R9	 ; %sfp,
	MOV.W	18(R1), R10	 ; %sfp,
	MOV.W	26(R1), R11	 ; %sfp,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL96:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:124:     *hi = p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32);
	.loc 1 124 43
	ADD.W	R4, R12	 ; tmp735, tmp944
	MOV.W	R12, 12(R1)	 ; tmp944, %sfp
	MOV.W	R5, R12	 ; tmp833, tmp345
	CMP.W	R4, 12(R1) { JLO	.L94	 ; tmp735, %sfp,,
	MOV.B	#0, R12	 ;, tmp345
.L94:
	ADD.W	R6, R13	 ; tmp736, tmp744
	MOV.B	#1, R4	 ;, tmp347
	CMP.W	R6, R13 { JLO	.L95	 ; tmp736, tmp744,,
	MOV.B	#0, R4	 ;, tmp347
.L95:
	ADD.W	R13, R12	 ; tmp744, tmp345
	MOV.W	R12, 4(R1)	 ; tmp345, %sfp
	MOV.W	R5, R12	 ; tmp833, tmp350
	CMP.W	R13, 4(R1) { JLO	.L96	 ; tmp744, %sfp,,
	MOV.B	#0, R12	 ;, tmp350
.L96:
	BIS.W	R12, R4	 ; tmp347, tmp350
	ADD.W	14(R1), R14	 ; %sfp, tmp745
	MOV.B	#1, R12	 ;, tmp351
	CMP.W	14(R1), R14 { JLO	.L97	 ; %sfp, tmp745,,
	MOV.B	#0, R12	 ;, tmp351
.L97:
	ADD.W	R14, R4	 ; tmp745, tmp353
	MOV.W	R5, R13	 ; tmp833, tmp354
	CMP.W	R14, R4 { JLO	.L98	 ; tmp745, tmp353,,
	MOV.B	#0, R13	 ;, tmp354
.L98:
	BIS.W	R13, R12	 ; tmp351, tmp354
	MOV.W	24(R1), R6	 ; %sfp, tmp746
	ADD.W	R15, R6	 ; tmp742, tmp746
	ADD.W	R12, R6	 ; tmp351, tmp746
.LBE97:
.LBE104:
.LBB105:
.LBB102:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:54:     *cout = hi >> 32;
	.loc 1 54 16
	MOV.W	20(R1), R8	 ; %sfp,
	MOV.W	8(R1), R9	 ; %sfp,
	MOV.W	R7, R10	 ; tmp337,
	MOV.W	10(R1), R11	 ; %sfp,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL97:
	MOV.W	R13, R9	 ; tmp949, tmp748
	MOV.W	R14, R10	 ; tmp950, tmp749
	MOV.W	R15, R14	 ; tmp951, tmp750
.LBE102:
.LBE105:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:194:         carry = p_hi + cout;
	.loc 1 194 15
	ADD.W	12(R1), R12	 ; %sfp, tmp751
	MOV.W	R5, R15	 ; tmp833, tmp358
	CMP.W	12(R1), R12 { JLO	.L99	 ; %sfp, tmp751,,
	MOV.B	#0, R15	 ;, tmp358
.L99:
	ADD.W	4(R1), R9	 ; %sfp, tmp752
	MOV.B	#1, R13	 ;, tmp360
	CMP.W	4(R1), R9 { JLO	.L100	 ; %sfp, tmp752,,
	MOV.B	#0, R13	 ;, tmp360
.L100:
	ADD.W	R9, R15	 ; tmp752, tmp362
	MOV.W	R5, R8	 ; tmp833, tmp363
	CMP.W	R9, R15 { JLO	.L101	 ; tmp752, tmp362,,
	MOV.B	#0, R8	 ;, tmp363
.L101:
	BIS.W	R8, R13	 ; tmp360, tmp363
	ADD.W	R4, R10	 ; tmp353, tmp753
	MOV.B	#1, R9	 ;, tmp364
	CMP.W	R4, R10 { JLO	.L102	 ; tmp353, tmp753,,
	MOV.B	#0, R9	 ;, tmp364
.L102:
	ADD.W	R10, R13	 ; tmp753, tmp366
	MOV.W	R5, R8	 ; tmp833, tmp367
	CMP.W	R10, R13 { JLO	.L103	 ; tmp753, tmp366,,
	MOV.B	#0, R8	 ;, tmp367
.L103:
	BIS.W	R8, R9	 ; tmp364, tmp367
	ADD.W	R6, R14	 ; tmp746, tmp754
	MOV.W	R12, 4(R1)	 ; tmp751, %sfp
	MOV.W	R15, 14(R1)	 ; tmp362, %sfp
	MOV.W	R13, 10(R1)	 ; tmp366, %sfp
.LVL98:
	ADD.W	R14, R9	 ; tmp754, tmp364
	MOV.W	R9, 8(R1)	 ; tmp364, %sfp
.LVL99:
.LBE93:
	.loc 1 189 24 is_stmt 1
	.loc 1 189 17
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:189:     for (i = 0; i < 5; i++) {
	.loc 1 189 5 is_stmt 0
	CMP.W	6(R1), 52(R1) { JEQ	.L104	 ; %sfp, %sfp,,
	MOV.W	16(R1), R10	 ; %sfp,
	MOV.W	@R10, R8	 ; MEM[base: _424, offset: 0B], pretmp_481
	MOV.W	2(R10), R9	 ; MEM[base: _424, offset: 0B], pretmp_481
.LVL100:
	MOV.W	4(R10), 22(R1)	 ; MEM[base: _424, offset: 0B], %sfp
	MOV.W	6(R10), 12(R1)	 ; MEM[base: _424, offset: 0B], %sfp
	ADD.W	#8, R10	 ;,
	MOV.W	R10, 16(R1)	 ;, %sfp
	BR	#.L105	 ;
.LVL101:
.L104:
	MOV.W	R1, R4	 ;, ivtmp.102
	ADD.W	#168, R4	 ;, ivtmp.102
	MOV.B	#200, R12	 ;,
.LVL102:
	ADD.W	R1, R12	 ;,
	MOV.W	R12, 18(R1)	 ;, %sfp
.LBB106:
.LBB107:
.LBB108:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:51:     uint64_t lo = (a & 0xffffffffULL) + (b & 0xffffffffULL) + (c & 0xffffffffULL);
	.loc 1 51 39
	MOV.W	14(R1), R6	 ; %sfp, carry
	MOV.W	10(R1), R5	 ; %sfp, carry
.LVL103:
.L116:
.LBE108:
.LBE107:
	.loc 1 197 9 is_stmt 1
	.loc 1 198 9
	MOV.W	@R4, R8	 ; MEM[base: _439, offset: 0B], _104
	MOV.W	2(R4), R9	 ; MEM[base: _439, offset: 0B], _104
	MOV.W	4(R4), R10	 ; MEM[base: _439, offset: 0B], _104
	MOV.W	6(R4), R11	 ; MEM[base: _439, offset: 0B], _104
	ADD.W	#8, R4	 ;, ivtmp.102
.LVL104:
.LBB111:
.LBB109:
	.loc 1 51 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:51:     uint64_t lo = (a & 0xffffffffULL) + (b & 0xffffffffULL) + (c & 0xffffffffULL);
	.loc 1 51 39 is_stmt 0
	MOV.W	4(R1), R13	 ; %sfp,
	ADD.W	R8, R13	 ; _104,
	MOV.W	R13, 16(R1)	 ;, %sfp
	MOV.B	#1, R12	 ;, tmp372
	CMP.W	R8, R13 { JLO	.L106	 ; _104,,,
	MOV.B	#0, R12	 ;, tmp372
.L106:
	ADD.W	R9, R6	 ; _104, tmp760
.LVL105:
	MOV.B	#1, R7	 ;, tmp374
	CMP.W	R9, R6 { JLO	.L107	 ; _104, tmp760,,
	MOV.B	#0, R7	 ;, tmp374
.L107:
	ADD.W	R6, R12	 ; tmp760, tmp372
	MOV.W	R12, 6(R1)	 ; tmp372, %sfp
	MOV.B	#1, R12	 ;, tmp377
	CMP.W	R6, 6(R1) { JLO	.L108	 ; tmp760, %sfp,,
	MOV.B	#0, R12	 ;, tmp377
.L108:
	BIS.W	R12, R7	 ; tmp374, tmp377
	MOV.B	#0, R6	 ;, tmp378
	ADD.W	R5, R7	 ; carry, tmp380
	MOV.B	#1, R12	 ;, tmp381
	CMP.W	R5, R7 { JLO	.L110	 ; carry, tmp380,,
	MOV.B	#0, R12	 ;, tmp381
.L110:
	BIS.W	R12, R6	 ; tmp378, tmp381
	ADD.W	8(R1), R6	 ; %sfp, tmp382
.LVL106:
	.loc 1 52 5 is_stmt 1
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:52:     uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
	.loc 1 52 22 is_stmt 0
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL107:
	MOV.W	R12, 4(R1)	 ; tmp952, %sfp
	MOV.W	R13, R5	 ; tmp953, tmp764
	MOV.W	R14, 8(R1)	 ; tmp954, %sfp
	MOV.W	R15, 12(R1)	 ; tmp955, %sfp
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:52:     uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
	.loc 1 52 59
	MOV.W	16(R1), R8	 ; %sfp,
	MOV.W	6(R1), R9	 ; %sfp,
	MOV.W	R7, R10	 ; tmp380,
	MOV.W	R6, R11	 ; tmp382,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL108:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:52:     uint64_t hi = (a >> 32) + (b >> 32) + (c >> 32) + (lo >> 32);
	.loc 1 52 14
	MOV.W	4(R1), R8	 ; %sfp, tmp771
	ADD.W	R12, R8	 ; tmp956, tmp771
	MOV.B	#1, R9	 ;, tmp386
	CMP.W	4(R1), R8 { JLO	.L111	 ; %sfp, tmp771,,
	MOV.B	#0, R9	 ;, tmp386
.L111:
	ADD.W	R5, R13	 ; tmp764, tmp772
	MOV.B	#1, R10	 ;, tmp388
	CMP.W	R5, R13 { JLO	.L112	 ; tmp764, tmp772,,
	MOV.B	#0, R10	 ;, tmp388
.L112:
	ADD.W	R13, R9	 ; tmp772, tmp390
	MOV.B	#1, R12	 ;, tmp391
	CMP.W	R13, R9 { JLO	.L113	 ; tmp772, tmp390,,
	MOV.B	#0, R12	 ;, tmp391
.L113:
	BIS.W	R12, R10	 ; tmp388, tmp391
	ADD.W	8(R1), R14	 ; %sfp, tmp773
	MOV.B	#1, R7	 ;, tmp392
.LVL109:
	CMP.W	8(R1), R14 { JLO	.L114	 ; %sfp, tmp773,,
	MOV.B	#0, R7	 ;, tmp392
.L114:
	ADD.W	R14, R10	 ; tmp773, tmp394
	MOV.B	#1, R12	 ;, tmp395
	CMP.W	R14, R10 { JLO	.L115	 ; tmp773, tmp394,,
	MOV.B	#0, R12	 ;, tmp395
.L115:
	BIS.W	R12, R7	 ; tmp392, tmp395
	ADD.W	12(R1), R15	 ; %sfp, tmp774
	ADD.W	R15, R7	 ; tmp774, tmp396
.LVL110:
	.loc 1 53 5 is_stmt 1
	.loc 1 54 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:54:     *cout = hi >> 32;
	.loc 1 54 16 is_stmt 0
	MOV.W	R7, R11	 ; tmp396,
	MOV.B	#32, R12	 ;,
	CALL	#__mspabi_srlll	 ;,
.LVL111:
	MOV.W	R12, 4(R1)	 ; tmp960, %sfp
	MOV.W	R13, R6	 ; tmp961, carry
	MOV.W	R14, R5	 ; tmp962, carry
	MOV.W	R15, 8(R1)	 ; tmp963, %sfp
.LVL112:
.LBE109:
.LBE111:
	.loc 1 199 9 is_stmt 1
.LBB112:
.LBB110:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:53:     *sum = (lo & 0xffffffffULL) | (hi << 32);
	.loc 1 53 39 is_stmt 0
	MOV.W	R7, R11	 ; tmp396,
	MOV.B	#32, R12	 ;,
.LVL113:
	CALL	#__mspabi_sllll	 ;,
.LVL114:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:53:     *sum = (lo & 0xffffffffULL) | (hi << 32);
	.loc 1 53 33
	BIS.W	16(R1), R12	 ; tmp964, %sfp
	MOV.W	R12, -8(R4)	 ; tmp964, MEM[base: _438, offset: 65528B]
	BIS.W	6(R1), R13	 ; tmp965, %sfp
	MOV.W	R13, -6(R4)	 ; tmp965, MEM[base: _438, offset: 65528B]
	MOV.W	R14, -4(R4)	 ; tmp966, MEM[base: _438, offset: 65528B]
	MOV.W	R15, -2(R4)	 ; tmp967, MEM[base: _438, offset: 65528B]
.LBE110:
.LBE112:
	.loc 1 200 9 is_stmt 1
.LVL115:
.LBE106:
	.loc 1 196 24
	.loc 1 196 17
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:196:     for (i = 5; i < 9; i++) {
	.loc 1 196 5 is_stmt 0
	CMP.W	R4, 18(R1) { JNE	.L116	 ; ivtmp.102, %sfp,,
	.loc 1 202 29 is_stmt 1
	.loc 1 203 5
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:203:     ge = p521_sc_gte_n(w);
	.loc 1 203 10 is_stmt 0
	MOV.W	R1, R12	 ;,
	ADD.W	#128, R12	 ;,
	CALL	#p521_sc_gte_n	 ;,
.LVL116:
	.loc 1 204 5 is_stmt 1
	MOV.W	R12, R14	 ; tmp968,
	MOV.W	R1, R13	 ;,
	ADD.W	#128, R13	 ;,
	MOV.W	54(R1), R12	 ; %sfp,
.LVL117:
	CALL	#p521_sc_csub_n	 ;
.LVL118:
	.loc 1 205 5
.LBE90:
.LBE89:
	.loc 2 272 5
.LBB117:
.LBB116:
.LBB113:
.LBB114:
.LBB115:
	.loc 2 254 5
	MOV.B	#72, R14	 ;,
	MOV.B	#0, R13	 ;,
	MOV.W	R1, R12	 ;,
	ADD.W	#128, R12	 ;,
	CALL	#memset	 ;,
.LVL119:
	.loc 2 255 5
	MOV.W	@R1, R14	 ; %sfp,
.LVL120:
.LBE115:
.LBE114:
.LBE113:
	.loc 1 206 5
	.loc 1 206 5
	.loc 1 206 5
.LBE116:
.LBE117:
	.loc 1 223 5
	.loc 2 272 5
.LBB118:
.LBB119:
.LBB120:
	.loc 2 254 5
	MOV.B	#72, R14	 ;,
	MOV.B	#0, R13	 ;,
	MOV.W	R1, R12	 ;,
	ADD.W	#56, R12	 ;,
	CALL	#memset	 ;,
.LVL121:
	.loc 2 255 5
	MOV.W	2(R1), R15	 ; %sfp,
.LVL122:
.LBE120:
.LBE119:
.LBE118:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:224: }
	.loc 1 224 1 is_stmt 0
	; start of epilogue
	ADD.W	#200, R1	 ;,
.LCFI28:
	BR	#__mspabi_func_epilog_7	 ;
.LCFI29:
.LVL123:
.L127:
 ; /home/marian/.hermes/cache/scratch/w1373/repo/p521/src/scalar_impl.h:218:     ov = (int)(hi != 0) | p521_sc_gte_n(w);
	.loc 1 218 10
	MOV.B	#0, R13	 ;, tmp217
	BR	#.L67	 ;
.L126:
	MOV.B	#0, R12	 ;, tmp214
	MOV.W	R14, R10 { SUB.W	R13, R10	 ; tmp209, tmp557, tmp216
	MOV.B	#1, R13	 ;, tmp217
	CMP.W	R10, R14 { JLO	.L67	 ; tmp216, tmp557,,
	BR	#.L127	 ;
.L125:
	MOV.B	#0, R14	 ;, tmp212
	BIS.W	R14, R13	 ; tmp209, tmp212
	MOV.B	#0, R14	 ;, tmp557
	SUB.W	38(R1), R14	 ; %sfp, tmp557
	MOV.B	#1, R12	 ;, tmp214
	CMP.W	#0, 38(R1) { JNE	.L66	 ;, %sfp,,
	BR	#.L126	 ;
.L124:
	MOV.B	#0, R13	 ;, tmp209
	MOV.W	R12, R9 { SUB.W	R14, R9	 ; tmp207, tmp556, tmp211
	MOV.B	#1, R14	 ;, tmp212
	CMP.W	R9, R12 { JLO	.L65	 ; tmp211, tmp556,,
	BR	#.L125	 ;
.L123:
	MOV.B	#0, R14	 ;, tmp207
	MOV.B	#0, R12	 ;, tmp556
	SUB.W	36(R1), R12	 ; %sfp, tmp556
	MOV.B	#1, R13	 ;, tmp209
	CMP.W	#0, 36(R1) { JNE	.L64	 ;, %sfp,,
	BR	#.L124	 ;
.LFE80:
	.size	p521_scalar_set_b66, .-p521_scalar_set_b66
