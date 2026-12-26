// minimal_u64_ne0_riscv64_clang_18.1_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=riscv64-linux-gnu -O2 -S probe_minimal.c
	.text
	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0"
	.file	"probe_minimal.c"
	.globl	h                               # -- Begin function h
	.p2align	1
	.type	h,@function
h:                                      # @h
# %bb.0:
	snez	a0, a0
	ret
.Lfunc_end0:
	.size	h, .Lfunc_end0-h
                                        # -- End function
	.globl	o                               # -- Begin function o
	.p2align	1
	.type	o,@function
o:                                      # @o
# %bb.0:
	snez	a0, a0
	or	a0, a0, a1
	ret
.Lfunc_end1:
	.size	o, .Lfunc_end1-o
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
