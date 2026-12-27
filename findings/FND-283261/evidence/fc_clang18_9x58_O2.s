	.text
	.file	"fcmov.c"
	.globl	w                               # -- Begin function w
	.p2align	4, 0x90
	.type	w,@function
w:                                      # @w
	.cfi_startproc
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
	xorl	%eax, %eax
	retq
.Lfunc_end0:
	.size	w, .Lfunc_end0-w
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
