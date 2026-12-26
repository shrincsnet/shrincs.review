// or1k_elf_gcc_13.2_O2
// compiler: or1k-elf-gcc (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0
// cmd: or1k-elf-gcc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc -isystem /home/marian/.local/share/cross-shims/or1k-elf/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.file	"probe2.c"
	.section	.text
	.align 4
	.type	p521_sc_gte_n, @function
p521_sc_gte_n:
	l.movhi	r21, ha(.LANCHOR0)
	l.addi	r21, r21, lo(.LANCHOR0)
	l.addi	r25, r21, 72
	l.movhi	r11, hi(0)
.L2:
	l.lwz	r17, 4(r3)
	l.sub	r11, r17, r11
	l.sfgtu	r11, r17
	l.lwz	r19, 4(r21)
	l.ori	r17, r0, 1
	l.bf	.L4
	l.sub	r19, r11, r19
	l.movhi	r17, hi(0)
.L4:
	l.sfgtu	r19, r11
	l.bf	.L5
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L5:
	l.sub	r17, r0, r17
	l.lwz	r23, 0(r3)
	l.sub	r17, r17, r19
	l.ori	r27, r0, 31
	l.lwz	r19, 0(r21)
	l.sub	r19, r23, r19
	l.sfgtu	r19, r23
	l.sra	r17, r17, r27
	l.add	r19, r17, r19
	l.bf	.L6
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L6:
	l.sfltu	r19, r17
	l.bf	.L7
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L7:
	l.sub	r17, r17, r23
	l.addi	r21, r21, 8
	l.add	r11, r11, r17
	l.sfne	r25, r21
	l.srl	r11, r11, r27
	l.bf	.L2
	l.addi	r3, r3, 8
	l.jr	r9
	l.xori	r11, r11, 1
	.size	p521_sc_gte_n, .-p521_sc_gte_n
	.align 4
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
	l.addi	r1, r1, -4
	l.sw	0(r1), r5
	l.movhi	r17, hi(0)
	l.ori	r19, r0, 31
	l.lwz	r31, 0(r1)
	l.sfne	r31, r17
	l.sra	r13, r31, r19
	l.bf	.L20
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
	l.sfne	r31, r17
.L20:
	l.sub	r15, r0, r13
	l.bnf	.L17
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L17:
	l.movhi	r29, ha(.LANCHOR0)
	l.sub	r11, r0, r31
	l.sub	r15, r15, r19
	l.addi	r31, r31, -1
	l.sub	r13, r13, r17
	l.addi	r29, r29, lo(.LANCHOR0)
	l.addi	r12, r4, 72
	l.movhi	r19, hi(0)
.L10:
	l.lwz	r25, 4(r4)
	l.sub	r19, r25, r19
	l.sfgtu	r19, r25
	l.lwz	r21, 4(r29)
	l.ori	r17, r0, 1
	l.bf	.L12
	l.sub	r21, r19, r21
	l.movhi	r17, hi(0)
.L12:
	l.sfgtu	r21, r19
	l.bf	.L13
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L13:
	l.sub	r17, r0, r17
	l.sub	r17, r17, r19
	l.lwz	r27, 0(r4)
	l.ori	r7, r0, 31
	l.lwz	r19, 0(r29)
	l.sub	r19, r27, r19
	l.sra	r17, r17, r7
	l.sfgtu	r19, r27
	l.add	r23, r19, r17
	l.bf	.L14
	l.ori	r8, r0, 1
	l.movhi	r8, hi(0)
.L14:
	l.sfltu	r23, r19
	l.bf	.L15
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L15:
	l.and	r23, r23, r15
	l.and	r21, r21, r11
	l.and	r27, r27, r13
	l.and	r25, r25, r31
	l.sub	r17, r17, r8
	l.or	r23, r23, r27
	l.or	r21, r21, r25
	l.addi	r4, r4, 8
	l.add	r19, r19, r17
	l.sw	0(r3), r23
	l.sw	4(r3), r21
	l.sfne	r12, r4
	l.srl	r19, r19, r7
	l.addi	r29, r29, 8
	l.bf	.L10
	l.addi	r3, r3, 8
	l.jr	r9
	l.addi	r1, r1, 4
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.global	__muldi3
	.align 4
	.type	p521_scalar_set_b66, @function
p521_scalar_set_b66:
	l.addi	r1, r1, -192
	l.sw	152(r1), r16
	l.addi	r16, r4, 58
	l.sw	168(r1), r24
	l.sw	172(r1), r26
	l.sw	148(r1), r14
	l.sw	156(r1), r18
	l.sw	160(r1), r20
	l.sw	164(r1), r22
	l.sw	176(r1), r28
	l.sw	180(r1), r30
	l.sw	184(r1), r2
	l.sw	188(r1), r9
	l.or	r24, r4, r4
	l.sw	0(r1), r3
	l.or	r26, r5, r5
	l.addi	r27, r1, 4
	l.addi	r13, r1, 68
	l.or	r17, r16, r16
.L22:
	l.lbz	r31, 4(r17)
	l.lbz	r25, 5(r17)
	l.ori	r15, r0, 24
	l.ori	r12, r0, 16
	l.lbz	r29, 0(r17)
	l.lbz	r23, 1(r17)
	l.sll	r31, r31, r15
	l.sll	r25, r25, r12
	l.lbz	r21, 6(r17)
	l.lbz	r19, 2(r17)
	l.sll	r29, r29, r15
	l.or	r25, r25, r31
	l.sll	r23, r23, r12
	l.ori	r31, r0, 8
	l.sll	r21, r21, r31
	l.or	r23, r23, r29
	l.sll	r19, r19, r31
	l.lbz	r29, 7(r17)
	l.lbz	r31, 3(r17)
	l.or	r21, r21, r25
	l.or	r19, r19, r23
	l.or	r21, r29, r21
	l.or	r19, r31, r19
	l.sw	0(r27), r19
	l.sw	4(r27), r21
	l.addi	r27, r27, 8
	l.sfne	r27, r13
	l.bf	.L22
	l.addi	r17, r17, -8
	l.lbz	r17, 0(r24)
	l.ori	r20, r0, 8
	l.sll	r17, r17, r20
	l.lbz	r31, 1(r24)
	l.or	r31, r31, r17
	l.movhi	r28, hi(0)
	l.ori	r22, r0, 9
	l.sw	68(r1), r0
	l.sw	72(r1), r31
	l.sfeq	r26, r28
	l.bf	.L23
	l.srl	r18, r31, r22
	l.jal	p521_sc_gte_n
	l.addi	r3, r1, 4
	l.sfne	r18, r28
	l.bnf	.L45
	l.ori	r17, r0, 1
.L43:
	l.or	r17, r17, r11
	l.sw	0(r26), r17
	l.lbz	r18, 0(r24)
	l.sll	r18, r18, r20
	l.lbz	r31, 1(r24)
	l.or	r31, r31, r18
	l.srl	r18, r18, r22
.L23:
	l.addi	r24, r1, 76
	l.or	r28, r24, r24
	l.addi	r13, r1, 140
	l.or	r25, r24, r24
.L24:
	l.lbz	r29, 4(r16)
	l.lbz	r23, 5(r16)
	l.ori	r15, r0, 24
	l.ori	r12, r0, 16
	l.lbz	r27, 0(r16)
	l.lbz	r21, 1(r16)
	l.sll	r29, r29, r15
	l.sll	r23, r23, r12
	l.lbz	r19, 6(r16)
	l.lbz	r17, 2(r16)
	l.sll	r27, r27, r15
	l.or	r23, r23, r29
	l.sll	r21, r21, r12
	l.ori	r29, r0, 8
	l.sll	r19, r19, r29
	l.or	r21, r21, r27
	l.sll	r17, r17, r29
	l.lbz	r27, 7(r16)
	l.lbz	r29, 3(r16)
	l.or	r19, r19, r23
	l.or	r17, r17, r21
	l.or	r19, r27, r19
	l.or	r17, r29, r17
	l.sw	0(r25), r17
	l.sw	4(r25), r19
	l.addi	r25, r25, 8
	l.sfne	r25, r13
	l.bf	.L24
	l.addi	r16, r16, -8
	l.movhi	r2, ha(.LANCHOR0)
	l.andi	r31, r31, 511
	l.addi	r2, r2, lo(.LANCHOR0)
	l.sw	140(r1), r0
	l.sw	144(r1), r31
	l.addi	r2, r2, 72
	l.addi	r26, r24, 40
	l.or	r14, r24, r24
	l.movhi	r22, hi(0)
	l.movhi	r16, hi(0)
.L25:
	l.movhi	r5, hi(0)
	l.or	r6, r18, r18
	l.movhi	r3, hi(0)
	l.jal	__muldi3
	l.lwz	r4, 4(r2)
	l.lwz	r30, 0(r2)
	l.movhi	r5, hi(0)
	l.or	r4, r30, r30
	l.or	r6, r18, r18
	l.movhi	r3, hi(0)
	l.or	r20, r11, r11
	l.jal	__muldi3
	l.or	r30, r12, r12
	l.add	r17, r12, r20
	l.lwz	r25, 4(r14)
	l.sfltu	r17, r20
	l.add	r12, r25, r30
	l.add	r27, r12, r16
	l.bf	.L36
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L36:
	l.sfltu	r12, r25
	l.bf	.L37
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L37:
	l.sfltu	r27, r12
	l.bf	.L38
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L38:
	l.add	r23, r25, r22
	l.lwz	r25, 0(r14)
	l.add	r12, r25, r17
	l.add	r19, r19, r23
	l.sfltu	r12, r25
	l.add	r17, r12, r19
	l.bf	.L39
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L39:
	l.sfltu	r17, r12
	l.bf	.L40
	l.ori	r16, r0, 1
	l.movhi	r16, hi(0)
.L40:
	l.add	r19, r21, r11
	l.add	r16, r16, r23
	l.sfltu	r19, r11
	l.add	r16, r19, r16
	l.bf	.L41
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L41:
	l.sfltu	r16, r19
	l.sw	0(r14), r17
	l.sw	4(r14), r27
	l.bf	.L42
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L42:
	l.addi	r14, r14, 8
	l.sfne	r26, r14
	l.add	r22, r23, r21
	l.bf	.L25
	l.addi	r2, r2, 8
	l.addi	r21, r24, 32
.L26:
	l.lwz	r17, 44(r28)
	l.add	r16, r17, r16
	l.sfltu	r16, r17
	l.bf	.L34
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L34:
	l.add	r17, r17, r22
	l.lwz	r19, 40(r28)
	l.add	r17, r19, r17
	l.sw	44(r28), r16
	l.sw	40(r28), r17
	l.sfltu	r17, r19
	l.addi	r28, r28, 8
	l.bf	.L35
	l.ori	r16, r0, 1
	l.movhi	r16, hi(0)
.L35:
	l.sfne	r28, r21
	l.bf	.L26
	l.movhi	r22, hi(0)
	l.jal	p521_sc_gte_n
	l.or	r3, r24, r24
	l.or	r5, r11, r11
	l.or	r4, r24, r24
	l.jal	p521_sc_csub_n
	l.lwz	r3, 0(r1)
	l.ori	r5, r0, 72
	l.movhi	r4, hi(0)
	l.jal	memset
	l.or	r3, r24, r24
	l.ori	r5, r0, 72
	l.movhi	r4, hi(0)
	l.jal	memset
	l.addi	r3, r1, 4
	l.addi	r17, r1, 4
	l.lwz	r14, 148(r1)
	l.lwz	r16, 152(r1)
	l.lwz	r18, 156(r1)
	l.lwz	r20, 160(r1)
	l.lwz	r22, 164(r1)
	l.lwz	r24, 168(r1)
	l.lwz	r26, 172(r1)
	l.lwz	r28, 176(r1)
	l.lwz	r30, 180(r1)
	l.lwz	r2, 184(r1)
	l.lwz	r9, 188(r1)
	l.jr	r9
	l.addi	r1, r1, 192
.L45:
	l.j	.L43
	l.movhi	r17, hi(0)
	.size	p521_scalar_set_b66, .-p521_scalar_set_b66
	.align 4
	.global	w1425_probe_seckey
	.type	w1425_probe_seckey, @function
w1425_probe_seckey:
	l.addi	r1, r1, -16
	l.or	r5, r1, r1
	l.sw	8(r1), r16
	l.sw	12(r1), r9
	l.or	r16, r3, r3
	l.jal	p521_scalar_set_b66
	l.sw	0(r1), r0
	l.movhi	r19, hi(0)
	l.lwz	r17, 0(r1)
	l.sfeq	r17, r19
	l.bf	.L55
	l.or	r3, r16, r16
	l.movhi	r29, hi(0)
.L54:
	l.addi	r27, r3, 72
	l.or	r17, r3, r3
	l.movhi	r21, hi(0)
.L47:
	l.lwz	r25, 0(r17)
	l.lwz	r23, 4(r17)
	l.addi	r17, r17, 8
	l.sfne	r27, r17
	l.or	r19, r25, r19
	l.bf	.L47
	l.or	r21, r23, r21
	l.or	r19, r19, r21
	l.movhi	r21, hi(0)
	l.sfne	r19, r21
	l.bf	.L51
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L51:
	l.and	r17, r29, r17
	l.xori	r17, r17, 1
	l.sw	4(r1), r17
	l.lwz	r27, 4(r1)
	l.ori	r17, r0, 31
	l.sfne	r27, r21
	l.sra	r31, r27, r17
	l.bnf	.L52
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L52:
	l.movhi	r29, ha(.LANCHOR0)
	l.sfne	r27, r21
	l.addi	r29, r29, lo(.LANCHOR0)
	l.bf	.L53
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L53:
	l.sub	r13, r0, r31
	l.addi	r15, r27, -1
	l.addi	r21, r29, 112
	l.sub	r31, r31, r19
	l.sub	r27, r0, r27
	l.sub	r13, r13, r17
	l.addi	r29, r29, 184
.L48:
	l.lwz	r25, 0(r21)
	l.lwz	r23, 4(r21)
	l.lwz	r19, 0(r3)
	l.lwz	r17, 4(r3)
	l.and	r19, r19, r31
	l.and	r17, r17, r15
	l.and	r25, r25, r13
	l.and	r23, r23, r27
	l.or	r19, r19, r25
	l.or	r17, r17, r23
	l.addi	r21, r21, 8
	l.sw	0(r3), r19
	l.sw	4(r3), r17
	l.sfne	r29, r21
	l.bf	.L48
	l.addi	r3, r3, 8
	l.lwz	r16, 8(r1)
	l.lwz	r9, 12(r1)
	l.jr	r9
	l.addi	r1, r1, 16
.L55:
	l.j	.L54
	l.ori	r29, r0, 1
	.size	w1425_probe_seckey, .-w1425_probe_seckey
	.align 4
	.global	w1425_probe_sz
	.type	w1425_probe_sz, @function
w1425_probe_sz:
	l.addi	r25, r3, 72
	l.movhi	r17, hi(0)
	l.movhi	r19, hi(0)
.L58:
	l.lwz	r23, 0(r3)
	l.lwz	r21, 4(r3)
	l.addi	r3, r3, 8
	l.sfne	r25, r3
	l.or	r17, r23, r17
	l.bf	.L58
	l.or	r19, r21, r19
	l.or	r17, r17, r19
	l.movhi	r19, hi(0)
	l.sfeq	r17, r19
	l.bf	.L60
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L60:
	l.jr	r9
	 l.nop

	.size	w1425_probe_sz, .-w1425_probe_sz
	.align 4
	.global	w1425_probe_cmov
	.type	w1425_probe_cmov, @function
w1425_probe_cmov:
	l.addi	r1, r1, -4
	l.sw	0(r1), r5
	l.movhi	r17, hi(0)
	l.lwz	r25, 0(r1)
	l.ori	r19, r0, 31
	l.sfne	r25, r17
	l.bnf	.L66
	l.sra	r27, r25, r19
	l.movhi	r19, hi(0)
.L64:
	l.sfne	r25, r17
	l.bf	.L65
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L65:
	l.sub	r29, r0, r27
	l.addi	r13, r25, -1
	l.sub	r27, r27, r19
	l.sub	r25, r0, r25
	l.sub	r29, r29, r17
	l.addi	r31, r3, 72
.L62:
	l.lwz	r23, 0(r4)
	l.lwz	r21, 4(r4)
	l.lwz	r19, 0(r3)
	l.lwz	r17, 4(r3)
	l.and	r19, r19, r27
	l.and	r17, r17, r13
	l.and	r23, r23, r29
	l.and	r21, r21, r25
	l.or	r19, r19, r23
	l.or	r17, r17, r21
	l.sw	0(r3), r19
	l.sw	4(r3), r17
	l.addi	r3, r3, 8
	l.sfne	r3, r31
	l.bf	.L62
	l.addi	r4, r4, 8
	l.jr	r9
	l.addi	r1, r1, 4
.L66:
	l.j	.L64
	l.ori	r19, r0, 1
	.size	w1425_probe_cmov, .-w1425_probe_cmov
	.align 4
	.global	w1425_probe_setb66
	.type	w1425_probe_setb66, @function
w1425_probe_setb66:
	l.j	p521_scalar_set_b66
	 l.nop

	.size	w1425_probe_setb66, .-w1425_probe_setb66
	.align 4
	.global	w1425_probe_add
	.type	w1425_probe_add, @function
w1425_probe_add:
	l.addi	r1, r1, -88
	l.sw	72(r1), r16
	l.or	r16, r1, r1
	l.sw	76(r1), r18
	l.sw	80(r1), r20
	l.sw	84(r1), r9
	l.or	r18, r3, r3
	l.or	r23, r16, r16
	l.addi	r29, r4, 72
	l.movhi	r21, hi(0)
.L70:
	l.lwz	r19, 4(r4)
	l.lwz	r17, 4(r5)
	l.add	r17, r19, r17
	l.sfltu	r17, r19
	l.add	r21, r17, r21
	l.bf	.L72
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L72:
	l.sfltu	r21, r17
	l.bf	.L73
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L73:
	l.lwz	r25, 0(r4)
	l.lwz	r19, 0(r5)
	l.add	r19, r25, r19
	l.add	r17, r17, r27
	l.sfltu	r19, r25
	l.add	r17, r19, r17
	l.bf	.L74
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L74:
	l.sfltu	r17, r19
	l.bf	.L75
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L75:
	l.addi	r4, r4, 8
	l.sw	4(r23), r21
	l.sw	0(r23), r17
	l.sfne	r29, r4
	l.add	r21, r19, r25
	l.addi	r5, r5, 8
	l.bf	.L70
	l.addi	r23, r23, 8
	l.jal	p521_sc_gte_n
	l.or	r3, r16, r16
	l.or	r5, r11, r11
	l.or	r4, r16, r16
	l.or	r3, r18, r18
	l.jal	p521_sc_csub_n
	l.or	r20, r11, r11
	l.ori	r5, r0, 72
	l.movhi	r4, hi(0)
	l.jal	memset
	l.or	r3, r16, r16
	l.or	r11, r20, r20
	l.lwz	r16, 72(r1)
	l.lwz	r18, 76(r1)
	l.lwz	r20, 80(r1)
	l.lwz	r9, 84(r1)
	l.jr	r9
	l.addi	r1, r1, 88
	.size	w1425_probe_add, .-w1425_probe_add
	.align 4
	.global	w1425_probe_equal
	.type	w1425_probe_equal, @function
w1425_probe_equal:
	l.addi	r1, r1, -188
	l.movhi	r25, hi(134152192)
	l.sw	168(r1), r16
	l.sw	172(r1), r18
	l.sw	176(r1), r20
	l.sw	180(r1), r22
	l.sw	184(r1), r9
	l.or	r23, r3, r3
	l.or	r17, r1, r1
	l.addi	r27, r1, 80
	l.or	r19, r1, r1
	l.ori	r25, r25, 65532
.L78:
	l.lwz	r21, 0(r23)
	l.sub	r21, r25, r21
	l.sw	0(r19), r21
	l.addi	r19, r19, 4
	l.sfne	r19, r27
	l.bf	.L78
	l.addi	r23, r23, 4
	l.movhi	r19, hi(8323072)
	l.ori	r19, r19, 65532
	l.lwz	r21, 80(r3)
	l.sub	r19, r19, r21
	l.sw	80(r1), r19
	l.addi	r23, r1, 84
.L79:
	l.lwz	r19, 0(r17)
	l.lwz	r21, 0(r4)
	l.add	r19, r19, r21
	l.sw	0(r17), r19
	l.addi	r17, r17, 4
	l.sfne	r17, r23
	l.bf	.L79
	l.addi	r4, r4, 4
	l.addi	r3, r1, 84
	l.ori	r5, r0, 84
	l.jal	memcpy
	l.or	r4, r1, r1
	l.ori	r17, r0, 21
	l.movhi	r21, hi(2031616)
	l.lwz	r19, 164(r1)
	l.ori	r21, r21, 65535
	l.srl	r17, r19, r17
	l.movhi	r16, hi(33488896)
	l.and	r19, r19, r21
	l.ori	r16, r16, 65535
	l.lwz	r21, 84(r1)
	l.add	r17, r17, r21
	l.sw	164(r1), r19
	l.or	r3, r11, r11
	l.sw	84(r1), r17
	l.addi	r19, r1, 88
	l.addi	r25, r1, 168
	l.movhi	r18, hi(0)
	l.or	r20, r16, r16
.L80:
	l.ori	r21, r0, 25
	l.srl	r23, r17, r21
	l.and	r21, r17, r20
	l.lwz	r17, 0(r19)
	l.add	r17, r23, r17
	l.sw	0(r19), r17
	l.sw	-4(r19), r21
	l.addi	r19, r19, 4
	l.sfne	r19, r25
	l.or	r18, r18, r21
	l.bf	.L80
	l.and	r16, r16, r21
	l.ori	r5, r0, 84
	l.movhi	r4, hi(0)
	l.jal	memset
	l.lwz	r22, 164(r1)
	l.sfeq	r16, r20
	l.bf	.L84
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L84:
	l.movhi	r19, hi(2031616)
	l.ori	r19, r19, 65535
	l.sfeq	r22, r19
	l.or	r18, r18, r22
	l.bf	.L85
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L85:
	l.movhi	r21, hi(0)
	l.sfeq	r18, r21
	l.and	r17, r17, r19
	l.bf	.L86
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L86:
	l.or	r11, r11, r17
	l.lwz	r16, 168(r1)
	l.lwz	r18, 172(r1)
	l.lwz	r20, 176(r1)
	l.lwz	r22, 180(r1)
	l.lwz	r9, 184(r1)
	l.jr	r9
	l.addi	r1, r1, 188
	.size	w1425_probe_equal, .-w1425_probe_equal
	.section	.rodata
	.align 4
	.set	.LANCHOR0,. + 0
	.type	p521_sc_n, @object
	.size	p521_sc_n, 72
p521_sc_n:
	.long	-1150306530
	.long	-1858575351
	.long	1001769400
	.long	-1986246738
	.long	2144076104
	.long	-150362672
	.long	1367771011
	.long	-1087400341
	.long	-1
	.long	-6
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	0
	.long	511
	.type	p521_sc_nc, @object
	.size	p521_sc_nc, 40
p521_sc_nc:
	.long	1150306529
	.long	1858575351
	.long	-1001769401
	.long	1986246737
	.long	-2144076105
	.long	150362671
	.long	-1367771012
	.long	1087400340
	.long	0
	.long	5
	.type	p521_scalar_zero, @object
	.size	p521_scalar_zero, 72
p521_scalar_zero:
	.zero	72
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
