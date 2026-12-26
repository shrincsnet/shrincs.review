// minimal_u64_ne0_x86_64_clang_18.1_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=x86_64-linux-gnu -O2 -S probe_minimal.c
	.text
	.file	"probe_minimal.c"
	.globl	h                               # -- Begin function h
	.p2align	4, 0x90
	.type	h,@function
h:                                      # @h
# %bb.0:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	retq
.Lfunc_end0:
	.size	h, .Lfunc_end0-h
                                        # -- End function
	.globl	o                               # -- Begin function o
	.p2align	4, 0x90
	.type	o,@function
o:                                      # @o
# %bb.0:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	orl	%esi, %eax
	retq
.Lfunc_end1:
	.size	o, .Lfunc_end1-o
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
