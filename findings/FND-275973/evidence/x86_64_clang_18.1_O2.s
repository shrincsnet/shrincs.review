// x86_64_clang_18.1_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=x86_64-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.text
	.file	"probe2.c"
	.globl	w1425_probe_seckey              # -- Begin function w1425_probe_seckey
	.p2align	4, 0x90
	.type	w1425_probe_seckey,@function
w1425_probe_seckey:                     # @w1425_probe_seckey
# %bb.0:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%rbx
	pushq	%rax
	movq	%rdi, %rbx
	movl	$0, (%rsp)
	movq	%rsp, %rdx
	callq	p521_scalar_set_b66
	cmpl	$0, (%rsp)
	setne	%bpl
	movq	(%rbx), %r11
	movq	8(%rbx), %rdi
	movq	%rdi, %rcx
	orq	%r11, %rcx
	movq	16(%rbx), %r8
	movq	24(%rbx), %rax
	movq	%r8, %rsi
	orq	%rax, %rsi
	orq	%rcx, %rsi
	movq	32(%rbx), %r9
	movq	40(%rbx), %rcx
	movq	%r9, %r14
	orq	%rcx, %r14
	movq	48(%rbx), %rdx
	orq	%rdx, %r14
	orq	%rsi, %r14
	movq	56(%rbx), %r10
	movq	64(%rbx), %rsi
	movq	%r10, %r15
	orq	%rsi, %r15
	orq	%r14, %r15
	movl	%r15d, %r14d
	shrq	$32, %r15
	orq	%r15, %r14
	sete	%r14b
	orb	%bpl, %r14b
	movzbl	%r14b, %ebp
	movl	%ebp, 4(%rsp)
	movslq	4(%rsp), %r14
	decq	%r14
	andq	%r14, %r11
	movq	%r11, (%rbx)
	andq	%r14, %rdi
	movq	%rdi, 8(%rbx)
	andq	%r14, %r8
	movq	%r8, 16(%rbx)
	andq	%r14, %rax
	movq	%rax, 24(%rbx)
	andq	%r14, %r9
	movq	%r9, 32(%rbx)
	andq	%r14, %rcx
	movq	%rcx, 40(%rbx)
	andq	%r14, %rdx
	movq	%rdx, 48(%rbx)
	andq	%r14, %r10
	movq	%r10, 56(%rbx)
	andq	%rsi, %r14
	movq	%r14, 64(%rbx)
	addq	$8, %rsp
	popq	%rbx
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end0:
	.size	w1425_probe_seckey, .Lfunc_end0-w1425_probe_seckey
                                        # -- End function
	.globl	w1425_probe_sz                  # -- Begin function w1425_probe_sz
	.p2align	4, 0x90
	.type	w1425_probe_sz,@function
w1425_probe_sz:                         # @w1425_probe_sz
# %bb.0:
	movdqu	(%rdi), %xmm0
	movdqu	16(%rdi), %xmm1
	movdqu	32(%rdi), %xmm2
	por	%xmm0, %xmm2
	movdqu	48(%rdi), %xmm0
	por	%xmm1, %xmm0
	por	%xmm2, %xmm0
	pshufd	$238, %xmm0, %xmm1              # xmm1 = xmm0[2,3,2,3]
	por	%xmm0, %xmm1
	movq	%xmm1, %rax
	orq	64(%rdi), %rax
	movl	%eax, %ecx
	movq	%rax, %rdx
	shrq	$32, %rdx
	xorl	%eax, %eax
	orq	%rdx, %rcx
	sete	%al
	retq
.Lfunc_end1:
	.size	w1425_probe_sz, .Lfunc_end1-w1425_probe_sz
                                        # -- End function
	.globl	w1425_probe_cmov                # -- Begin function w1425_probe_cmov
	.p2align	4, 0x90
	.type	w1425_probe_cmov,@function
w1425_probe_cmov:                       # @w1425_probe_cmov
# %bb.0:
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %rax
	leaq	-1(%rax), %rcx
	negq	%rax
	movq	(%rdi), %rdx
	andq	%rcx, %rdx
	movq	(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, (%rdi)
	movq	8(%rdi), %rdx
	andq	%rcx, %rdx
	movq	8(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 8(%rdi)
	movq	16(%rdi), %rdx
	andq	%rcx, %rdx
	movq	16(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 16(%rdi)
	movq	24(%rdi), %rdx
	andq	%rcx, %rdx
	movq	24(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 24(%rdi)
	movq	32(%rdi), %rdx
	andq	%rcx, %rdx
	movq	32(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 32(%rdi)
	movq	40(%rdi), %rdx
	andq	%rcx, %rdx
	movq	40(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 40(%rdi)
	movq	48(%rdi), %rdx
	andq	%rcx, %rdx
	movq	48(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 48(%rdi)
	movq	56(%rdi), %rdx
	andq	%rcx, %rdx
	movq	56(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 56(%rdi)
	andq	64(%rdi), %rcx
	andq	64(%rsi), %rax
	orq	%rcx, %rax
	movq	%rax, 64(%rdi)
	retq
.Lfunc_end2:
	.size	w1425_probe_cmov, .Lfunc_end2-w1425_probe_cmov
                                        # -- End function
	.globl	w1425_probe_setb66              # -- Begin function w1425_probe_setb66
	.p2align	4, 0x90
	.type	w1425_probe_setb66,@function
w1425_probe_setb66:                     # @w1425_probe_setb66
# %bb.0:
	jmp	p521_scalar_set_b66             # TAILCALL
.Lfunc_end3:
	.size	w1425_probe_setb66, .Lfunc_end3-w1425_probe_setb66
                                        # -- End function
	.p2align	4, 0x90                         # -- Begin function p521_scalar_set_b66
	.type	p521_scalar_set_b66,@function
p521_scalar_set_b66:                    # @p521_scalar_set_b66
# %bb.0:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$264, %rsp                      # imm = 0x108
	movq	%rdi, 184(%rsp)                 # 8-byte Spill
	xorl	%eax, %eax
	.p2align	4, 0x90
.LBB4_1:                                # =>This Inner Loop Header: Depth=1
	movq	%rax, %rcx
	xorq	$56, %rcx
	movq	2(%rsi,%rcx), %rcx
	bswapq	%rcx
	movq	%rcx, 192(%rsp,%rax)
	addq	$8, %rax
	cmpq	$64, %rax
	jne	.LBB4_1
# %bb.2:
	movabsq	$9208736750959699409, %r10      # imm = 0x7FCC0148F709A5D1
	movabsq	$9208736750959699408, %r11      # imm = 0x7FCC0148F709A5D0
	movabsq	$5874531763869423212, %r9       # imm = 0x51868783BF2F966C
	movabsq	$5874531763869423211, %r8       # imm = 0x51868783BF2F966B
	movabsq	$4302566813442262959, %rbx      # imm = 0x3BB5C9B8899C47AF
	movabsq	$4302566813442262958, %r14      # imm = 0x3BB5C9B8899C47AE
	movabsq	$-4940528924288850935, %r15     # imm = 0xBB6FB71E91386409
	movzbl	(%rsi), %eax
	movl	%eax, %edi
	shll	$8, %edi
	movzbl	1(%rsi), %ecx
	orq	%rdi, %rcx
	movq	%rcx, 256(%rsp)
	testq	%rdx, %rdx
	je	.LBB4_4
# %bb.3:
	cmpq	%r15, 192(%rsp)
	movq	%r14, %rdi
	cmovbq	%rbx, %rdi
	cmpq	200(%rsp), %rdi
	movq	%r11, %rdi
	cmovaq	%r10, %rdi
	cmpq	208(%rsp), %rdi
	movq	%r8, %rdi
	cmovaq	%r9, %rdi
	xorl	%r8d, %r8d
	cmpq	216(%rsp), %rdi
	movq	232(%rsp), %rdi
	seta	%r8b
	orq	$-6, %r8
	cmpq	224(%rsp), %r8
	seta	%r8b
	andq	240(%rsp), %rdi
	andq	248(%rsp), %rdi
	cmpq	$-1, %rdi
	setne	%dil
	orb	%r8b, %dil
	movzbl	%dil, %edi
	addq	$511, %rdi                      # imm = 0x1FF
	xorl	%r8d, %r8d
	cmpq	%rdi, %rcx
	sbbq	%r8, %r8
	setae	%cl
	cmpb	$2, %al
	setae	%al
	orb	%cl, %al
	movzbl	%al, %eax
	movl	%eax, (%rdx)
.LBB4_4:
	xorl	%eax, %eax
	.p2align	4, 0x90
.LBB4_5:                                # =>This Inner Loop Header: Depth=1
	movq	%rax, %rcx
	xorq	$56, %rcx
	movq	2(%rsi,%rcx), %rcx
	bswapq	%rcx
	movq	%rcx, 32(%rsp,%rax)
	addq	$8, %rax
	cmpq	$64, %rax
	jne	.LBB4_5
# %bb.6:
	movzbl	(%rsi), %r14d
	movzbl	1(%rsi), %eax
	movl	%r14d, %r10d
	shrl	%r10d
	andl	$1, %r14d
	shll	$8, %r14d
	orq	%rax, %r14
	movabsq	$4940528924288850935, %rcx      # imm = 0x449048E16EC79BF7
	movq	%r10, %rax
	mulq	%rcx
	movq	%rcx, %r9
	movq	%rax, %rsi
	movq	%rdx, %r8
	movabsq	$-4302566813442262959, %rcx     # imm = 0xC44A36477663B851
	movq	%r10, %rax
	mulq	%rcx
	movq	%rax, %r12
	xorl	%ecx, %ecx
	addq	40(%rsp), %r12
	setb	%cl
	addq	32(%rsp), %rsi
	movq	%rsi, %r11
	adcq	%r8, %r12
	adcq	%rdx, %rcx
	movabsq	$-9208736750959699409, %rdx     # imm = 0x8033FEB708F65A2F
	movq	%r10, %rax
	mulq	%rdx
	xorl	%esi, %esi
	addq	48(%rsp), %rax
	setb	%sil
	addq	%rcx, %rax
	movq	%rax, %rbx
	adcq	%rdx, %rsi
	movabsq	$-5874531763869423212, %rcx     # imm = 0xAE79787C40D06994
	movq	%r10, %rax
	mulq	%rcx
	xorl	%edi, %edi
	addq	56(%rsp), %rax
	setb	%dil
	addq	%rsi, %rax
	movq	%rax, %rsi
	movq	%rax, 16(%rsp)                  # 8-byte Spill
	adcq	%rdx, %rdi
	movl	$5, %ecx
	movq	%r10, %rax
	mulq	%rcx
	movq	%rax, %r13
	addq	64(%rsp), %r13
	adcq	$0, %rdx
	addq	%rdi, %r13
	adcq	72(%rsp), %rdx
	movq	%rdx, 136(%rsp)                 # 8-byte Spill
	movq	80(%rsp), %rax
	adcq	$0, %rax
	movq	%rax, %rbp
	movq	88(%rsp), %rax
	adcq	$0, %rax
	movq	%rax, 24(%rsp)                  # 8-byte Spill
	setb	11(%rsp)                        # 1-byte Folded Spill
	movq	%r14, %rax
	adcq	$0, %rax
	movq	%rax, 152(%rsp)                 # 8-byte Spill
	xorl	%eax, %eax
	movq	%rax, 160(%rsp)                 # 8-byte Spill
	movq	%r11, %rcx
	movq	%r11, 120(%rsp)                 # 8-byte Spill
	addq	%r11, %r9
	movq	%r9, 176(%rsp)                  # 8-byte Spill
	movl	$0, %r10d
	adcq	$-1, %r10
	sarq	$63, %r10
	movq	%r10, %rax
	addq	%r12, %rax
	adcq	$0, %r10
	movabsq	$-4302566813442262958, %r8      # imm = 0xC44A36477663B852
	addq	%rax, %r8
	movq	%r8, 168(%rsp)                  # 8-byte Spill
	adcq	$-1, %r10
	sarq	$63, %r10
	movq	%r10, %rax
	addq	%rbx, %rax
	movq	%rbx, %r9
	adcq	$0, %r10
	movabsq	$-9208736750959699408, %r8      # imm = 0x8033FEB708F65A30
	addq	%rax, %r8
	movq	%r8, 144(%rsp)                  # 8-byte Spill
	adcq	$-1, %r10
	sarq	$63, %r10
	movq	%r10, %rax
	addq	%rsi, %rax
	adcq	$0, %r10
	movabsq	$-5874531763869423211, %rsi     # imm = 0xAE79787C40D06995
	addq	%rax, %rsi
	movq	%rsi, 128(%rsp)                 # 8-byte Spill
	adcq	$-1, %r10
	sarq	$63, %r10
	movq	%r10, %r15
	addq	%r13, %r15
	adcq	$0, %r10
	addq	$6, %r15
	adcq	$-1, %r10
	sarq	$63, %r10
	movq	%rdx, %r11
	addq	%r10, %r11
	adcq	$0, %r10
	addq	$1, %r11
	adcq	$-1, %r10
	sarq	$63, %r10
	movq	%rbp, %rsi
	movq	%rbp, 104(%rsp)                 # 8-byte Spill
	movq	%rbp, %rbx
	addq	%r10, %rbx
	adcq	$0, %r10
	addq	$1, %rbx
	adcq	$-1, %r10
	sarq	$63, %r10
	movq	24(%rsp), %rdx                  # 8-byte Reload
	movq	%rdx, %rbp
	addq	%r10, %rbp
	adcq	$0, %r10
	addq	$1, %rbp
	adcq	$-1, %r10
	sarq	$63, %r10
	addb	$255, 11(%rsp)                  # 1-byte Folded Spill
	adcq	%r14, %r10
	movabsq	$-4940528924288850935, %rax     # imm = 0xBB6FB71E91386409
	cmpq	%rax, %rcx
	movabsq	$4302566813442262959, %rax      # imm = 0x3BB5C9B8899C47AF
	movabsq	$4302566813442262958, %rcx      # imm = 0x3BB5C9B8899C47AE
	cmovbq	%rax, %rcx
	cmpq	%r12, %rcx
	movabsq	$9208736750959699409, %rax      # imm = 0x7FCC0148F709A5D1
	movabsq	$9208736750959699408, %rcx      # imm = 0x7FCC0148F709A5D0
	cmovaq	%rax, %rcx
	movq	%r9, %r8
	movq	%r9, 112(%rsp)                  # 8-byte Spill
	cmpq	%r9, %rcx
	movabsq	$5874531763869423211, %rcx      # imm = 0x51868783BF2F966B
	movabsq	$5874531763869423212, %rax      # imm = 0x51868783BF2F966C
	cmovaq	%rax, %rcx
	xorl	%eax, %eax
	movq	16(%rsp), %rdi                  # 8-byte Reload
	cmpq	%rdi, %rcx
	seta	%al
	orq	$-6, %rax
	cmpq	%r13, %rax
	seta	%al
	movq	136(%rsp), %r9                  # 8-byte Reload
	movq	%r9, %r14
	andq	%rsi, %r14
	movq	%rdx, %rsi
	andq	%rdx, %r14
	cmpq	$-1, %r14
	setne	%r14b
	orb	%al, %r14b
	movzbl	%r14b, %eax
	addq	$511, %rax                      # imm = 0x1FF
	movq	152(%rsp), %rdx                 # 8-byte Reload
	cmpq	%rax, %rdx
	movq	160(%rsp), %rax                 # 8-byte Reload
	sbbq	%rax, %rax
	movq	120(%rsp), %rcx                 # 8-byte Reload
	movq	%rcx, 32(%rsp)
	movq	%r12, 40(%rsp)
	movq	%r8, 48(%rsp)
	movq	%rdi, 56(%rsp)
	movq	%r13, 64(%rsp)
	movq	%r9, %rdi
	movq	%r9, 72(%rsp)
	movq	104(%rsp), %r8                  # 8-byte Reload
	movq	%r8, 80(%rsp)
	movq	%rsi, 88(%rsp)
	movq	%rdx, 96(%rsp)
	movq	%rdx, %r9
	setae	%al
	movzbl	%al, %eax
	movl	%eax, 12(%rsp)
	movslq	12(%rsp), %r14
	movq	%r14, %rax
	negq	%rax
	decq	%r14
	andq	%r14, %rcx
	movq	%rcx, %rdx
	movq	176(%rsp), %rcx                 # 8-byte Reload
	andq	%rax, %rcx
	orq	%rdx, %rcx
	movq	%rcx, %rdx
	movq	184(%rsp), %rcx                 # 8-byte Reload
	movq	%rdx, (%rcx)
	andq	%r14, %r12
	movq	168(%rsp), %rsi                 # 8-byte Reload
	andq	%rax, %rsi
	orq	%r12, %rsi
	movq	%rsi, 8(%rcx)
	movq	112(%rsp), %rdx                 # 8-byte Reload
	andq	%r14, %rdx
	movq	144(%rsp), %rsi                 # 8-byte Reload
	andq	%rax, %rsi
	orq	%rdx, %rsi
	movq	%rsi, 16(%rcx)
	movq	16(%rsp), %rdx                  # 8-byte Reload
	andq	%r14, %rdx
	movq	128(%rsp), %rsi                 # 8-byte Reload
	andq	%rax, %rsi
	orq	%rdx, %rsi
	movq	%rsi, 24(%rcx)
	andq	%r14, %r13
	andq	%rax, %r15
	orq	%r13, %r15
	movq	%r15, 32(%rcx)
	movq	%rdi, %rdx
	andq	%r14, %rdx
	andq	%rax, %r11
	orq	%rdx, %r11
	movq	%r11, 40(%rcx)
	movq	%r8, %rdx
	andq	%r14, %rdx
	andq	%rax, %rbx
	orq	%rdx, %rbx
	movq	%rbx, 48(%rcx)
	movq	24(%rsp), %rdx                  # 8-byte Reload
	andq	%r14, %rdx
	andq	%rax, %rbp
	orq	%rdx, %rbp
	movq	%rbp, 56(%rcx)
	andl	%r9d, %r14d
	addq	$-511, %r10                     # imm = 0xFE01
	andq	%rax, %r10
	orq	%r14, %r10
	movq	%r10, 64(%rcx)
	leaq	32(%rsp), %rbx
	movl	$72, %edx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	callq	memset@PLT
	#APP
	#NO_APP
	leaq	192(%rsp), %rbx
	movl	$72, %edx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	callq	memset@PLT
	#APP
	#NO_APP
	addq	$264, %rsp                      # imm = 0x108
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end4:
	.size	p521_scalar_set_b66, .Lfunc_end4-p521_scalar_set_b66
                                        # -- End function
	.globl	w1425_probe_add                 # -- Begin function w1425_probe_add
	.p2align	4, 0x90
	.type	w1425_probe_add,@function
w1425_probe_add:                        # @w1425_probe_add
# %bb.0:
	pushq	%rbp
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbx
	subq	$88, %rsp
	movq	(%rdx), %r13
	addq	(%rsi), %r13
	movq	%r13, 16(%rsp)
	movq	8(%rsi), %r12
	adcq	$0, %r12
	setb	%al
	movzbl	%al, %r11d
	addq	8(%rdx), %r12
	movq	%r12, 24(%rsp)
	adcq	16(%rsi), %r11
	setb	%al
	movzbl	%al, %r10d
	addq	16(%rdx), %r11
	movq	%r11, 32(%rsp)
	adcq	24(%rsi), %r10
	setb	%al
	movzbl	%al, %r9d
	addq	24(%rdx), %r10
	movq	%r10, 40(%rsp)
	adcq	32(%rsi), %r9
	setb	%al
	movzbl	%al, %r8d
	addq	32(%rdx), %r9
	movq	%r9, 48(%rsp)
	adcq	40(%rsi), %r8
	setb	%al
	movzbl	%al, %ecx
	addq	40(%rdx), %r8
	movq	%r8, 56(%rsp)
	adcq	48(%rsi), %rcx
	setb	%al
	movzbl	%al, %eax
	addq	48(%rdx), %rcx
	movq	%rcx, 64(%rsp)
	adcq	56(%rsi), %rax
	setb	%bl
	movq	56(%rdx), %r14
	leaq	(%rax,%r14), %r15
	movq	%r15, 72(%rsp)
	movq	64(%rdx), %r15
	addq	64(%rsi), %r15
	addq	%r14, %rax
	movzbl	%bl, %edx
	adcq	%r15, %rdx
	movq	%rdx, 80(%rsp)
	xorl	%esi, %esi
	movabsq	$-4940528924288850935, %rbx     # imm = 0xBB6FB71E91386409
	cmpq	%rbx, %r13
	movabsq	$4302566813442262958, %rbx      # imm = 0x3BB5C9B8899C47AE
	adcq	$0, %rbx
	cmpq	%rbx, %r12
	movabsq	$9208736750959699408, %rbx      # imm = 0x7FCC0148F709A5D0
	adcq	$0, %rbx
	cmpq	%rbx, %r11
	movabsq	$5874531763869423211, %rbx      # imm = 0x51868783BF2F966B
	adcq	$0, %rbx
	cmpq	%rbx, %r10
	movl	$0, %ebx
	sbbq	%rbx, %rbx
	setb	%bl
	movzbl	%bl, %ebx
	orq	$-6, %rbx
	cmpq	%r9, %rbx
	seta	%bl
	movq	%r8, %r14
	andq	%rcx, %r14
	andq	%rax, %r14
	cmpq	$-1, %r14
	setne	%bpl
	orb	%bl, %bpl
	movzbl	%bpl, %ebx
	addq	$511, %rbx                      # imm = 0x1FF
	cmpq	%rbx, %rdx
	movl	$0, %ebx
	sbbq	%rbx, %rbx
	setae	%bl
	movzbl	%bl, %ebx
	movl	%ebx, 12(%rsp)
	movslq	12(%rsp), %r14
	movq	%r14, %r15
	negq	%r15
	decq	%r14
	movabsq	$4940528924288850935, %rbp      # imm = 0x449048E16EC79BF7
	addq	%r13, %rbp
	adcq	$-1, %rsi
	sarq	$63, %rsi
	andq	%r14, %r13
	andq	%r15, %rbp
	orq	%r13, %rbp
	movq	%rbp, (%rdi)
	movq	%rsi, %r13
	addq	%r12, %r13
	adcq	$0, %rsi
	movabsq	$-4302566813442262958, %rbp     # imm = 0xC44A36477663B852
	addq	%r13, %rbp
	adcq	$-1, %rsi
	sarq	$63, %rsi
	andq	%r14, %r12
	andq	%r15, %rbp
	orq	%r12, %rbp
	movq	%rbp, 8(%rdi)
	movq	%r14, %r12
	andq	%r11, %r12
	addq	%rsi, %r11
	adcq	$0, %rsi
	movabsq	$-9208736750959699408, %r13     # imm = 0x8033FEB708F65A30
	addq	%r11, %r13
	adcq	$-1, %rsi
	sarq	$63, %rsi
	andq	%r15, %r13
	orq	%r12, %r13
	movq	%r13, 16(%rdi)
	movq	%r14, %r11
	andq	%r10, %r11
	addq	%rsi, %r10
	adcq	$0, %rsi
	movabsq	$-5874531763869423211, %r12     # imm = 0xAE79787C40D06995
	addq	%r10, %r12
	adcq	$-1, %rsi
	sarq	$63, %rsi
	andq	%r15, %r12
	orq	%r11, %r12
	movq	%r12, 24(%rdi)
	movq	%r14, %r10
	andq	%r9, %r10
	addq	%rsi, %r9
	adcq	$0, %rsi
	addq	$6, %r9
	adcq	$-1, %rsi
	sarq	$63, %rsi
	andq	%r15, %r9
	orq	%r10, %r9
	movq	%r9, 32(%rdi)
	movq	%r14, %r9
	andq	%r8, %r9
	addq	%rsi, %r8
	adcq	$0, %rsi
	addq	$1, %r8
	adcq	$-1, %rsi
	sarq	$63, %rsi
	andq	%r15, %r8
	orq	%r9, %r8
	movq	%r8, 40(%rdi)
	movq	%r14, %r8
	andq	%rcx, %r8
	addq	%rsi, %rcx
	adcq	$0, %rsi
	addq	$1, %rcx
	adcq	$-1, %rsi
	sarq	$63, %rsi
	andq	%r15, %rcx
	orq	%r8, %rcx
	movq	%rcx, 48(%rdi)
	movq	%r14, %rcx
	andq	%rax, %rcx
	addq	%rsi, %rax
	adcq	$0, %rsi
	addq	$1, %rax
	adcq	$-1, %rsi
	sarq	$63, %rsi
	andq	%r15, %rax
	orq	%rcx, %rax
	movq	%rax, 56(%rdi)
	leaq	(%rdx,%rsi), %rax
	addq	$-511, %rax                     # imm = 0xFE01
	andq	%rdx, %r14
	andq	%r15, %rax
	orq	%r14, %rax
	movq	%rax, 64(%rdi)
	leaq	16(%rsp), %r14
	movl	$72, %edx
	movq	%r14, %rdi
	xorl	%esi, %esi
	callq	memset@PLT
	#APP
	#NO_APP
	movl	%ebx, %eax
	addq	$88, %rsp
	popq	%rbx
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	popq	%rbp
	retq
.Lfunc_end5:
	.size	w1425_probe_add, .Lfunc_end5-w1425_probe_add
                                        # -- End function
	.globl	w1425_probe_equal               # -- Begin function w1425_probe_equal
	.p2align	4, 0x90
	.type	w1425_probe_equal,@function
w1425_probe_equal:                      # @w1425_probe_equal
# %bb.0:
	pushq	%r15
	pushq	%r14
	pushq	%r12
	pushq	%rbx
	movq	(%rsi), %r12
	movq	8(%rsi), %rax
	movq	16(%rsi), %r15
	movq	24(%rsi), %rbx
	movq	32(%rsi), %r11
	movq	40(%rsi), %r9
	movq	48(%rsi), %r8
	movq	64(%rsi), %rcx
	subq	64(%rdi), %rcx
	movq	56(%rsi), %rsi
	movabsq	$576460752303423484, %rdx       # imm = 0x7FFFFFFFFFFFFFC
	addq	%rcx, %rdx
	movq	%rdx, %r14
	shrq	$57, %r14
	movabsq	$144115188075855871, %rcx       # imm = 0x1FFFFFFFFFFFFFF
	subq	(%rdi), %r12
	andq	%rcx, %rdx
	movabsq	$1152921504606846972, %r10      # imm = 0xFFFFFFFFFFFFFFC
	addq	%r10, %r12
	addq	%r14, %r12
	movq	%r12, %r14
	shrq	$58, %r14
	subq	8(%rdi), %rax
	addq	%r10, %rax
	addq	%r14, %rax
	movq	%rax, %r14
	shrq	$58, %r14
	subq	16(%rdi), %r15
	addq	%r10, %r15
	addq	%r14, %r15
	movq	%rax, %r14
	orq	%r12, %r14
	orq	%r15, %r14
	andq	%r12, %rax
	andq	%r15, %rax
	subq	24(%rdi), %rbx
	shrq	$58, %r15
	addq	%r10, %rbx
	addq	%r15, %rbx
	orq	%rbx, %r14
	andq	%rbx, %rax
	subq	32(%rdi), %r11
	shrq	$58, %rbx
	addq	%r10, %r11
	addq	%rbx, %r11
	orq	%r11, %r14
	andq	%r11, %rax
	subq	40(%rdi), %r9
	shrq	$58, %r11
	addq	%r10, %r9
	addq	%r11, %r9
	orq	%r9, %r14
	andq	%r9, %rax
	subq	48(%rdi), %r8
	shrq	$58, %r9
	addq	%r10, %r8
	addq	%r9, %r8
	orq	%r8, %r14
	andq	%r8, %rax
	subq	56(%rdi), %rsi
	shrq	$58, %r8
	addq	%r10, %rsi
	addq	%r8, %rsi
	orq	%rsi, %r14
	andq	%rsi, %rax
	shrq	$58, %rsi
	addq	%rdx, %rsi
	movabsq	$288230376151711743, %rdx       # imm = 0x3FFFFFFFFFFFFFF
	andq	%rdx, %r14
	notq	%rax
	orq	%rsi, %r14
	sete	%dil
	andq	%rdx, %rax
	xorq	%rcx, %rsi
	orq	%rax, %rsi
	sete	%al
	orb	%dil, %al
	movzbl	%al, %eax
	popq	%rbx
	popq	%r12
	popq	%r14
	popq	%r15
	retq
.Lfunc_end6:
	.size	w1425_probe_equal, .Lfunc_end6-w1425_probe_equal
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
