// sh2a_elf_gcc_13.2_O2
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m2a -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.file	"probe2.c"
	.text
	.text
	.align 1
	.align 2
	.type	_p521_sc_gte_n, @function
_p521_sc_gte_n:
	mov.l	r8,@-r15
	mov	#0,r0
	mov.l	.L6,r3
	mov	#0,r6
	mov.l	r9,@-r15
	mov	#9,r7
	mov.l	r10,@-r15
	mov	#0,r10
	.align 2
.L2:
	mov.l	@(4,r4),r2
	clrt
	mov.l	@(4,r3),r9
	mov	#0,r1
	mov.l	@r4,r8
	add	#8,r4
	subc	r0,r2
	mov.l	@r3,r5
	subc	r10,r1
	clrt
	mov	#0,r10
	subc	r9,r2
	subc	r10,r1
	cmp/gt	r1,r6
	mov	#0,r2
	subc	r9,r9
	mov	r8,r1
	clrt
	mov	#0,r8
	subc	r5,r1
	mov	r9,r0
	subc	r8,r2
	clrt
	addc	r1,r9
	addc	r2,r0
	shll	r0
	movt	r0
	dt	r7
	bf.s	.L2
	add	#8,r3
	mov.l	@r15+,r10
	xor	#1,r0
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L7:
	.align 2
.L6:
	.long	_p521_sc_n
	.size	_p521_sc_gte_n, .-_p521_sc_gte_n
	.align 1
	.align 2
	.type	_p521_sc_csub_n, @function
_p521_sc_csub_n:
	mov.l	r8,@-r15
	mov	#-1,r3
	mov.l	r9,@-r15
	mov	#9,r8
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov	#0,r12
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	add	#-8,r15
	mov.l	.L11,r0
	mov.l	r6,@(4,r15)
	mov.l	@(4,r15),r2
	mov	r2,r9
	shll	r2
	subc	r1,r1
	clrt
	mov	#-1,r2
	negc	r9,r11
	negc	r1,r10
	clrt
	addc	r3,r9
	addc	r2,r1
	mov.l	r1,@r15
	mov	#0,r1
	.align 2
.L9:
	mov.l	@(4,r5),r3
	clrt
	mov.l	@(4,r0),r13
	mov	#0,r14
	mov.l	@r5,r7
	add	#8,r5
	mov	r3,r2
	subc	r1,r2
	mov	r14,r1
	subc	r12,r1
	clrt
	mov.l	@r0,r6
	subc	r13,r2
	mov	r1,r13
	mov	#0,r12
	subc	r12,r13
	mov	r7,r12
	clrt
	mov	#0,r1
	subc	r6,r12
	subc	r14,r1
	cmp/gt	r13,r14
	and	r11,r2
	subc	r6,r6
	clrt
	mov	r6,r13
	addc	r12,r6
	addc	r13,r1
	mov.l	@r15,r13
	and	r10,r6
	and	r9,r3
	and	r13,r7
	shll	r1
	or	r7,r6
	or	r3,r2
	mov.l	r6,@r4
	movt	r1
	mov.l	r2,@(4,r4)
	dt	r8
	add	#8,r0
	mov	#0,r12
	bf.s	.L9
	add	#8,r4
	add	#8,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L12:
	.align 2
.L11:
	.long	_p521_sc_n
	.size	_p521_sc_csub_n, .-_p521_sc_csub_n
	.align 1
	.align 2
	.type	_p521_scalar_set_b66, @function
_p521_scalar_set_b66:
	mov.l	r8,@-r15
	mov	#8,r7
	mov.l	r9,@-r15
	mov	r5,r9
	mov.l	r10,@-r15
	mov	r5,r10
	mov.l	r11,@-r15
	add	#58,r10
	mov.l	r12,@-r15
	mov	r6,r11
	mov.l	r13,@-r15
	mov	r10,r1
	mov.l	r14,@-r15
	sts.l	pr,@-r15
	add	#-80,r15
	add	#-80,r15
	mov	r15,r8
	mov.l	r4,@(12,r15)
	add	#16,r8
	mov	r8,r3
	.align 2
.L14:
	mov.b	@(4,r1),r2
	dt	r7
	mov.b	@(5,r1),r6
	add	#-8,r1
	shll16	r2
	mov.b	@(15,r1),r5
	extu.b	r6,r6
	shll8	r2
	shll16	r6
	or	r2,r6
	mov.b	@(14,r1),r2
	extu.b	r5,r5
	extu.b	r2,r2
	swap.b	r2,r2
	or	r6,r2
	mov.b	@(9,r1),r6
	or	r2,r5
	mov.b	@(8,r1),r2
	extu.b	r6,r6
	mov.l	r5,@(4,r3)
	shll16	r2
	shll8	r2
	shll16	r6
	or	r2,r6
	mov.b	@(10,r1),r2
	extu.b	r2,r2
	swap.b	r2,r2
	or	r6,r2
	mov.b	@(11,r1),r6
	extu.b	r6,r6
	or	r6,r2
	mov.l	r2,@r3
	bf.s	.L14
	add	#8,r3
	mov.b	@r9,r7
	mov.b	@(1,r9),r1
	extu.b	r7,r7
	extu.b	r1,r1
	swap.b	r7,r7
	or	r1,r7
	mov	r7,r2
	shlr8	r2
	shlr	r2
	mov.l	r7,@(68,r8)
	clrt
	mov	#0,r1
	movt	r4
	mov.l	r1,@(64,r8)
	mov.l	r2,@(4,r15)
	tst	r11,r11
	bf.s	.L45
	mov.l	r4,@r15
	bra	.L35
	nop
.L45:
	mov.l	.L40,r1
	mov	r8,r4
	jsr	@r1
	mov.l	r1,@(8,r15)
	mov.l	@r15,r1
	tst	r1,r1
	bf.s	.L34
	mov.l	@(4,r15),r2
	bra	.L36
	tst	r2,r2
.L34:
	movrt	r1
.L46:
	or	r0,r1
	mov.l	r1,@r11
	mov.b	@r9,r7
	mov.b	@(1,r9),r9
	extu.b	r7,r7
	extu.b	r9,r9
	swap.b	r7,r7
	or	r9,r7
	mov	r7,r2
	shlr8	r2
	shlr	r2
	clrt
	mov.l	r2,@(4,r15)
	movt	r4
	mov.l	r4,@r15
.L15:
	mov	r15,r9
	mov	#8,r3
	add	#88,r9
	mov	r9,r2
	.align 2
.L16:
	mov.b	@(4,r10),r1
	dt	r3
	mov.b	@(5,r10),r6
	add	#-8,r10
	shll16	r1
	mov.b	@(15,r10),r5
	extu.b	r6,r6
	shll8	r1
	shll16	r6
	or	r1,r6
	mov.b	@(14,r10),r1
	extu.b	r5,r5
	extu.b	r1,r1
	swap.b	r1,r1
	or	r6,r1
	mov.b	@(9,r10),r6
	or	r1,r5
	mov.b	@(8,r10),r1
	extu.b	r6,r6
	mov.l	r5,@(4,r2)
	shll16	r1
	shll8	r1
	shll16	r6
	or	r1,r6
	mov.b	@(10,r10),r1
	extu.b	r1,r1
	swap.b	r1,r1
	or	r6,r1
	mov.b	@(11,r10),r6
	extu.b	r6,r6
	or	r6,r1
	mov.l	r1,@r2
	bf.s	.L16
	add	#8,r2
	mov	#0,r1
	mov.l	.L38,r11
	mov.l	r1,@(64,r9)
	movi20	#511,r1
	and	r1,r7
	mov	r9,r10
	mov.l	r7,@(68,r9)
	mov	#0,r1
	mov	#0,r7
	mov	#5,r12
	.align 2
.L17:
	mov.l	@(4,r11),r2
	clrt
	mov.l	@(4,r15),r4
	mov	#0,r13
	mov.l	@r15,r0
	mov.l	@r11,r3
	mov	r2,r6
	dmulu.l	r4,r2
	mov.l	@(4,r10),r14
	mulr	r0,r6
	sts	macl,r5
	sts	mach,r2
	dmulu.l	r4,r3
	add	r6,r2
	mov	r3,r6
	mov	#0,r4
	mulr	r0,r6
	sts	mach,r3
	sts	macl,r0
	add	r6,r3
	addc	r0,r2
	mov.l	@r10,r0
	mov	#0,r6
	addc	r6,r4
	clrt
	add	#8,r10
	addc	r14,r5
	addc	r13,r6
	clrt
	addc	r7,r5
	addc	r1,r6
	clrt
	mov	#0,r1
	addc	r0,r2
	mov	#0,r7
	addc	r1,r7
	clrt
	addc	r6,r2
	addc	r1,r7
	mov	r10,r1
	clrt
	add	#-8,r1
	mov.l	r2,@r1
	addc	r4,r3
	mov	#0,r2
	mov.l	r5,@(4,r1)
	mov	#0,r1
	addc	r2,r1
	clrt
	addc	r3,r7
	addc	r2,r1
	dt	r12
	bf.s	.L17
	add	#8,r11
	movi20	#128,r5
	mov	#4,r4
	add	r15,r5
	mov	r1,r6
	mov	r7,r2
.L18:
	mov.l	@(4,r5),r7
	clrt
	mov.l	@r5,r1
	mov	#0,r3
	add	#8,r5
	addc	r2,r7
	addc	r6,r3
	clrt
	mov	#0,r2
	addc	r3,r1
	mov	r5,r3
	mov	#0,r6
	add	#-8,r3
	addc	r6,r2
	mov.l	r1,@r3
	dt	r4
	bf.s	.L18
	mov.l	r7,@(4,r3)
	mov.l	@(8,r15),r1
	jsr	@r1
	mov	r9,r4
	mov.l	.L39,r1
	mov	r0,r6
	mov.l	@(12,r15),r4
	jsr	@r1
	mov	r9,r5
	mov	#0,r0
	mov	r9,r2
	mov	#18,r1
.L20:
	dt	r1
	bf.s	.L20
	mov.l	r0,@r2+
	mov	#0,r0
	mov	r8,r2
	mov	#18,r1
.L23:
	dt	r1
	bf.s	.L23
	mov.l	r0,@r2+
	add	#80,r15
	add	#80,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L36:
	bra	.L46
	movrt	r1
	.align 1
.L35:
	mov.l	.L40,r5
	bra	.L15
	mov.l	r5,@(8,r15)
.L41:
	.align 2
.L40:
	.long	_p521_sc_gte_n
.L38:
	.long	_p521_sc_nc
.L39:
	.long	_p521_sc_csub_n
	.size	_p521_scalar_set_b66, .-_p521_scalar_set_b66
	.align 1
	.align 2
	.global	_w1425_probe_seckey
	.type	_w1425_probe_seckey, @function
_w1425_probe_seckey:
	mov.l	r8,@-r15
	mov	#0,r1
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov	r4,r11
	sts.l	pr,@-r15
	add	#-8,r15
	mov.l	r1,@r15
	mov.l	.L52,r1
	jsr	@r1
	mov	r15,r6
	mov.l	@r15,r1
	mov	r11,r6
	mov	#0,r7
	mov	r11,r3
	add	#72,r6
	tst	r1,r1
	mov	#0,r5
	movt	r0
	mov	r11,r1
	mov	#9,r2
	.align 2
.L48:
	mov.l	@r1,r8
	dt	r2
	mov.l	@(4,r1),r4
	add	#8,r1
	or	r8,r7
	bf.s	.L48
	or	r4,r5
	or	r5,r7
	tst	r7,r7
	mov	#-1,r10
	movrt	r1
	mov.l	.L53,r7
	and	r1,r0
	xor	#1,r0
	mov.l	r0,@(4,r15)
	mov	#-1,r9
	mov.l	@(4,r15),r1
	sub	r11,r6
	add	#-8,r6
	shlr2	r6
	mov	r1,r8
	shll	r1
	subc	r0,r0
	clrt
	addc	r8,r10
	addc	r0,r9
	clrt
	negc	r8,r8
	negc	r0,r0
	shlr	r6
	add	#1,r6
	.align 2
.L49:
	mov.l	@r3,r2
	dt	r6
	mov.l	@(4,r3),r1
	add	#8,r3
	mov.l	@r7,r11
	mov	r3,r4
	mov.l	@(4,r7),r5
	and	r9,r2
	and	r10,r1
	and	r0,r11
	and	r8,r5
	add	#-8,r4
	or	r11,r2
	or	r5,r1
	mov.l	r2,@r4
	mov.l	r1,@(4,r4)
	bf.s	.L49
	add	#8,r7
	add	#8,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L54:
	.align 2
.L52:
	.long	_p521_scalar_set_b66
.L53:
	.long	_p521_scalar_zero
	.size	_w1425_probe_seckey, .-_w1425_probe_seckey
	.align 1
	.align 2
	.global	_w1425_probe_sz
	.type	_w1425_probe_sz, @function
_w1425_probe_sz:
	mov	#0,r2
	mov	#0,r3
	mov	#9,r1
	.align 2
.L56:
	mov.l	@r4,r6
	dt	r1
	mov.l	@(4,r4),r7
	add	#8,r4
	or	r6,r2
	bf.s	.L56
	or	r7,r3
	or	r3,r2
	tst	r2,r2
	rts	
	movt	r0
	.size	_w1425_probe_sz, .-_w1425_probe_sz
	.align 1
	.align 2
	.global	_w1425_probe_cmov
	.type	_w1425_probe_cmov, @function
_w1425_probe_cmov:
	mov.l	r8,@-r15
	mov	#9,r7
	mov.l	r9,@-r15
	mov	#-1,r9
	mov.l	r10,@-r15
	mov	#-1,r10
	mov.l	r11,@-r15
	add	#-4,r15
	mov.l	r6,@r15
	mov.l	@r15,r1
	mov	r1,r8
	shll	r1
	subc	r0,r0
	clrt
	addc	r8,r10
	addc	r0,r9
	clrt
	negc	r8,r8
	negc	r0,r0
	.align 2
.L59:
	mov.l	@r4,r2
	dt	r7
	mov.l	@(4,r4),r1
	add	#8,r4
	mov.l	@r5,r11
	mov	r4,r6
	mov.l	@(4,r5),r3
	and	r9,r2
	and	r10,r1
	and	r0,r11
	and	r8,r3
	add	#-8,r6
	or	r11,r2
	or	r3,r1
	mov.l	r2,@r6
	mov.l	r1,@(4,r6)
	bf.s	.L59
	add	#8,r5
	add	#4,r15
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_w1425_probe_cmov, .-_w1425_probe_cmov
	.align 1
	.align 2
	.global	_w1425_probe_setb66
	.type	_w1425_probe_setb66, @function
_w1425_probe_setb66:
	mov.l	.L63,r1
	jmp	@r1
	nop
.L64:
	.align 2
.L63:
	.long	_p521_scalar_set_b66
	.size	_w1425_probe_setb66, .-_w1425_probe_setb66
	.align 1
	.align 2
	.global	_w1425_probe_add
	.type	_w1425_probe_add, @function
_w1425_probe_add:
	mov.l	r8,@-r15
	mov	#0,r2
	mov.l	r9,@-r15
	mov	r4,r8
	mov.l	r10,@-r15
	mov	#9,r4
	mov.l	r11,@-r15
	mov	#0,r11
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	sts.l	pr,@-r15
	add	#-72,r15
	mov	r15,r9
	mov	r15,r7
	.align 2
.L66:
	mov.l	@(4,r5),r3
	clrt
	mov.l	@(4,r6),r12
	mov	#0,r0
	mov	#0,r13
	mov.l	@r6,r10
	mov.l	@r5,r1
	add	#8,r6
	addc	r12,r3
	addc	r13,r0
	clrt
	add	#8,r5
	addc	r2,r3
	addc	r11,r0
	mov.l	r3,@(4,r7)
	clrt
	mov	#0,r2
	addc	r10,r1
	mov	#0,r11
	addc	r11,r2
	clrt
	mov	#0,r10
	addc	r0,r1
	addc	r10,r2
	mov.l	r1,@r7
	dt	r4
	bf.s	.L66
	add	#8,r7
	mov.l	.L72,r0
	jsr	@r0
	mov	r15,r4
	mov.l	.L73,r1
	mov	r0,r10
	mov	r0,r6
	mov	r15,r5
	jsr	@r1
	mov	r8,r4
	mov	#0,r0
	mov	r15,r2
	mov	#18,r1
.L68:
	dt	r1
	bf.s	.L68
	mov.l	r0,@r2+
	mov	r10,r0
	add	#72,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L74:
	.align 2
.L72:
	.long	_p521_sc_gte_n
.L73:
	.long	_p521_sc_csub_n
	.size	_w1425_probe_add, .-_w1425_probe_add
	.align 1
	.align 2
	.global	_w1425_probe_equal
	.type	_w1425_probe_equal, @function
_w1425_probe_equal:
	mov.l	r8,@-r15
	mov	#20,r1
	sts.l	pr,@-r15
	mov.l	.L86,r8
	add	#-84,r15
	add	#-84,r15
	mov	r4,r7
	mov	r15,r3
	mov	r15,r2
	.align 2
.L76:
	mov.l	@r7+,r6
	mov	r8,r0
	dt	r1
	sub	r6,r0
	bf.s	.L76
	mov.l	r0,@r2+
	mov.l	@(80,r4),r2
	mov.l	.L87,r1
	sub	r2,r1
	mov.l	r1,@(80,r15)
	mov	#21,r2
	.align 2
.L77:
	mov.l	@r3+,r1
	dt	r2
	mov.l	@r5+,r6
	mov	r3,r7
	add	#-64,r7
	add	r6,r1
	bf.s	.L77
	mov.l	r1,@(60,r7)
	mov.l	.L88,r1
	mov	r15,r8
	add	#84,r8
	mov	r15,r5
	mov	#11,r6
	jsr	@r1
	mov	r8,r4
	mov.l	@(80,r8),r1
	mov	#0,r7
	mov.l	.L92,r2
	mov	#20,r3
	mov.l	.L91,r6
	and	r1,r2
	mov.l	r2,@(80,r8)
	mov	#-21,r2
	shld	r2,r1
	mov.l	@r8,r2
	mov	r6,r4
	add	r2,r1
	mov	r8,r2
	mov.l	r1,@r8
	.align 2
.L78:
	mov	#-25,r5
	mov	r1,r0
	shld	r5,r1
	mov.l	@(4,r2),r5
	and	r4,r0
	dt	r3
	add	r5,r1
	mov.l	r1,@(4,r2)
	or	r0,r7
	mov.l	r0,@r2+
	bf.s	.L78
	and	r0,r6
	mov.l	@(80,r8),r3
	mov	#0,r0
	mov	#21,r1
	mov	r8,r2
.L80:
	dt	r1
	bf.s	.L80
	mov.l	r0,@r2+
	mov.l	.L91,r1
	or	r3,r7
	mov.l	.L92,r2
	cmp/eq	r1,r6
	movt	r1
	cmp/eq	r2,r3
	movt	r2
	tst	r7,r7
	and	r2,r1
	movt	r0
	or	r1,r0
	add	#84,r15
	add	#84,r15
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
.L93:
	.align 2
.L86:
	.long	134217724
.L87:
	.long	8388604
.L88:
	.long	___movmem
.L92:
	.long	2097151
.L91:
	.long	33554431
	.size	_w1425_probe_equal, .-_w1425_probe_equal
	.section	.rodata
	.align 2
	.type	_p521_sc_nc, @object
	.size	_p521_sc_nc, 40
_p521_sc_nc:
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
	.align 2
	.type	_p521_sc_n, @object
	.size	_p521_sc_n, 72
_p521_sc_n:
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
	.align 2
	.type	_p521_scalar_zero, @object
	.size	_p521_scalar_zero, 72
_p521_scalar_zero:
	.zero	72
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
