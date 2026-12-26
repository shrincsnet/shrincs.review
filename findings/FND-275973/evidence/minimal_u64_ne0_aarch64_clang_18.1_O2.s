// minimal_u64_ne0_aarch64_clang_18.1_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=aarch64-linux-gnu -O2 -S probe_minimal.c
	.text
	.file	"probe_minimal.c"
	.globl	h                               // -- Begin function h
	.p2align	2
	.type	h,@function
h:                                      // @h
// %bb.0:
	cmp	x0, #0
	cset	w0, ne
	ret
.Lfunc_end0:
	.size	h, .Lfunc_end0-h
                                        // -- End function
	.globl	o                               // -- Begin function o
	.p2align	2
	.type	o,@function
o:                                      // @o
// %bb.0:
	cmp	x0, #0
	cset	w8, ne
	orr	w0, w8, w1
	ret
.Lfunc_end1:
	.size	o, .Lfunc_end1-o
                                        // -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
