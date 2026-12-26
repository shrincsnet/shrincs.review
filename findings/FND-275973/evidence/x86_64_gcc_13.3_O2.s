// x86_64_gcc_13.3_O2
// compiler: gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
// cmd: gcc-13 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.file	"probe2.c"
	.text
	.p2align 4
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
.LFB146:
	.cfi_startproc
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %r9
	movq	%rsi, %r8
	xorl	%ebx, %ebx
	leaq	p521_sc_n(%rip), %r10
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %rcx
	xorl	%edx, %edx
	movq	%rcx, %r11
	subq	$1, %rcx
	negq	%r11
	.p2align 4,,10
	.p2align 3
.L2:
	movq	(%r8,%rdx), %rax
	xorl	%edi, %edi
	movq	%rax, %rsi
	subq	%rbx, %rsi
	sbbq	$0, %rdi
	subq	(%r10,%rdx), %rsi
	sbbq	$0, %rdi
	andq	%rcx, %rax
	andq	%r11, %rsi
	orq	%rsi, %rax
	movq	%rdi, %rbx
	movq	%rax, (%r9,%rdx)
	addq	$8, %rdx
	shrq	$63, %rbx
	cmpq	$72, %rdx
	jne	.L2
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE146:
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.p2align 4
	.type	p521_scalar_set_b66, @function
p521_scalar_set_b66:
.LFB153:
	.cfi_startproc
	pushq	%r14
	.cfi_def_cfa_offset 16
	.cfi_offset 14, -16
	movq	%rdx, %r8
	leaq	58(%rsi), %rdx
	movq	%rdi, %r14
	pushq	%r13
	.cfi_def_cfa_offset 24
	.cfi_offset 13, -24
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	pushq	%r12
	.cfi_def_cfa_offset 32
	.cfi_offset 12, -32
	pushq	%rbp
	.cfi_def_cfa_offset 40
	.cfi_offset 6, -40
	pushq	%rbx
	.cfi_def_cfa_offset 48
	.cfi_offset 3, -48
	subq	$160, %rsp
	.cfi_def_cfa_offset 208
	movq	%fs:40, %rax
	movq	%rax, 152(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rbp
	leaq	64(%rsp), %r9
	movq	%rbp, %rax
	.p2align 4,,10
	.p2align 3
.L7:
	movq	(%rsi), %rcx
	addq	$8, %rax
	subq	$8, %rsi
	bswap	%rcx
	movq	%rcx, -8(%rax)
	cmpq	%r9, %rax
	jne	.L7
	movzwl	(%rdi), %esi
	xorl	%eax, %eax
	xorl	%r9d, %r9d
	leaq	p521_sc_n(%rip), %r11
	rolw	$8, %si
	movzwl	%si, %esi
	movq	%rsi, 64(%rsp)
	movq	%rsi, %r12
	shrq	$9, %r12
	.p2align 4,,10
	.p2align 3
.L8:
	movq	0(%rbp,%rax), %rcx
	xorl	%ebx, %ebx
	subq	%r9, %rcx
	sbbq	$0, %rbx
	cmpq	(%r11,%rax), %rcx
	sbbq	$0, %rbx
	addq	$8, %rax
	movq	%rbx, %r9
	shrq	$63, %r9
	cmpq	$72, %rax
	jne	.L8
	testq	%r8, %r8
	je	.L9
	xorl	%eax, %eax
	testq	%r12, %r12
	setne	%al
	xorl	$1, %r9d
	orl	%r9d, %eax
	movl	%eax, (%r8)
	movzwl	(%rdi), %esi
	rolw	$8, %si
	movzwl	%si, %esi
	movq	%rsi, %r12
	shrq	$9, %r12
.L9:
	leaq	80(%rsp), %rbx
	leaq	144(%rsp), %rdi
	movq	%rbx, %r10
	movq	%rbx, %rax
	.p2align 4,,10
	.p2align 3
.L10:
	movq	(%rdx), %rcx
	addq	$8, %rax
	subq	$8, %rdx
	bswap	%rcx
	movq	%rcx, -8(%rax)
	cmpq	%rdi, %rax
	jne	.L10
	andl	$511, %esi
	leaq	p521_sc_nc(%rip), %r9
	movq	%rbx, %r8
	xorl	%ecx, %ecx
	movq	%rsi, 144(%rsp)
	leaq	40(%r9), %r13
	.p2align 4,,10
	.p2align 3
.L11:
	movq	%r12, %rax
	mulq	(%r9)
	xorl	%edi, %edi
	movq	%rax, %rsi
	addq	(%r8), %rsi
	adcq	$0, %rdi
	addq	%rcx, %rsi
	movq	%rdx, %rcx
	adcq	$0, %rdi
	addq	$8, %r9
	movq	%rsi, (%r8)
	addq	$8, %r8
	addq	%rdi, %rcx
	cmpq	%r13, %r9
	jne	.L11
	leaq	32(%rbx), %r8
.L12:
	movq	40(%r10), %rax
	movq	%rcx, %rsi
	xorl	%edi, %edi
	leaq	(%rax,%rcx), %rdx
	addq	%rax, %rsi
	adcq	$0, %rdi
	movq	%rdx, 40(%r10)
	addq	$8, %r10
	movq	%rdi, %rcx
	cmpq	%r10, %r8
	jne	.L12
	xorl	%ecx, %ecx
	xorl	%esi, %esi
	.p2align 4,,10
	.p2align 3
.L13:
	movq	(%rbx,%rcx), %rax
	xorl	%edx, %edx
	subq	%rsi, %rax
	sbbq	$0, %rdx
	cmpq	(%r11,%rcx), %rax
	sbbq	$0, %rdx
	addq	$8, %rcx
	movq	%rdx, %rsi
	shrq	$63, %rsi
	cmpq	$72, %rcx
	jne	.L13
	movl	%esi, %edx
	pxor	%xmm0, %xmm0
	movq	%rbx, %rsi
	movq	%r14, %rdi
	xorl	$1, %edx
	call	p521_sc_csub_n
	movaps	%xmm0, 80(%rsp)
	movq	$0, 144(%rsp)
	movaps	%xmm0, 96(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 128(%rsp)
	movq	$0, 64(%rsp)
	movaps	%xmm0, (%rsp)
	movaps	%xmm0, 16(%rsp)
	movaps	%xmm0, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movq	152(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L25
	addq	$160, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 48
	popq	%rbx
	.cfi_def_cfa_offset 40
	popq	%rbp
	.cfi_def_cfa_offset 32
	popq	%r12
	.cfi_def_cfa_offset 24
	popq	%r13
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	ret
.L25:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE153:
	.size	p521_scalar_set_b66, .-p521_scalar_set_b66
	.p2align 4
	.globl	w1425_probe_seckey
	.type	w1425_probe_seckey, @function
w1425_probe_seckey:
.LFB185:
	.cfi_startproc
	endbr64
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rbx
	subq	$16, %rsp
	.cfi_def_cfa_offset 32
	movq	%fs:40, %rax
	movq	%rax, 8(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rdx
	movl	$0, (%rsp)
	call	p521_scalar_set_b66
	movl	(%rsp), %eax
	movq	%rbx, %rdx
	leaq	72(%rbx), %rcx
	testl	%eax, %eax
	sete	%sil
	xorl	%eax, %eax
.L27:
	orq	(%rdx), %rax
	addq	$24, %rdx
	orq	-16(%rdx), %rax
	orq	-8(%rdx), %rax
	cmpq	%rdx, %rcx
	jne	.L27
	movq	%rax, %rdx
	leaq	p521_scalar_zero(%rip), %rdi
	shrq	$32, %rdx
	orl	%eax, %edx
	setne	%al
	andl	%esi, %eax
	xorl	$1, %eax
	movzbl	%al, %eax
	movl	%eax, 4(%rsp)
	movslq	4(%rsp), %rsi
	xorl	%eax, %eax
	leaq	-1(%rsi), %r8
	negq	%rsi
	.p2align 4,,10
	.p2align 3
.L28:
	movq	(%rbx,%rax), %rdx
	movq	(%rdi,%rax), %rcx
	andq	%r8, %rdx
	andq	%rsi, %rcx
	orq	%rcx, %rdx
	movq	%rdx, (%rbx,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L28
	movq	8(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L35
	addq	$16, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 16
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
.L35:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE185:
	.size	w1425_probe_seckey, .-w1425_probe_seckey
	.p2align 4
	.globl	w1425_probe_sz
	.type	w1425_probe_sz, @function
w1425_probe_sz:
.LFB186:
	.cfi_startproc
	endbr64
	leaq	72(%rdi), %rdx
	xorl	%eax, %eax
.L37:
	orq	(%rdi), %rax
	addq	$24, %rdi
	orq	-16(%rdi), %rax
	orq	-8(%rdi), %rax
	cmpq	%rdi, %rdx
	jne	.L37
	movq	%rax, %rdx
	shrq	$32, %rdx
	orl	%eax, %edx
	sete	%al
	movzbl	%al, %eax
	ret
	.cfi_endproc
.LFE186:
	.size	w1425_probe_sz, .-w1425_probe_sz
	.p2align 4
	.globl	w1425_probe_cmov
	.type	w1425_probe_cmov, @function
w1425_probe_cmov:
.LFB187:
	.cfi_startproc
	endbr64
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %r8
	xorl	%eax, %eax
	leaq	-1(%r8), %r9
	negq	%r8
	.p2align 4,,10
	.p2align 3
.L42:
	movq	(%rdi,%rax), %rdx
	movq	(%rsi,%rax), %rcx
	andq	%r9, %rdx
	andq	%r8, %rcx
	orq	%rcx, %rdx
	movq	%rdx, (%rdi,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L42
	ret
	.cfi_endproc
.LFE187:
	.size	w1425_probe_cmov, .-w1425_probe_cmov
	.p2align 4
	.globl	w1425_probe_setb66
	.type	w1425_probe_setb66, @function
w1425_probe_setb66:
.LFB188:
	.cfi_startproc
	endbr64
	jmp	p521_scalar_set_b66
	.cfi_endproc
.LFE188:
	.size	w1425_probe_setb66, .-w1425_probe_setb66
	.p2align 4
	.globl	w1425_probe_add
	.type	w1425_probe_add, @function
w1425_probe_add:
.LFB189:
	.cfi_startproc
	endbr64
	pushq	%rbp
	.cfi_def_cfa_offset 16
	.cfi_offset 6, -16
	movq	%rdx, %r9
	xorl	%ecx, %ecx
	xorl	%r8d, %r8d
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset 3, -24
	subq	$88, %rsp
	.cfi_def_cfa_offset 112
	movq	%fs:40, %rax
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rbx
	.p2align 4,,10
	.p2align 3
.L46:
	movq	(%r9,%rcx), %rax
	xorl	%edx, %edx
	addq	(%rsi,%rcx), %rax
	adcq	$0, %rdx
	addq	%r8, %rax
	adcq	$0, %rdx
	movq	%rax, (%rbx,%rcx)
	addq	$8, %rcx
	movq	%rdx, %r8
	cmpq	$72, %rcx
	jne	.L46
	xorl	%ecx, %ecx
	xorl	%esi, %esi
	leaq	p521_sc_n(%rip), %r8
	.p2align 4,,10
	.p2align 3
.L47:
	movq	(%rbx,%rcx), %rax
	xorl	%edx, %edx
	subq	%rsi, %rax
	sbbq	$0, %rdx
	cmpq	(%r8,%rcx), %rax
	sbbq	$0, %rdx
	addq	$8, %rcx
	movq	%rdx, %rsi
	shrq	$63, %rsi
	cmpq	$72, %rcx
	jne	.L47
	movl	%esi, %ebp
	pxor	%xmm0, %xmm0
	movq	%rbx, %rsi
	xorl	$1, %ebp
	movl	%ebp, %edx
	call	p521_sc_csub_n
	movaps	%xmm0, (%rsp)
	movq	$0, 64(%rsp)
	movaps	%xmm0, 16(%rsp)
	movaps	%xmm0, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movq	72(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L52
	addq	$88, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 24
	movl	%ebp, %eax
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%rbp
	.cfi_def_cfa_offset 8
	ret
.L52:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE189:
	.size	w1425_probe_add, .-w1425_probe_add
	.p2align 4
	.globl	w1425_probe_equal
	.type	w1425_probe_equal, @function
w1425_probe_equal:
.LFB190:
	.cfi_startproc
	endbr64
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	xorl	%edx, %edx
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	subq	$80, %rsp
	.cfi_def_cfa_offset 112
	movdqa	.LC0(%rip), %xmm1
	movq	%fs:40, %rax
	movq	%rax, 72(%rsp)
	xorl	%eax, %eax
	movq	%rsp, %rax
.L54:
	movdqu	(%rdi,%rdx), %xmm2
	movdqa	%xmm1, %xmm0
	psubq	%xmm2, %xmm0
	movaps	%xmm0, (%rax,%rdx)
	addq	$16, %rdx
	cmpq	$64, %rdx
	jne	.L54
	movabsq	$576460752303423484, %rdx
	subq	64(%rdi), %rdx
	leaq	72(%rsp), %rcx
	movq	%rdx, 64(%rsp)
	.p2align 4,,10
	.p2align 3
.L55:
	movq	(%rsi), %rdx
	addq	%rdx, (%rax)
	addq	$8, %rax
	addq	$8, %rsi
	cmpq	%rcx, %rax
	jne	.L55
	movabsq	$144115188075855871, %rsi
	movq	64(%rsp), %rax
	movabsq	$288230376151711743, %r8
	movq	%rax, %rdx
	shrq	$57, %rax
	addq	(%rsp), %rax
	movq	%rax, %rbp
	andq	%rsi, %rdx
	shrq	$58, %rbp
	addq	8(%rsp), %rbp
	movq	%rbp, %rbx
	shrq	$58, %rbx
	addq	16(%rsp), %rbx
	movq	%rbx, %r11
	shrq	$58, %r11
	addq	24(%rsp), %r11
	movq	%r11, %r10
	shrq	$58, %r10
	addq	32(%rsp), %r10
	movq	%r10, %r9
	shrq	$58, %r9
	addq	40(%rsp), %r9
	movq	%r9, %rdi
	shrq	$58, %rdi
	addq	48(%rsp), %rdi
	movq	%rdi, %r12
	shrq	$58, %r12
	addq	56(%rsp), %r12
	movq	%r12, %rcx
	shrq	$58, %rcx
	addq	%rdx, %rcx
	movq	%rax, %rdx
	andq	%r12, %rax
	orq	%rbp, %rdx
	andq	%rbp, %rax
	orq	%rbx, %rdx
	andq	%rbx, %rax
	orq	%r11, %rdx
	andq	%r11, %rax
	orq	%r10, %rdx
	andq	%r10, %rax
	orq	%r9, %rdx
	orq	%rdi, %rdx
	orq	%r12, %rdx
	andq	%r8, %rdx
	andq	%r9, %rax
	andq	%rdi, %rax
	notq	%rax
	testq	%r8, %rax
	sete	%al
	cmpq	%rsi, %rcx
	sete	%sil
	andl	%esi, %eax
	orq	%rcx, %rdx
	sete	%dl
	orl	%edx, %eax
	movzbl	%al, %eax
	movq	72(%rsp), %rdx
	subq	%fs:40, %rdx
	jne	.L60
	addq	$80, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 32
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
.L60:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE190:
	.size	w1425_probe_equal, .-w1425_probe_equal
	.section	.rodata
	.align 32
	.type	p521_sc_nc, @object
	.size	p521_sc_nc, 40
p521_sc_nc:
	.quad	4940528924288850935
	.quad	-4302566813442262959
	.quad	-9208736750959699409
	.quad	-5874531763869423212
	.quad	5
	.align 32
	.type	p521_sc_n, @object
	.size	p521_sc_n, 72
p521_sc_n:
	.quad	-4940528924288850935
	.quad	4302566813442262958
	.quad	9208736750959699408
	.quad	5874531763869423211
	.quad	-6
	.quad	-1
	.quad	-1
	.quad	-1
	.quad	511
	.align 32
	.type	p521_scalar_zero, @object
	.size	p521_scalar_zero, 72
p521_scalar_zero:
	.zero	72
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	1152921504606846972
	.quad	1152921504606846972
	.ident	"GCC: (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
