// minimal_u64_ne0_ppc32_clang_18.1_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=powerpc-linux-gnu -O2 -S probe_minimal.c
	.text
	.section	.got2,"aw",@progbits
.Ltmp0:
.set .LTOC, .Ltmp0+32768
	.text
	.file	"probe_minimal.c"
	.globl	h                               # -- Begin function h
	.p2align	2
	.type	h,@function
h:                                      # @h
.Lfunc_begin0:
# %bb.0:
	or 3, 4, 3
	addic 4, 3, -1
	subfe 3, 4, 3
	blr
.Lfunc_end0:
	.size	h, .Lfunc_end0-.Lfunc_begin0
                                        # -- End function
	.globl	o                               # -- Begin function o
	.p2align	2
	.type	o,@function
o:                                      # @o
.Lfunc_begin1:
# %bb.0:
	or 3, 4, 3
	addic 4, 3, -1
	subfe 3, 4, 3
	or 3, 3, 5
	blr
.Lfunc_end1:
	.size	o, .Lfunc_end1-.Lfunc_begin1
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
