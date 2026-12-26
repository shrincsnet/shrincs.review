// ppc32_clang_18.1_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=powerpc-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.text
	.section	.got2,"aw",@progbits
.Ltmp0:
.set .LTOC, .Ltmp0+32768
	.text
	.file	"probe2.c"
	.globl	w1425_probe_seckey              # -- Begin function w1425_probe_seckey
	.p2align	2
	.type	w1425_probe_seckey,@function
w1425_probe_seckey:                     # @w1425_probe_seckey
.Lfunc_begin0:
# %bb.0:
	mflr 0
	stwu 1, -80(1)
	stw 0, 84(1)
	addi 5, 1, 20
	stw 29, 68(1)                           # 4-byte Folded Spill
	mr	29, 3
	li 3, 0
	stw 3, 20(1)
	mr	3, 29
	stw 19, 28(1)                           # 4-byte Folded Spill
	stw 20, 32(1)                           # 4-byte Folded Spill
	stw 21, 36(1)                           # 4-byte Folded Spill
	stw 22, 40(1)                           # 4-byte Folded Spill
	stw 23, 44(1)                           # 4-byte Folded Spill
	stw 24, 48(1)                           # 4-byte Folded Spill
	stw 25, 52(1)                           # 4-byte Folded Spill
	stw 26, 56(1)                           # 4-byte Folded Spill
	stw 27, 60(1)                           # 4-byte Folded Spill
	stw 28, 64(1)                           # 4-byte Folded Spill
	bl p521_scalar_set_b66
	lwz 21, 20(1)
	lwz 22, 4(29)
	lwz 3, 0(29)
	addic 20, 21, -1
	lwz 12, 12(29)
	subfe 21, 20, 21
	lwz 4, 8(29)
	lwz 5, 16(29)
	or 20, 12, 22
	lwz 26, 20(29)
	or 19, 4, 3
	lwz 0, 28(29)
	or 19, 19, 5
	lwz 6, 24(29)
	or 20, 20, 26
	lwz 7, 32(29)
	or 20, 20, 0
	lwz 25, 36(29)
	or 19, 19, 6
	lwz 28, 44(29)
	or 19, 19, 7
	lwz 8, 40(29)
	or 20, 20, 25
	lwz 9, 48(29)
	or 20, 20, 28
	lwz 24, 52(29)
	or 19, 19, 8
	lwz 27, 60(29)
	or 19, 19, 9
	lwz 10, 56(29)
	or 20, 20, 24
	lwz 11, 64(29)
	or 20, 20, 27
	lwz 23, 68(29)
	or 19, 19, 10
	or 19, 19, 11
	or 20, 20, 23
	or 20, 19, 20
	cntlzw	20, 20
	srwi 20, 20, 5
	or 21, 21, 20
	stw 21, 24(1)
	lwz 21, 24(1)
	lwz 19, 28(1)                           # 4-byte Folded Reload
	srawi 20, 21, 31
	addic 21, 21, -1
	addme 20, 20
	and 3, 20, 3
	and 12, 21, 12
	stw 3, 0(29)
	and 3, 20, 4
	stw 12, 12(29)
	and 12, 21, 26
	stw 3, 8(29)
	and 3, 20, 5
	stw 12, 20(29)
	and 12, 21, 0
	stw 3, 16(29)
	and 3, 20, 6
	stw 12, 28(29)
	and 12, 21, 25
	stw 3, 24(29)
	and 3, 20, 7
	stw 12, 36(29)
	and 12, 21, 28
	stw 3, 32(29)
	and 3, 20, 8
	stw 12, 44(29)
	and 12, 21, 24
	stw 3, 40(29)
	and 3, 20, 9
	stw 12, 52(29)
	and 12, 21, 27
	stw 3, 48(29)
	and 3, 20, 10
	and 22, 21, 22
	stw 12, 60(29)
	and 12, 21, 23
	stw 3, 56(29)
	and 3, 20, 11
	stw 22, 4(29)
	stw 12, 68(29)
	stw 3, 64(29)
	lwz 29, 68(1)                           # 4-byte Folded Reload
	lwz 28, 64(1)                           # 4-byte Folded Reload
	lwz 27, 60(1)                           # 4-byte Folded Reload
	lwz 26, 56(1)                           # 4-byte Folded Reload
	lwz 25, 52(1)                           # 4-byte Folded Reload
	lwz 24, 48(1)                           # 4-byte Folded Reload
	lwz 23, 44(1)                           # 4-byte Folded Reload
	lwz 22, 40(1)                           # 4-byte Folded Reload
	lwz 21, 36(1)                           # 4-byte Folded Reload
	lwz 20, 32(1)                           # 4-byte Folded Reload
	lwz 0, 84(1)
	addi 1, 1, 80
	mtlr 0
	blr
.Lfunc_end0:
	.size	w1425_probe_seckey, .Lfunc_end0-.Lfunc_begin0
                                        # -- End function
	.globl	w1425_probe_sz                  # -- Begin function w1425_probe_sz
	.p2align	2
	.type	w1425_probe_sz,@function
w1425_probe_sz:                         # @w1425_probe_sz
.Lfunc_begin1:
# %bb.0:
	lwz 4, 4(3)
	lwz 5, 0(3)
	lwz 6, 12(3)
	lwz 7, 8(3)
	lwz 9, 20(3)
	or 4, 6, 4
	lwz 8, 16(3)
	or 5, 7, 5
	lwz 7, 28(3)
	or 4, 4, 9
	lwz 6, 24(3)
	or 5, 5, 8
	lwz 9, 32(3)
	or 4, 4, 7
	lwz 8, 36(3)
	or 5, 5, 6
	lwz 6, 44(3)
	or 5, 5, 9
	lwz 7, 40(3)
	or 4, 4, 8
	lwz 9, 52(3)
	or 4, 4, 6
	lwz 8, 48(3)
	or 5, 5, 7
	lwz 7, 60(3)
	or 4, 4, 9
	lwz 6, 56(3)
	or 5, 5, 8
	lwz 9, 68(3)
	or 4, 4, 7
	lwz 3, 64(3)
	or 5, 5, 6
	or 4, 4, 9
	or 3, 5, 3
	or 3, 3, 4
	cntlzw	3, 3
	srwi 3, 3, 5
	blr
.Lfunc_end1:
	.size	w1425_probe_sz, .Lfunc_end1-.Lfunc_begin1
                                        # -- End function
	.globl	w1425_probe_cmov                # -- Begin function w1425_probe_cmov
	.p2align	2
	.type	w1425_probe_cmov,@function
w1425_probe_cmov:                       # @w1425_probe_cmov
.Lfunc_begin2:
# %bb.0:
	stwu 1, -32(1)
	stw 29, 20(1)                           # 4-byte Folded Spill
	stw 5, 16(1)
	lwz 7, 16(1)
	lwz 8, 4(3)
	lwz 10, 4(4)
	srawi 0, 7, 31
	addic 5, 7, -1
	lwz 9, 0(3)
	addme 6, 0
	lwz 11, 0(4)
	subfic 7, 7, 0
	and 8, 5, 8
	and 10, 10, 7
	or 10, 10, 8
	subfze 8, 0
	and 9, 6, 9
	and 11, 11, 8
	or 9, 11, 9
	stw 10, 4(3)
	stw 9, 0(3)
	lwz 29, 12(3)
	lwz 9, 12(4)
	lwz 12, 8(3)
	and 11, 29, 5
	lwz 0, 8(4)
	and 9, 9, 7
	or 9, 9, 11
	and 12, 12, 6
	and 0, 0, 8
	stw 9, 12(3)
	or 9, 0, 12
	stw 9, 8(3)
	lwz 11, 16(3)
	lwz 9, 16(4)
	lwz 10, 20(3)
	and 11, 11, 6
	lwz 0, 20(4)
	and 9, 9, 8
	or 9, 9, 11
	and 10, 10, 5
	and 0, 0, 7
	stw 9, 16(3)
	or 9, 0, 10
	stw 9, 20(3)
	lwz 11, 28(3)
	lwz 9, 28(4)
	lwz 12, 24(3)
	and 11, 11, 5
	lwz 0, 24(4)
	and 9, 9, 7
	or 9, 9, 11
	and 12, 12, 6
	and 0, 0, 8
	stw 9, 28(3)
	or 9, 0, 12
	stw 9, 24(3)
	lwz 11, 36(3)
	lwz 9, 36(4)
	lwz 10, 32(3)
	and 11, 11, 5
	lwz 0, 32(4)
	and 9, 9, 7
	or 9, 9, 11
	and 10, 10, 6
	and 0, 0, 8
	stw 9, 36(3)
	or 9, 0, 10
	stw 9, 32(3)
	lwz 11, 44(3)
	lwz 9, 44(4)
	lwz 12, 40(3)
	and 11, 11, 5
	lwz 0, 40(4)
	and 9, 9, 7
	or 9, 9, 11
	and 12, 12, 6
	and 0, 0, 8
	stw 9, 44(3)
	or 9, 0, 12
	stw 9, 40(3)
	lwz 11, 52(3)
	lwz 9, 52(4)
	lwz 10, 48(3)
	and 11, 11, 5
	lwz 0, 48(4)
	and 9, 9, 7
	or 9, 9, 11
	and 10, 10, 6
	and 0, 0, 8
	stw 9, 52(3)
	or 9, 0, 10
	stw 9, 48(3)
	lwz 11, 60(3)
	lwz 9, 60(4)
	lwz 12, 56(3)
	and 11, 11, 5
	lwz 0, 56(4)
	and 9, 9, 7
	or 9, 9, 11
	and 11, 12, 6
	and 12, 0, 8
	or 11, 12, 11
	stw 9, 60(3)
	stw 11, 56(3)
	lwz 10, 64(3)
	lwz 9, 68(3)
	lwz 11, 68(4)
	and 6, 10, 6
	lwz 4, 64(4)
	and 5, 9, 5
	and 7, 11, 7
	or 5, 7, 5
	and 4, 4, 8
	or 4, 4, 6
	stw 5, 68(3)
	stw 4, 64(3)
	lwz 29, 20(1)                           # 4-byte Folded Reload
	addi 1, 1, 32
	blr
.Lfunc_end2:
	.size	w1425_probe_cmov, .Lfunc_end2-.Lfunc_begin2
                                        # -- End function
	.globl	w1425_probe_setb66              # -- Begin function w1425_probe_setb66
	.p2align	2
	.type	w1425_probe_setb66,@function
w1425_probe_setb66:                     # @w1425_probe_setb66
.Lfunc_begin3:
# %bb.0:
	mflr 0
	stwu 1, -16(1)
	stw 0, 20(1)
	bl p521_scalar_set_b66
	lwz 0, 20(1)
	addi 1, 1, 16
	mtlr 0
	blr
.Lfunc_end3:
	.size	w1425_probe_setb66, .Lfunc_end3-.Lfunc_begin3
                                        # -- End function
	.p2align	2                               # -- Begin function p521_scalar_set_b66
	.type	p521_scalar_set_b66,@function
p521_scalar_set_b66:                    # @p521_scalar_set_b66
.Lfunc_begin4:
# %bb.0:
	mflr 0
	stwu 1, -272(1)
	stw 0, 276(1)
	li 6, -1
	lwz 8, 58(4)
	li 7, 0
	stw 15, 204(1)                          # 4-byte Folded Spill
	lis 15, -15286
	lwz 10, 62(4)
	cmplwi	5, 0
	stw 24, 240(1)                          # 4-byte Folded Spill
	lis 24, -20871
	stw 29, 260(1)                          # 4-byte Folded Spill
	lwz 29, 46(4)
	stw 8, 56(1)
	ori 8, 15, 13896
	stw 22, 232(1)                          # 4-byte Folded Spill
	lis 22, -32717
	stw 8, 36(1)                            # 4-byte Folded Spill
	ori 8, 24, 30845
	stw 21, 228(1)                          # 4-byte Folded Spill
	stw 23, 236(1)                          # 4-byte Folded Spill
	lis 23, 17552
	stw 28, 256(1)                          # 4-byte Folded Spill
	stw 31, 268(1)                          # 4-byte Folded Spill
	lwz 28, 34(4)
	lbz 31, 0(4)
	lbz 21, 1(4)
	stw 8, 52(1)                            # 4-byte Folded Spill
	ori 8, 22, 65208
	stw 14, 200(1)                          # 4-byte Folded Spill
	rlwimi 21, 31, 8, 0, 23
	stw 17, 212(1)                          # 4-byte Folded Spill
	stw 18, 216(1)                          # 4-byte Folded Spill
	stw 19, 220(1)                          # 4-byte Folded Spill
	stw 20, 224(1)                          # 4-byte Folded Spill
	stw 26, 248(1)                          # 4-byte Folded Spill
	stw 27, 252(1)                          # 4-byte Folded Spill
	stw 3, 24(1)                            # 4-byte Folded Spill
	lwz 11, 50(4)
	lwz 12, 54(4)
	lwz 0, 42(4)
	lwz 26, 38(4)
	lwz 14, 26(4)
	lwz 17, 30(4)
	lwz 3, 18(4)
	lwz 18, 22(4)
	lwz 27, 10(4)
	lwz 19, 14(4)
	lwz 9, 2(4)
	lwz 20, 6(4)
	stw 10, 60(1)
	lis 10, -2295
	stw 8, 44(1)                            # 4-byte Folded Spill
	ori 8, 23, 18658
	stw 29, 76(1)
	lis 29, -16593
	stw 8, 28(1)                            # 4-byte Folded Spill
	ori 8, 10, 42448
	stw 16, 208(1)                          # 4-byte Folded Spill
	lis 16, -30308
	stw 25, 244(1)                          # 4-byte Folded Spill
	lis 25, -28360
	stw 8, 40(1)                            # 4-byte Folded Spill
	ori 8, 29, 38507
	stw 28, 80(1)
	ori 28, 25, 25609
	stw 8, 48(1)                            # 4-byte Folded Spill
	ori 8, 16, 18350
	stw 7, 120(1)
	stw 12, 68(1)
	stw 11, 64(1)
	stw 0, 72(1)
	stw 26, 84(1)
	stw 17, 92(1)
	stw 14, 88(1)
	stw 18, 100(1)
	stw 3, 96(1)
	stw 27, 104(1)
	stw 19, 108(1)
	stw 9, 112(1)
	stw 8, 32(1)                            # 4-byte Folded Spill
	stw 20, 116(1)
	stw 21, 124(1)
	beq	0, .LBB4_42
# %bb.1:
	addic 8, 9, 1
	stw 8, 20(1)                            # 4-byte Folded Spill
	addze 8, 6
	lwz 25, 60(1)
	addic 27, 27, 1
	addze 16, 6
	lwz 10, 80(1)
	addic 3, 3, 1
	stw 8, 16(1)                            # 4-byte Folded Spill
	addze 9, 6
	lwz 8, 52(1)                            # 4-byte Folded Reload
	and 25, 25, 6
	addic 14, 14, 1
	cmplw	25, 28
	addze 25, 6
	lwz 11, 72(1)
	addc 10, 10, 8
	lwz 8, 44(1)                            # 4-byte Folded Reload
	addze 22, 6
	lwz 0, 64(1)
	mr	15, 28
	addc 11, 11, 8
	lwz 8, 36(1)                            # 4-byte Folded Reload
	addze 26, 6
	lwz 29, 56(1)
	li 23, 1
	addc 0, 0, 8
	lwz 8, 28(1)                            # 4-byte Folded Reload
	addze 28, 6
	bc 12, 0, .LBB4_3
# %bb.2:
	ori 24, 7, 0
	b .LBB4_4
.LBB4_3:
	addi 24, 23, 0
.LBB4_4:
	lwz 12, 68(1)
	addc 29, 29, 8
	addze 8, 6
	subc	29, 29, 24
	lwz 29, 32(1)                           # 4-byte Folded Reload
	subfe 8, 7, 8
	srwi 8, 8, 31
	and 12, 12, 6
	or 8, 8, 29
	cmplw	12, 8
	lwz 8, 76(1)
	bc 12, 0, .LBB4_6
# %bb.5:
	ori 12, 7, 0
	b .LBB4_7
.LBB4_6:
	addi 12, 23, 0
.LBB4_7:
	lwz 29, 40(1)                           # 4-byte Folded Reload
	subc	12, 0, 12
	subfe 0, 7, 28
	srwi 0, 0, 31
	lwz 12, 84(1)
	and 8, 8, 6
	or 0, 0, 29
	cmplw	8, 0
	bc 12, 0, .LBB4_9
# %bb.8:
	ori 8, 7, 0
	b .LBB4_10
.LBB4_9:
	addi 8, 23, 0
.LBB4_10:
	mr	28, 15
	subc	8, 11, 8
	and 8, 12, 6
	lwz 12, 48(1)                           # 4-byte Folded Reload
	subfe 11, 7, 26
	srwi 11, 11, 31
	lis 15, -15286
	addc 11, 11, 12
	cmplw 1, 8, 11
	addze. 8, 7
	addic 11, 8, -1
	subfe 8, 11, 8
	bc 12, 4, .LBB4_12
# %bb.11:
	ori 11, 7, 0
	b .LBB4_13
.LBB4_12:
	addi 11, 23, 0
.LBB4_13:
	bc 12, 2, .LBB4_14
	b .LBB4_15
.LBB4_14:
	addi 8, 11, 0
.LBB4_15:
	subc	8, 10, 8
	subfe 10, 7, 22
	srwi 10, 10, 31
	addic 10, 10, -1
	addze 11, 7
	and 8, 17, 6
	addic 10, 10, -5
	cmplw 1, 8, 10
	addme. 8, 11
	addic 10, 8, -1
	subfe 8, 10, 8
	bc 12, 4, .LBB4_17
# %bb.16:
	ori 10, 7, 0
	b .LBB4_18
.LBB4_17:
	addi 10, 23, 0
.LBB4_18:
	bc 12, 2, .LBB4_19
	b .LBB4_20
.LBB4_19:
	addi 8, 10, 0
.LBB4_20:
	subc	8, 14, 8
	subfe 10, 7, 25
	srwi 10, 10, 31
	and 8, 18, 6
	addic 10, 10, -1
	cmplw 1, 8, 10
	addze. 8, 7
	addic 10, 8, -1
	subfe 8, 10, 8
	bc 12, 4, .LBB4_22
# %bb.21:
	ori 10, 7, 0
	b .LBB4_23
.LBB4_22:
	addi 10, 23, 0
.LBB4_23:
	bc 12, 2, .LBB4_24
	b .LBB4_25
.LBB4_24:
	addi 8, 10, 0
.LBB4_25:
	subc	3, 3, 8
	subfe 8, 7, 9
	srwi 8, 8, 31
	and 3, 19, 6
	addic 8, 8, -1
	cmplw 1, 3, 8
	addze. 3, 7
	addic 8, 3, -1
	subfe 3, 8, 3
	bc 12, 4, .LBB4_27
# %bb.26:
	ori 8, 7, 0
	b .LBB4_28
.LBB4_27:
	addi 8, 23, 0
.LBB4_28:
	bc 12, 2, .LBB4_29
	b .LBB4_30
.LBB4_29:
	addi 3, 8, 0
.LBB4_30:
	subc	3, 27, 3
	subfe 8, 7, 16
	srwi 8, 8, 31
	and 3, 20, 6
	addic 8, 8, -1
	cmplw 1, 3, 8
	addze. 3, 7
	addic 8, 3, -1
	subfe 3, 8, 3
	bc 12, 4, .LBB4_32
# %bb.31:
	ori 8, 7, 0
	b .LBB4_33
.LBB4_32:
	addi 8, 23, 0
.LBB4_33:
	cmplwi 1, 31, 1
	bc 12, 2, .LBB4_34
	b .LBB4_35
.LBB4_34:
	addi 3, 8, 0
.LBB4_35:
	lwz 8, 20(1)                            # 4-byte Folded Reload
	subc	3, 8, 3
	lwz 3, 16(1)                            # 4-byte Folded Reload
	bc 12, 5, .LBB4_37
# %bb.36:
	ori 8, 7, 0
	b .LBB4_38
.LBB4_37:
	addi 8, 23, 0
.LBB4_38:
	subfe 3, 7, 3
	srwi 3, 3, 31
	addi 3, 3, 511
	cmplw	21, 3
	bc 12, 0, .LBB4_40
# %bb.39:
	ori 3, 23, 0
	b .LBB4_41
.LBB4_40:
	li	3, 0
.LBB4_41:
	or 3, 8, 3
	stw 3, 0(5)
.LBB4_42:
	lbz 8, 0(4)
	lis 5, 17552
	lis 3, 28359
	ori 10, 5, 18657
	srwi 23, 8, 1
	ori 9, 3, 39927
	mulhwu 22, 23, 10
	lis 11, 30307
	lwz 0, 62(4)
	ori 11, 11, 47185
	ori 12, 15, 13895
	lwz 27, 54(4)
	mullw 10, 23, 10
	and 10, 10, 6
	lwz 21, 50(4)
	li 5, 1
	stw 7, 192(1)
	mulhwu 3, 23, 9
	addc 3, 3, 10
	addze 15, 7
	and 3, 3, 6
	lis 10, -32717
	ori 14, 10, 65207
	mulhwu 20, 23, 11
	mullw 9, 23, 9
	and 9, 9, 6
	addc 9, 9, 0
	addze 31, 7
	and 25, 9, 6
	mullw 19, 23, 11
	lwz 11, 58(4)
	cmplw	25, 28
	stw 25, 132(1)
	addc 3, 3, 11
	addze 9, 7
	mullw 17, 23, 12
	addc 31, 3, 31
	and 10, 17, 6
	addze 9, 9
	addc 10, 20, 10
	mulhwu 24, 23, 12
	lis 12, 2294
	ori 12, 12, 23087
	and 11, 19, 6
	and 10, 10, 6
	stw 31, 128(1)
	mulhwu 18, 23, 12
	mullw 16, 23, 12
	addze 12, 7
	addc 0, 22, 27
	addze 29, 7
	addc 11, 0, 11
	addze 29, 29
	addc 11, 11, 15
	addze 29, 29
	addc 17, 11, 9
	addze 11, 29
	addc 10, 10, 21
	addze 29, 7
	mullw 28, 23, 14
	addc 19, 10, 11
	lwz 10, 46(4)
	and 28, 28, 6
	addze 29, 29
	addc 28, 18, 28
	addze 22, 7
	addc 10, 24, 10
	and 26, 16, 6
	addze 24, 7
	addc 10, 10, 26
	addze 24, 24
	lwz 0, 42(4)
	addc 10, 10, 12
	addze 24, 24
	addc 18, 10, 29
	and 29, 28, 6
	addze 28, 24
	addc 0, 29, 0
	addze 29, 7
	lis 27, 16592
	lis 11, -20871
	addc 16, 0, 28
	ori 27, 27, 27028
	ori 11, 11, 30844
	addze 0, 29
	mullw 9, 23, 27
	lwz 10, 38(4)
	addic 29, 6, -3
	and 9, 9, 29
	lwz 12, 34(4)
	mulhwu 26, 23, 11
	stw 19, 136(1)
	stw 16, 144(1)
	mullw 11, 23, 11
	and 11, 11, 29
	addme 29, 7
	mulhwu 27, 23, 27
	addc 11, 27, 11
	and 28, 27, 29
	and 29, 26, 29
	addze 29, 29
	lwz 27, 26(4)
	mulhwu 3, 23, 14
	addc 3, 3, 10
	addze 10, 7
	addc 3, 3, 9
	adde 9, 10, 28
	addc 3, 3, 22
	addze 9, 9
	addc 14, 3, 0
	and 3, 11, 6
	addze 9, 9
	lwz 10, 30(4)
	addc 3, 3, 12
	addze 11, 7
	addc 15, 3, 9
	mulli 3, 23, 5
	addze 9, 11
	addc 3, 3, 10
	addze 10, 7
	addc 3, 3, 26
	addze 10, 10
	addc 3, 3, 29
	addze 10, 10
	lwz 0, 22(4)
	addc 9, 3, 9
	addze 3, 10
	lwz 28, 18(4)
	addc 3, 3, 27
	addze 10, 7
	lwz 11, 14(4)
	addc 20, 10, 0
	addze 10, 7
	lwz 12, 10(4)
	addc 22, 10, 28
	addze 10, 7
	lwz 26, 6(4)
	addc 21, 10, 11
	addze 10, 7
	lwz 29, 2(4)
	addc 24, 10, 12
	addze 10, 7
	addc 23, 10, 26
	lwz 11, 28(1)                           # 4-byte Folded Reload
	addze 10, 7
	addc 27, 10, 29
	addze 26, 7
	addic 10, 11, -1
	bc 12, 0, .LBB4_44
# %bb.43:
	ori 10, 11, 0
	b .LBB4_44
.LBB4_44:
	and 11, 31, 6
	addme 12, 6
	addc 10, 10, 11
	bc 12, 0, .LBB4_46
# %bb.45:
	ori 11, 6, 0
	b .LBB4_47
.LBB4_46:
	addi 11, 12, 0
.LBB4_47:
	lwz 12, 36(1)                           # 4-byte Folded Reload
	and 10, 19, 6
	addze 11, 11
	srwi 11, 11, 31
	addc 10, 10, 12
	lwz 12, 32(1)                           # 4-byte Folded Reload
	and 9, 9, 6
	stw 9, 164(1)
	or 11, 11, 12
	and 12, 17, 6
	cmplw	12, 11
	stw 12, 140(1)
	addze 11, 6
	bc 12, 0, .LBB4_49
# %bb.48:
	ori 12, 7, 0
	b .LBB4_50
.LBB4_49:
	addi 12, 5, 0
.LBB4_50:
	stw 3, 160(1)
	subc	10, 10, 12
	lwz 12, 44(1)                           # 4-byte Folded Reload
	and 10, 16, 6
	subfe 11, 7, 11
	srwi 11, 11, 31
	addc 10, 10, 12
	lwz 12, 40(1)                           # 4-byte Folded Reload
	lbz 4, 1(4)
	or 11, 11, 12
	and 12, 18, 6
	cmplw	12, 11
	stw 12, 148(1)
	addze 11, 6
	bc 12, 0, .LBB4_52
# %bb.51:
	ori 12, 7, 0
	b .LBB4_53
.LBB4_52:
	addi 12, 5, 0
.LBB4_53:
	stw 15, 152(1)
	subc	10, 10, 12
	lwz 12, 48(1)                           # 4-byte Folded Reload
	subfe 11, 7, 11
	srwi 11, 11, 31
	and 10, 14, 6
	addc 11, 11, 12
	cmplw 1, 10, 11
	lwz 11, 52(1)                           # 4-byte Folded Reload
	and 12, 15, 6
	stw 10, 156(1)
	addze. 10, 7
	addc 11, 12, 11
	addze 12, 6
	addic 0, 10, -1
	subfe 10, 0, 10
	bc 12, 4, .LBB4_55
# %bb.54:
	ori 29, 7, 0
	b .LBB4_56
.LBB4_55:
	addi 29, 5, 0
.LBB4_56:
	stw 22, 168(1)
	bc 12, 2, .LBB4_57
	b .LBB4_58
.LBB4_57:
	addi 10, 29, 0
.LBB4_58:
	addi 29, 1, 128
	subc	10, 11, 10
	subfe 11, 7, 12
	srwi 11, 11, 31
	addic 11, 11, -1
	addze 12, 7
	addic 11, 11, -5
	and 10, 3, 6
	addme. 12, 12
	cmplw 1, 9, 11
	addic 9, 10, 1
	addze 10, 6
	addic 11, 12, -1
	subfe 11, 11, 12
	bc 12, 4, .LBB4_60
# %bb.59:
	ori 12, 7, 0
	b .LBB4_61
.LBB4_60:
	addi 12, 5, 0
.LBB4_61:
	stw 24, 176(1)
	bc 12, 2, .LBB4_63
# %bb.62:
	ori 3, 11, 0
	b .LBB4_64
.LBB4_63:
	addi 3, 12, 0
.LBB4_64:
	and 11, 20, 6
	subc	3, 9, 3
	subfe 9, 7, 10
	srwi 9, 9, 31
	addic 9, 9, -1
	and 3, 22, 6
	addze. 10, 7
	addic 3, 3, 1
	cmplw 1, 11, 9
	addze 9, 6
	stw 11, 172(1)
	addic 11, 10, -1
	subfe 10, 11, 10
	bc 12, 4, .LBB4_66
# %bb.65:
	ori 11, 7, 0
	b .LBB4_67
.LBB4_66:
	addi 11, 5, 0
.LBB4_67:
	stw 27, 184(1)
	bc 12, 2, .LBB4_68
	b .LBB4_69
.LBB4_68:
	addi 10, 11, 0
.LBB4_69:
	and 11, 21, 6
	subc	3, 3, 10
	subfe 9, 7, 9
	srwi 9, 9, 31
	addic 9, 9, -1
	and 3, 24, 6
	addze. 10, 7
	addic 3, 3, 1
	cmplw 1, 11, 9
	addze 9, 6
	stw 11, 180(1)
	addic 11, 10, -1
	subfe 10, 11, 10
	bc 12, 4, .LBB4_71
# %bb.70:
	ori 11, 7, 0
	b .LBB4_72
.LBB4_71:
	addi 11, 5, 0
.LBB4_72:
	bc 12, 2, .LBB4_73
	b .LBB4_74
.LBB4_73:
	addi 10, 11, 0
.LBB4_74:
	and 11, 23, 6
	subc	3, 3, 10
	subfe 9, 7, 9
	srwi 9, 9, 31
	addic 9, 9, -1
	and 3, 27, 6
	addze. 10, 7
	addic 3, 3, 1
	addze 6, 6
	cmplw 1, 11, 9
	addic 9, 10, -1
	subfe 9, 9, 10
	bc 12, 4, .LBB4_76
# %bb.75:
	ori 10, 7, 0
	b .LBB4_77
.LBB4_76:
	addi 10, 5, 0
.LBB4_77:
	stw 11, 188(1)
	bc 12, 2, .LBB4_78
	b .LBB4_79
.LBB4_78:
	addi 9, 10, 0
.LBB4_79:
	subc	3, 3, 9
	clrlwi	3, 4, 24
	subfe 4, 7, 6
	rlwimi 3, 8, 8, 23, 23
	srwi 4, 4, 31
	add 3, 26, 3
	addi 4, 4, 511
	stw 3, 196(1)
	cmplw	3, 4
	lwz 3, 24(1)                            # 4-byte Folded Reload
	bc 12, 0, .LBB4_80
	b .LBB4_81
.LBB4_80:
	addi 5, 7, 0
.LBB4_81:
	mr	4, 29
	bl p521_sc_csub_n
	mr	3, 29
	li 4, 0
	li 5, 72
	bl memset@PLT
	#APP
	#NO_APP
	addi 29, 1, 56
	li 4, 0
	mr	3, 29
	li 5, 72
	bl memset@PLT
	#APP
	#NO_APP
	lwz 31, 268(1)                          # 4-byte Folded Reload
	lwz 29, 260(1)                          # 4-byte Folded Reload
	lwz 28, 256(1)                          # 4-byte Folded Reload
	lwz 27, 252(1)                          # 4-byte Folded Reload
	lwz 26, 248(1)                          # 4-byte Folded Reload
	lwz 25, 244(1)                          # 4-byte Folded Reload
	lwz 24, 240(1)                          # 4-byte Folded Reload
	lwz 23, 236(1)                          # 4-byte Folded Reload
	lwz 22, 232(1)                          # 4-byte Folded Reload
	lwz 21, 228(1)                          # 4-byte Folded Reload
	lwz 20, 224(1)                          # 4-byte Folded Reload
	lwz 19, 220(1)                          # 4-byte Folded Reload
	lwz 18, 216(1)                          # 4-byte Folded Reload
	lwz 17, 212(1)                          # 4-byte Folded Reload
	lwz 16, 208(1)                          # 4-byte Folded Reload
	lwz 15, 204(1)                          # 4-byte Folded Reload
	lwz 14, 200(1)                          # 4-byte Folded Reload
	lwz 0, 276(1)
	addi 1, 1, 272
	mtlr 0
	blr
.Lfunc_end4:
	.size	p521_scalar_set_b66, .Lfunc_end4-.Lfunc_begin4
                                        # -- End function
	.globl	w1425_probe_add                 # -- Begin function w1425_probe_add
	.p2align	2
	.type	w1425_probe_add,@function
w1425_probe_add:                        # @w1425_probe_add
.Lfunc_begin5:
# %bb.0:
	mflr 0
	stwu 1, -96(1)
	stw 0, 100(1)
	li 9, 9
	stw 28, 80(1)                           # 4-byte Folded Spill
	li 6, -1
	stw 29, 84(1)                           # 4-byte Folded Spill
	li 7, 0
	addi 8, 1, 0
	addi 4, 4, -8
	addi 5, 5, -8
	mtctr 9
	li 9, 0
.LBB5_1:                                # =>This Inner Loop Header: Depth=1
	lwzu 10, 8(4)
	lwzu 11, 8(5)
	lwz 12, 4(4)
	lwz 0, 4(5)
	and 12, 12, 6
	addc 9, 12, 9
	and 0, 0, 6
	addze 12, 7
	addc 0, 9, 0
	addze 9, 12
	addc 10, 11, 10
	addze 11, 7
	addc 10, 10, 9
	addze 9, 11
	stwu 10, 8(8)
	and 10, 0, 6
	stw 10, 4(8)
	bdnz .LBB5_1
# %bb.2:
	lwz 8, 12(1)
	lis 9, -28360
	lwz 7, 8(1)
	ori 9, 9, 25609
	and 8, 8, 6
	li 4, 0
	li 5, 1
	lis 10, 17552
	cmplw	8, 9
	ori 9, 10, 18658
	bc 12, 0, .LBB5_4
# %bb.3:
	ori 10, 4, 0
	b .LBB5_5
.LBB5_4:
	addi 10, 5, 0
.LBB5_5:
	lwz 8, 20(1)
	subc	7, 7, 10
	subfze 10, 4
	addc 7, 7, 9
	addme 10, 10
	srwi 10, 10, 31
	lwz 7, 16(1)
	ori 10, 10, 18350
	and 8, 8, 6
	oris 10, 10, 35228
	cmplw	8, 10
	bc 12, 0, .LBB5_7
# %bb.6:
	ori 10, 4, 0
	b .LBB5_8
.LBB5_7:
	addi 10, 5, 0
.LBB5_8:
	lis 9, -15286
	subc	7, 7, 10
	ori 9, 9, 13896
	subfze 10, 4
	lwz 8, 28(1)
	addc 7, 7, 9
	addme 10, 10
	srwi 10, 10, 31
	lwz 7, 24(1)
	ori 10, 10, 42448
	and 8, 8, 6
	oris 10, 10, 63241
	cmplw	8, 10
	bc 12, 0, .LBB5_10
# %bb.9:
	ori 10, 4, 0
	b .LBB5_11
.LBB5_10:
	addi 10, 5, 0
.LBB5_11:
	lis 9, -32717
	subc	7, 7, 10
	ori 9, 9, 65208
	subfze 10, 4
	lwz 8, 36(1)
	addc 7, 7, 9
	addme 10, 10
	srwi 10, 10, 31
	lwz 7, 32(1)
	addi 10, 10, -27029
	and 8, 8, 6
	addis 10, 10, -16592
	cmplw	8, 10
	bc 12, 0, .LBB5_13
# %bb.12:
	ori 10, 4, 0
	b .LBB5_14
.LBB5_13:
	addi 10, 5, 0
.LBB5_14:
	lis 9, -20871
	subc	7, 7, 10
	ori 9, 9, 30845
	subfze 10, 4
	addc 7, 7, 9
	lwz 8, 44(1)
	addme 9, 10
	srwi 9, 9, 31
	addic 9, 9, -1
	addze 10, 4
	and 8, 8, 6
	addic 9, 9, -5
	lwz 7, 40(1)
	cmplw 1, 8, 9
	addme. 9, 10
	addic 10, 9, -1
	subfe 9, 10, 9
	bc 12, 4, .LBB5_16
# %bb.15:
	ori 10, 4, 0
	b .LBB5_17
.LBB5_16:
	addi 10, 5, 0
.LBB5_17:
	lwz 8, 48(1)
	bc 12, 2, .LBB5_18
	b .LBB5_19
.LBB5_18:
	addi 9, 10, 0
.LBB5_19:
	addi 28, 1, 8
	subc	7, 7, 9
	lwz 10, 52(1)
	subfze 9, 4
	addic 7, 7, 1
	addme 9, 9
	srwi 9, 9, 31
	and 10, 10, 6
	addic 9, 9, -1
	cmplw 1, 10, 9
	addze. 9, 4
	addic 10, 9, -1
	subfe 9, 10, 9
	bc 12, 4, .LBB5_21
# %bb.20:
	ori 10, 4, 0
	b .LBB5_22
.LBB5_21:
	addi 10, 5, 0
.LBB5_22:
	lwz 7, 56(1)
	bc 12, 2, .LBB5_23
	b .LBB5_24
.LBB5_23:
	addi 9, 10, 0
.LBB5_24:
	subc	8, 8, 9
	lwz 10, 60(1)
	subfze 9, 4
	addic 8, 8, 1
	addme 9, 9
	srwi 9, 9, 31
	and 10, 10, 6
	addic 9, 9, -1
	cmplw 1, 10, 9
	addze. 9, 4
	addic 10, 9, -1
	subfe 9, 10, 9
	bc 12, 4, .LBB5_26
# %bb.25:
	ori 10, 4, 0
	b .LBB5_27
.LBB5_26:
	addi 10, 5, 0
.LBB5_27:
	lwz 8, 64(1)
	bc 12, 2, .LBB5_28
	b .LBB5_29
.LBB5_28:
	addi 9, 10, 0
.LBB5_29:
	subc	7, 7, 9
	lwz 10, 68(1)
	subfze 9, 4
	addic 7, 7, 1
	addme 9, 9
	srwi 9, 9, 31
	and 10, 10, 6
	addic 9, 9, -1
	cmplw 1, 10, 9
	addze. 9, 4
	addic 10, 9, -1
	subfe 9, 10, 9
	bc 12, 4, .LBB5_31
# %bb.30:
	ori 10, 4, 0
	b .LBB5_32
.LBB5_31:
	addi 10, 5, 0
.LBB5_32:
	lwz 7, 72(1)
	bc 12, 2, .LBB5_33
	b .LBB5_34
.LBB5_33:
	addi 9, 10, 0
.LBB5_34:
	subc	8, 8, 9
	lwz 10, 76(1)
	subfze 9, 4
	addic 8, 8, 1
	addme 8, 9
	srwi 8, 8, 31
	and 6, 10, 6
	addi 8, 8, 511
	cmplw	6, 8
	bc 12, 0, .LBB5_36
# %bb.35:
	ori 5, 4, 0
	b .LBB5_36
.LBB5_36:
	subc	5, 7, 5
	subfze 4, 4
	not	4, 4
	srwi 29, 4, 31
	mr	4, 28
	mr	5, 29
	bl p521_sc_csub_n
	mr	3, 28
	li 4, 0
	li 5, 72
	bl memset@PLT
	#APP
	#NO_APP
	mr	3, 29
	lwz 29, 84(1)                           # 4-byte Folded Reload
	lwz 28, 80(1)                           # 4-byte Folded Reload
	lwz 0, 100(1)
	addi 1, 1, 96
	mtlr 0
	blr
.Lfunc_end5:
	.size	w1425_probe_add, .Lfunc_end5-.Lfunc_begin5
                                        # -- End function
	.globl	w1425_probe_equal               # -- Begin function w1425_probe_equal
	.p2align	2
	.type	w1425_probe_equal,@function
w1425_probe_equal:                      # @w1425_probe_equal
.Lfunc_begin6:
# %bb.0:
	mflr 0
	stwu 1, -160(1)
	stw 0, 164(1)
	lis 5, 511
	stw 15, 92(1)                           # 4-byte Folded Spill
	stw 16, 96(1)                           # 4-byte Folded Spill
	lwz 8, 8(3)
	lwz 9, 12(3)
	lwz 16, 8(4)
	lwz 15, 12(4)
	lwz 11, 20(3)
	sub	8, 16, 8
	lwz 12, 24(3)
	sub	9, 15, 9
	lwz 16, 20(4)
	lwz 15, 24(4)
	stw 17, 100(1)                          # 4-byte Folded Spill
	sub	11, 16, 11
	stw 25, 132(1)                          # 4-byte Folded Spill
	sub	12, 15, 12
	stw 28, 144(1)                          # 4-byte Folded Spill
	lwz 7, 4(3)
	lwz 28, 32(3)
	lwz 25, 36(3)
	lwz 17, 4(4)
	lwz 16, 32(4)
	lwz 15, 36(4)
	sub	7, 17, 7
	stw 19, 108(1)                          # 4-byte Folded Spill
	sub	28, 16, 28
	stw 21, 116(1)                          # 4-byte Folded Spill
	sub	25, 15, 25
	lwz 10, 16(3)
	lwz 21, 44(3)
	lwz 19, 48(3)
	lwz 17, 16(4)
	lwz 16, 44(4)
	lwz 15, 48(4)
	sub	10, 17, 10
	stw 20, 112(1)                          # 4-byte Folded Spill
	sub	21, 16, 21
	stw 22, 120(1)                          # 4-byte Folded Spill
	sub	19, 15, 19
	stw 29, 148(1)                          # 4-byte Folded Spill
	lwz 29, 28(3)
	lwz 20, 56(3)
	lwz 22, 60(3)
	lwz 17, 28(4)
	lwz 16, 56(4)
	lwz 15, 60(4)
	sub	29, 17, 29
	stw 23, 124(1)                          # 4-byte Folded Spill
	sub	20, 16, 20
	stw 26, 136(1)                          # 4-byte Folded Spill
	sub	22, 15, 22
	stw 27, 140(1)                          # 4-byte Folded Spill
	addi 20, 20, -4
	lwz 23, 40(3)
	addi 22, 22, -4
	lwz 26, 68(3)
	lwz 27, 72(3)
	lwz 17, 40(4)
	lwz 16, 68(4)
	lwz 15, 72(4)
	sub	23, 17, 23
	stw 18, 104(1)                          # 4-byte Folded Spill
	sub	26, 16, 26
	stw 24, 128(1)                          # 4-byte Folded Spill
	sub	27, 15, 27
	lwz 6, 0(3)
	addi 26, 26, -4
	lwz 18, 52(3)
	addi 27, 27, -4
	lwz 24, 64(3)
	lwz 0, 76(3)
	lwz 17, 52(4)
	lwz 3, 80(3)
	lwz 16, 80(4)
	sub	18, 17, 18
	lwz 15, 0(4)
	lwz 17, 64(4)
	sub	16, 16, 3
	ori 3, 5, 65535
	sub	5, 15, 6
	addi 6, 7, -4
	addi 7, 8, -4
	addi 8, 9, -4
	addi 9, 10, -4
	addis 6, 6, 2048
	addis 7, 7, 2048
	addi 10, 11, -4
	addi 11, 12, -4
	stw 6, 12(1)
	addis 6, 8, 2048
	stw 7, 16(1)
	addis 7, 9, 2048
	addi 12, 29, -4
	addi 29, 28, -4
	stw 6, 20(1)
	addis 6, 10, 2048
	stw 7, 24(1)
	addis 7, 11, 2048
	sub	24, 17, 24
	lwz 17, 76(4)
	addi 28, 25, -4
	addi 25, 23, -4
	stw 6, 28(1)
	addis 6, 12, 2048
	stw 7, 32(1)
	addis 7, 29, 2048
	addi 23, 21, -4
	addi 21, 19, -4
	stw 6, 36(1)
	addis 6, 28, 2048
	stw 7, 40(1)
	addis 7, 25, 2048
	addi 19, 18, -4
	stw 6, 44(1)
	addis 6, 23, 2048
	stw 7, 48(1)
	addis 7, 21, 2048
	addi 24, 24, -4
	stw 6, 52(1)
	addis 6, 19, 2048
	stw 7, 56(1)
	addis 7, 20, 2048
	sub	17, 17, 0
	stw 6, 60(1)
	addis 6, 22, 2048
	stw 7, 64(1)
	addis 7, 24, 2048
	addi 18, 17, -4
	addi 17, 16, -4
	stw 6, 68(1)
	addis 6, 26, 2048
	stw 7, 72(1)
	addis 7, 27, 2048
	stw 6, 76(1)
	addis 6, 18, 2048
	stw 7, 80(1)
	addis 7, 17, 128
	stw 6, 84(1)
	srwi 6, 7, 21
	add 5, 5, 6
	clrlwi	7, 7, 11
	addi 5, 5, -4
	addi 4, 1, 8
	stw 7, 88(1)
	addis 7, 5, 2048
	li 0, 20
	stw 7, 8(1)
	li 5, 0
	mr	6, 3
	mr	8, 4
	mtctr 0
.LBB6_1:                                # =>This Inner Loop Header: Depth=1
	lwzu 9, 4(8)
	srwi 10, 7, 25
	clrlwi	7, 7, 7
	stw 7, 0(4)
	add 4, 9, 10
	or 5, 7, 5
	stw 4, 0(8)
	and 6, 6, 7
	mr	7, 4
	mr	4, 8
	bdnz .LBB6_1
# %bb.2:
	lwz 4, 88(1)
	xor 3, 6, 3
	addi 28, 1, 8
	or 5, 4, 5
	xori 4, 4, 65535
	xoris 4, 4, 31
	or 3, 3, 4
	cntlzw	5, 5
	cntlzw	3, 3
	or 3, 5, 3
	srwi 29, 3, 5
	li 4, 0
	mr	3, 28
	li 5, 84
	bl memset@PLT
	#APP
	#NO_APP
	mr	3, 29
	lwz 29, 148(1)                          # 4-byte Folded Reload
	lwz 28, 144(1)                          # 4-byte Folded Reload
	lwz 27, 140(1)                          # 4-byte Folded Reload
	lwz 26, 136(1)                          # 4-byte Folded Reload
	lwz 25, 132(1)                          # 4-byte Folded Reload
	lwz 24, 128(1)                          # 4-byte Folded Reload
	lwz 23, 124(1)                          # 4-byte Folded Reload
	lwz 22, 120(1)                          # 4-byte Folded Reload
	lwz 21, 116(1)                          # 4-byte Folded Reload
	lwz 20, 112(1)                          # 4-byte Folded Reload
	lwz 19, 108(1)                          # 4-byte Folded Reload
	lwz 18, 104(1)                          # 4-byte Folded Reload
	lwz 17, 100(1)                          # 4-byte Folded Reload
	lwz 16, 96(1)                           # 4-byte Folded Reload
	lwz 15, 92(1)                           # 4-byte Folded Reload
	lwz 0, 164(1)
	addi 1, 1, 160
	mtlr 0
	blr
.Lfunc_end6:
	.size	w1425_probe_equal, .Lfunc_end6-.Lfunc_begin6
                                        # -- End function
	.p2align	2                               # -- Begin function p521_sc_csub_n
	.type	p521_sc_csub_n,@function
p521_sc_csub_n:                         # @p521_sc_csub_n
.Lfunc_begin7:
# %bb.0:
	stwu 1, -32(1)
	stw 29, 20(1)                           # 4-byte Folded Spill
	lis 6, 28359
	stw 5, 16(1)
	ori 0, 6, 39927
	lwz 7, 16(1)
	li 9, 0
	lwz 29, 4(4)
	lis 10, 17552
	srawi 8, 7, 31
	subfic 6, 7, 0
	subfze 5, 8
	addic 7, 7, -1
	lwz 12, 0(4)
	addme 8, 8
	addc 0, 29, 0
	and 29, 29, 7
	and 0, 0, 6
	addme 9, 9
	or 0, 0, 29
	srawi 9, 9, 31
	stw 0, 4(3)
	and 0, 12, 8
	addc 12, 12, 9
	ori 10, 10, 18658
	addze 9, 9
	addc 10, 12, 10
	and 10, 10, 5
	or 10, 10, 0
	stw 10, 0(3)
	addme 9, 9
	lwz 12, 12(4)
	srawi 9, 9, 31
	lis 11, 30307
	ori 11, 11, 47186
	addc 0, 12, 9
	addze 9, 9
	addc 11, 0, 11
	lwz 0, 8(4)
	and 12, 12, 7
	and 11, 11, 6
	addme 9, 9
	or 11, 11, 12
	srawi 9, 9, 31
	lis 29, -15286
	stw 11, 12(3)
	and 11, 0, 8
	addc 0, 0, 9
	ori 29, 29, 13896
	addze 9, 9
	addc 0, 0, 29
	and 0, 0, 5
	or 11, 0, 11
	stw 11, 8(3)
	addme 9, 9
	lwz 0, 20(4)
	srawi 9, 9, 31
	lis 10, 2294
	ori 10, 10, 23088
	addc 29, 0, 9
	addze 9, 9
	addc 10, 29, 10
	and 0, 0, 7
	and 10, 10, 6
	or 10, 10, 0
	lwz 0, 16(4)
	addme 9, 9
	srawi 9, 9, 31
	lis 12, -32717
	stw 10, 20(3)
	and 10, 0, 8
	addc 0, 0, 9
	ori 12, 12, 65208
	addze 9, 9
	addc 12, 0, 12
	and 12, 12, 5
	or 10, 12, 10
	stw 10, 16(3)
	addme 9, 9
	lwz 12, 28(4)
	lis 29, -20871
	srawi 9, 9, 31
	lis 11, 16592
	ori 10, 29, 30845
	addc 29, 12, 9
	ori 11, 11, 27029
	lwz 0, 24(4)
	addze 9, 9
	addc 11, 29, 11
	addme 9, 9
	and 12, 12, 7
	and 11, 11, 6
	srawi 9, 9, 31
	or 11, 11, 12
	addc 12, 0, 9
	addze 9, 9
	addc 10, 12, 10
	and 29, 0, 8
	and 10, 10, 5
	or 10, 10, 29
	stw 11, 28(3)
	addme 9, 9
	stw 10, 24(3)
	srawi 9, 9, 31
	lwz 10, 36(4)
	lwz 11, 32(4)
	addc 12, 10, 9
	addze 9, 9
	addic 12, 12, 1
	addme 9, 9
	addic 12, 12, 5
	addze 9, 9
	srawi 9, 9, 31
	and 0, 11, 8
	and 10, 10, 7
	and 12, 12, 6
	addc 11, 11, 9
	or 10, 12, 10
	addze 9, 9
	stw 10, 36(3)
	addic 10, 11, 1
	and 10, 10, 5
	or 10, 10, 0
	stw 10, 32(3)
	addme 9, 9
	lwz 10, 44(4)
	srawi 9, 9, 31
	lwz 11, 40(4)
	addc 12, 10, 9
	addze 9, 9
	addic 12, 12, 1
	addme 9, 9
	srawi 9, 9, 31
	and 0, 11, 8
	and 10, 10, 7
	and 12, 12, 6
	addc 11, 11, 9
	or 10, 12, 10
	addze 9, 9
	stw 10, 44(3)
	addic 10, 11, 1
	and 10, 10, 5
	or 10, 10, 0
	stw 10, 40(3)
	addme 9, 9
	lwz 10, 52(4)
	srawi 9, 9, 31
	lwz 11, 48(4)
	addc 12, 10, 9
	addze 9, 9
	addic 12, 12, 1
	addme 9, 9
	srawi 9, 9, 31
	and 0, 11, 8
	and 10, 10, 7
	and 12, 12, 6
	addc 11, 11, 9
	or 10, 12, 10
	addze 9, 9
	stw 10, 52(3)
	addic 10, 11, 1
	and 10, 10, 5
	or 10, 10, 0
	stw 10, 48(3)
	addme 9, 9
	lwz 10, 60(4)
	srawi 9, 9, 31
	lwz 11, 56(4)
	addc 12, 10, 9
	addze 9, 9
	addic 12, 12, 1
	addme 9, 9
	srawi 9, 9, 31
	and 10, 10, 7
	and 0, 11, 8
	and 12, 12, 6
	addc 11, 11, 9
	or 10, 12, 10
	addze 9, 9
	stw 10, 60(3)
	addic 10, 11, 1
	and 10, 10, 5
	or 10, 10, 0
	stw 10, 56(3)
	addme 9, 9
	lwz 10, 68(4)
	srawi 9, 9, 31
	lwz 4, 64(4)
	addc 11, 10, 9
	addze 9, 9
	and 7, 10, 7
	addic 10, 11, -511
	addme 9, 9
	srawi 9, 9, 31
	and 8, 4, 8
	add 4, 4, 9
	and 6, 10, 6
	and 4, 4, 5
	or 6, 6, 7
	or 4, 4, 8
	stw 6, 68(3)
	stw 4, 64(3)
	lwz 29, 20(1)                           # 4-byte Folded Reload
	addi 1, 1, 32
	blr
.Lfunc_end7:
	.size	p521_sc_csub_n, .Lfunc_end7-.Lfunc_begin7
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
