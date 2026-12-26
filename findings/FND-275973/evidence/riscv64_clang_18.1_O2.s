// riscv64_clang_18.1_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=riscv64-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - /home/marian/.hermes/cache/scratch/w1425/probe2.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe2.c
// rc=0
	.text
	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0"
	.file	"probe2.c"
	.globl	w1425_probe_seckey              # -- Begin function w1425_probe_seckey
	.p2align	1
	.type	w1425_probe_seckey,@function
w1425_probe_seckey:                     # @w1425_probe_seckey
# %bb.0:
	addi	sp, sp, -32
	sd	ra, 24(sp)                      # 8-byte Folded Spill
	sd	s0, 16(sp)                      # 8-byte Folded Spill
	mv	s0, a0
	sw	zero, 8(sp)
	addi	a2, sp, 8
	call	p521_scalar_set_b66
	lw	a0, 8(sp)
	ld	a1, 0(s0)
	ld	t0, 8(s0)
	ld	t1, 16(s0)
	ld	a6, 24(s0)
	snez	a7, a0
	or	a5, t0, a1
	or	a3, t1, a6
	or	a3, a3, a5
	ld	a5, 32(s0)
	ld	t3, 40(s0)
	ld	a2, 48(s0)
	ld	a4, 56(s0)
	ld	t2, 64(s0)
	or	a0, a5, t3
	or	a0, a0, a2
	or	a0, a0, a3
	or	a3, a4, t2
	or	a0, a0, a3
	srli	a3, a0, 32
	slli	a0, a0, 32
	srli	a0, a0, 32
	or	a0, a0, a3
	seqz	a0, a0
	or	a0, a7, a0
	sw	a0, 12(sp)
	lw	a0, 12(sp)
	addi	a0, a0, -1
	and	a1, a1, a0
	sd	a1, 0(s0)
	and	a1, a0, t0
	sd	a1, 8(s0)
	and	a1, a0, t1
	sd	a1, 16(s0)
	and	a1, a0, a6
	sd	a1, 24(s0)
	and	a5, a5, a0
	sd	a5, 32(s0)
	and	a1, a0, t3
	sd	a1, 40(s0)
	and	a2, a2, a0
	sd	a2, 48(s0)
	and	a4, a4, a0
	sd	a4, 56(s0)
	and	a0, a0, t2
	sd	a0, 64(s0)
	ld	ra, 24(sp)                      # 8-byte Folded Reload
	ld	s0, 16(sp)                      # 8-byte Folded Reload
	addi	sp, sp, 32
	ret
.Lfunc_end0:
	.size	w1425_probe_seckey, .Lfunc_end0-w1425_probe_seckey
                                        # -- End function
	.globl	w1425_probe_sz                  # -- Begin function w1425_probe_sz
	.p2align	1
	.type	w1425_probe_sz,@function
w1425_probe_sz:                         # @w1425_probe_sz
# %bb.0:
	ld	a1, 0(a0)
	ld	a2, 8(a0)
	ld	a3, 16(a0)
	ld	a4, 24(a0)
	or	a1, a1, a2
	or	a3, a3, a4
	or	a1, a1, a3
	ld	a2, 32(a0)
	ld	a3, 40(a0)
	ld	a4, 48(a0)
	ld	a5, 56(a0)
	ld	a0, 64(a0)
	or	a2, a2, a3
	or	a2, a2, a4
	or	a1, a1, a2
	or	a0, a0, a5
	or	a0, a0, a1
	srli	a1, a0, 32
	slli	a0, a0, 32
	srli	a0, a0, 32
	or	a0, a0, a1
	seqz	a0, a0
	ret
.Lfunc_end1:
	.size	w1425_probe_sz, .Lfunc_end1-w1425_probe_sz
                                        # -- End function
	.globl	w1425_probe_cmov                # -- Begin function w1425_probe_cmov
	.p2align	1
	.type	w1425_probe_cmov,@function
w1425_probe_cmov:                       # @w1425_probe_cmov
# %bb.0:
	addi	sp, sp, -16
	sw	a2, 12(sp)
	lw	a3, 12(sp)
	ld	a4, 0(a0)
	ld	a5, 0(a1)
	addi	a2, a3, -1
	neg	a3, a3
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 0(a0)
	ld	a4, 8(a0)
	ld	a5, 8(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 8(a0)
	ld	a4, 16(a0)
	ld	a5, 16(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 16(a0)
	ld	a4, 24(a0)
	ld	a5, 24(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 24(a0)
	ld	a4, 32(a0)
	ld	a5, 32(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 32(a0)
	ld	a4, 40(a0)
	ld	a5, 40(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 40(a0)
	ld	a4, 48(a0)
	ld	a5, 48(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 48(a0)
	ld	a4, 56(a0)
	ld	a5, 56(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 56(a0)
	ld	a4, 64(a0)
	ld	a1, 64(a1)
	and	a2, a2, a4
	and	a1, a1, a3
	or	a1, a1, a2
	sd	a1, 64(a0)
	addi	sp, sp, 16
	ret
.Lfunc_end2:
	.size	w1425_probe_cmov, .Lfunc_end2-w1425_probe_cmov
                                        # -- End function
	.globl	w1425_probe_setb66              # -- Begin function w1425_probe_setb66
	.p2align	1
	.type	w1425_probe_setb66,@function
w1425_probe_setb66:                     # @w1425_probe_setb66
# %bb.0:
	tail	p521_scalar_set_b66
.Lfunc_end3:
	.size	w1425_probe_setb66, .Lfunc_end3-w1425_probe_setb66
                                        # -- End function
	.section	.sdata,"aw",@progbits
	.p2align	3, 0x0                          # -- Begin function p521_scalar_set_b66
.LCPI4_0:
	.quad	-4940528924288850935            # 0xbb6fb71e91386409
.LCPI4_1:
	.quad	4302566813442262958             # 0x3bb5c9b8899c47ae
.LCPI4_2:
	.quad	9208736750959699408             # 0x7fcc0148f709a5d0
.LCPI4_3:
	.quad	5874531763869423211             # 0x51868783bf2f966b
.LCPI4_4:
	.quad	4940528924288850935             # 0x449048e16ec79bf7
.LCPI4_5:
	.quad	-4302566813442262959            # 0xc44a36477663b851
.LCPI4_6:
	.quad	-9208736750959699409            # 0x8033feb708f65a2f
.LCPI4_7:
	.quad	-5874531763869423212            # 0xae79787c40d06994
.LCPI4_8:
	.quad	-4302566813442262958            # 0xc44a36477663b852
.LCPI4_9:
	.quad	-9208736750959699408            # 0x8033feb708f65a30
.LCPI4_10:
	.quad	-5874531763869423211            # 0xae79787c40d06995
	.text
	.p2align	1
	.type	p521_scalar_set_b66,@function
p521_scalar_set_b66:                    # @p521_scalar_set_b66
# %bb.0:
	addi	sp, sp, -192
	sd	ra, 184(sp)                     # 8-byte Folded Spill
	sd	s0, 176(sp)                     # 8-byte Folded Spill
	sd	s1, 168(sp)                     # 8-byte Folded Spill
	sd	s2, 160(sp)                     # 8-byte Folded Spill
	sd	s3, 152(sp)                     # 8-byte Folded Spill
	li	a3, 0
	addi	t2, a1, 2
	mv	a6, sp
	li	a7, 64
.LBB4_1:                                # =>This Inner Loop Header: Depth=1
	xori	a5, a3, 56
	add	a5, a5, t2
	lbu	s0, 0(a5)
	lbu	t0, 1(a5)
	slli	t1, s0, 56
	lbu	a4, 2(a5)
	lbu	s0, 3(a5)
	slli	t0, t0, 48
	or	t0, t0, t1
	slli	a4, a4, 40
	slli	s0, s0, 32
	lbu	t1, 4(a5)
	or	a4, a4, s0
	lbu	s0, 5(a5)
	or	t0, t0, a4
	slli	t1, t1, 24
	lbu	a4, 6(a5)
	slli	s0, s0, 16
	or	s0, t1, s0
	lbu	a5, 7(a5)
	slli	a4, a4, 8
	or	a4, a4, s0
	or	a4, t0, a4
	or	a4, a4, a5
	add	a5, a6, a3
	addi	a3, a3, 8
	sd	a4, 0(a5)
	bne	a3, a7, .LBB4_1
# %bb.2:
	lbu	t3, 0(a1)
	lbu	a4, 1(a1)
	slli	a5, t3, 8
	or	t4, a5, a4
	sd	t4, 64(sp)
.Lpcrel_hi0:
	auipc	t1, %pcrel_hi(.LCPI4_0)
.Lpcrel_hi1:
	auipc	t0, %pcrel_hi(.LCPI4_1)
.Lpcrel_hi2:
	auipc	a7, %pcrel_hi(.LCPI4_2)
.Lpcrel_hi3:
	auipc	a6, %pcrel_hi(.LCPI4_3)
	beqz	a2, .LBB4_4
# %bb.3:
	ld	a4, 0(sp)
	ld	s0, %pcrel_lo(.Lpcrel_hi0)(t1)
	ld	a3, %pcrel_lo(.Lpcrel_hi1)(t0)
	ld	a5, 8(sp)
	sltu	a4, a4, s0
	or	a3, a3, a4
	ld	a4, %pcrel_lo(.Lpcrel_hi2)(a7)
	sltu	a3, a5, a3
	ld	a5, 16(sp)
	ld	s0, %pcrel_lo(.Lpcrel_hi3)(a6)
	or	a3, a3, a4
	ld	a4, 24(sp)
	sltu	a3, a5, a3
	add	s0, s0, a3
	sltu	a3, s0, a3
	sltu	a4, a4, s0
	or	t5, a4, a3
	ld	a4, 32(sp)
	ld	a5, 40(sp)
	ld	s0, 48(sp)
	ld	a3, 56(sp)
	addi	t5, t5, -6
	sltu	a4, a4, t5
	and	a5, a5, s0
	and	a3, a3, a5
	sltiu	a3, a3, -1
	or	a3, a3, a4
	addi	a4, a3, 511
	sltu	a3, a4, a3
	sltu	a4, t4, a4
	or	a3, a3, a4
	sltiu	a4, t3, 2
	and	a3, a3, a4
	xori	a3, a3, 1
	sw	a3, 0(a2)
.LBB4_4:
	li	a2, 0
	addi	t3, sp, 72
	li	t4, 64
.LBB4_5:                                # =>This Inner Loop Header: Depth=1
	xori	a4, a2, 56
	add	a4, a4, t2
	lbu	s0, 0(a4)
	lbu	t5, 1(a4)
	slli	s0, s0, 56
	lbu	a5, 2(a4)
	lbu	a3, 3(a4)
	slli	t5, t5, 48
	or	t5, t5, s0
	slli	a5, a5, 40
	slli	a3, a3, 32
	lbu	s0, 4(a4)
	or	a3, a3, a5
	lbu	a5, 5(a4)
	or	t5, t5, a3
	slli	s0, s0, 24
	lbu	a3, 6(a4)
	slli	a5, a5, 16
	or	a5, a5, s0
	lbu	a4, 7(a4)
	slli	a3, a3, 8
	or	a3, a3, a5
	or	a3, t5, a3
	or	a3, a3, a4
	add	a4, t3, a2
	addi	a2, a2, 8
	sd	a3, 0(a4)
	bne	a2, t4, .LBB4_5
# %bb.6:
	lbu	a2, 0(a1)
	lbu	a1, 1(a1)
	srli	a3, a2, 1
	slli	a2, a2, 63
.Lpcrel_hi4:
	auipc	a4, %pcrel_hi(.LCPI4_4)
	ld	t2, %pcrel_lo(.Lpcrel_hi4)(a4)
	srli	a2, a2, 55
	ld	a4, 72(sp)
	or	s1, a2, a1
	mul	a5, a3, t2
	mulhu	s0, a3, t2
	add	a2, a5, a4
	sltu	a4, a2, a5
.Lpcrel_hi5:
	auipc	a5, %pcrel_hi(.LCPI4_5)
	ld	a5, %pcrel_lo(.Lpcrel_hi5)(a5)
	sd	a2, 72(sp)
	ld	a1, 80(sp)
	add	a4, a4, s0
	mul	s0, a3, a5
	mulhu	a5, a3, a5
	add	a1, a1, s0
	sltu	s0, a1, s0
	add	t5, a1, a4
	sltu	a1, t5, a1
	sd	t5, 80(sp)
.Lpcrel_hi6:
	auipc	a4, %pcrel_hi(.LCPI4_6)
	ld	a4, %pcrel_lo(.Lpcrel_hi6)(a4)
	add	a5, a5, s0
	ld	s0, 88(sp)
	add	a1, a1, a5
	mul	a5, a3, a4
	mulhu	a4, a3, a4
	add	s0, s0, a5
	sltu	a5, s0, a5
	add	t4, s0, a1
	sltu	a1, t4, s0
	sd	t4, 88(sp)
.Lpcrel_hi7:
	auipc	s0, %pcrel_hi(.LCPI4_7)
	ld	s0, %pcrel_lo(.Lpcrel_hi7)(s0)
	add	a4, a4, a5
	ld	a5, 96(sp)
	add	a1, a1, a4
	mul	a4, a3, s0
	mulhu	s0, a3, s0
	add	a5, a5, a4
	sltu	a4, a5, a4
	add	t3, a5, a1
	sltu	a1, t3, a5
	sd	t3, 96(sp)
	add	a4, a4, s0
	ld	a5, 104(sp)
	add	a1, a1, a4
	slli	a4, a3, 2
	add	a3, a3, a4
	add	a5, a5, a3
	sltu	a3, a5, a3
	ld	a4, 112(sp)
	add	t6, a5, a1
	sltu	a5, t6, a5
	sd	t6, 104(sp)
	add	a3, a3, a4
	add	a5, a5, a3
	ld	a1, 120(sp)
	sltu	a4, a5, a4
	sd	a5, 112(sp)
	ld	a3, 128(sp)
	add	s3, a1, a4
	sltu	s0, s3, a1
	sd	s3, 120(sp)
	add	s2, a3, s0
	sltu	a1, s2, a3
	sd	s2, 128(sp)
	ld	a3, %pcrel_lo(.Lpcrel_hi0)(t1)
	add	t1, s1, a1
	ld	a1, %pcrel_lo(.Lpcrel_hi1)(t0)
	sd	t1, 136(sp)
	sltu	a3, a2, a3
	ld	s1, %pcrel_lo(.Lpcrel_hi2)(a7)
	or	a1, a1, a3
	ld	a3, %pcrel_lo(.Lpcrel_hi3)(a6)
	sltu	a1, t5, a1
	or	a1, a1, s1
	sltu	a1, t4, a1
	add	a3, a3, a1
	sltu	a1, a3, a1
	sltu	a3, t3, a3
	or	a1, a1, a3
	addi	a1, a1, -6
	sltu	a1, t6, a1
	and	a3, a5, s3
	and	a3, a3, s2
	sltiu	a3, a3, -1
	or	a1, a1, a3
	addi	a3, a1, 511
	sltu	a1, a3, a1
	sltu	a3, t1, a3
	or	a1, a1, a3
	xori	a1, a1, 1
	sw	a1, 148(sp)
	lw	a1, 148(sp)
	neg	a3, a1
	addi	a1, a1, -1
	add	t2, t2, a2
	sltu	s1, t2, a2
	addi	a4, s1, -1
	and	a2, a2, a1
	and	s0, a3, t2
	or	a2, a2, s0
	sd	a2, 0(a0)
.Lpcrel_hi8:
	auipc	a2, %pcrel_hi(.LCPI4_8)
	ld	a2, %pcrel_lo(.Lpcrel_hi8)(a2)
	add	s1, a4, t5
	sltu	s0, s1, a4
	add	a4, a4, s0
	add	a2, a2, s1
	sltu	s1, a2, s1
	add	a4, a4, s1
	addi	a4, a4, -1
	srai	s0, a4, 63
	and	s1, a1, t5
	and	a2, a2, a3
	or	a2, a2, s1
	sd	a2, 8(a0)
.Lpcrel_hi9:
	auipc	a2, %pcrel_hi(.LCPI4_9)
	ld	a2, %pcrel_lo(.Lpcrel_hi9)(a2)
	add	a4, s0, t4
	sltu	s1, a4, s0
	add	s0, s0, s1
	add	a2, a2, a4
	sltu	a4, a2, a4
	add	a4, a4, s0
	addi	a4, a4, -1
	srai	s0, a4, 63
	and	s1, a1, t4
	and	a2, a2, a3
	or	a2, a2, s1
	sd	a2, 16(a0)
.Lpcrel_hi10:
	auipc	a2, %pcrel_hi(.LCPI4_10)
	ld	a2, %pcrel_lo(.Lpcrel_hi10)(a2)
	add	a4, s0, t3
	sltu	s1, a4, s0
	add	s0, s0, s1
	add	a2, a2, a4
	sltu	a4, a2, a4
	add	a4, a4, s0
	addi	a4, a4, -1
	srai	a4, a4, 63
	and	s1, a1, t3
	and	a2, a2, a3
	or	a2, a2, s1
	sd	a2, 24(a0)
	add	a2, a4, t6
	sltu	s1, a2, a4
	add	a4, a4, s1
	addi	s1, a2, 6
	sltu	a2, s1, a2
	add	a2, a2, a4
	addi	a2, a2, -1
	srai	a2, a2, 63
	and	a4, a1, t6
	and	s1, s1, a3
	or	a4, a4, s1
	sd	a4, 32(a0)
	add	a4, a5, a2
	sltu	s1, a4, a5
	add	a2, a2, s1
	addi	a4, a4, 1
	seqz	s1, a4
	add	a2, a2, s1
	addi	a2, a2, -1
	srai	a2, a2, 63
	and	a5, a5, a1
	and	a4, a4, a3
	or	a4, a4, a5
	sd	a4, 40(a0)
	add	a4, s3, a2
	sltu	a5, a4, s3
	add	a2, a2, a5
	addi	a4, a4, 1
	seqz	a5, a4
	add	a2, a2, a5
	addi	a2, a2, -1
	srai	a2, a2, 63
	and	a5, s3, a1
	and	a4, a4, a3
	or	a4, a4, a5
	sd	a4, 48(a0)
	add	a4, s2, a2
	sltu	a5, a4, s2
	add	a2, a2, a5
	addi	a4, a4, 1
	seqz	a5, a4
	add	a2, a2, a5
	addi	a2, a2, -1
	srai	a2, a2, 63
	and	a5, s2, a1
	and	a4, a4, a3
	or	a4, a4, a5
	sd	a4, 56(a0)
	add	a2, a2, t1
	addi	a2, a2, -511
	and	a1, t1, a1
	and	a2, a2, a3
	or	a1, a1, a2
	sd	a1, 64(a0)
	addi	a0, sp, 72
	li	a2, 72
	addi	s0, sp, 72
	li	a1, 0
	call	memset
	#APP
	#NO_APP
	mv	a0, sp
	li	a2, 72
	mv	s0, sp
	li	a1, 0
	call	memset
	#APP
	#NO_APP
	ld	ra, 184(sp)                     # 8-byte Folded Reload
	ld	s0, 176(sp)                     # 8-byte Folded Reload
	ld	s1, 168(sp)                     # 8-byte Folded Reload
	ld	s2, 160(sp)                     # 8-byte Folded Reload
	ld	s3, 152(sp)                     # 8-byte Folded Reload
	addi	sp, sp, 192
	ret
.Lfunc_end4:
	.size	p521_scalar_set_b66, .Lfunc_end4-p521_scalar_set_b66
                                        # -- End function
	.section	.sdata,"aw",@progbits
	.p2align	3, 0x0                          # -- Begin function w1425_probe_add
.LCPI5_0:
	.quad	-4940528924288850935            # 0xbb6fb71e91386409
.LCPI5_1:
	.quad	4302566813442262958             # 0x3bb5c9b8899c47ae
.LCPI5_2:
	.quad	9208736750959699408             # 0x7fcc0148f709a5d0
.LCPI5_3:
	.quad	5874531763869423211             # 0x51868783bf2f966b
.LCPI5_4:
	.quad	4940528924288850935             # 0x449048e16ec79bf7
.LCPI5_5:
	.quad	-4302566813442262958            # 0xc44a36477663b852
.LCPI5_6:
	.quad	-9208736750959699408            # 0x8033feb708f65a30
.LCPI5_7:
	.quad	-5874531763869423211            # 0xae79787c40d06995
	.text
	.globl	w1425_probe_add
	.p2align	1
	.type	w1425_probe_add,@function
w1425_probe_add:                        # @w1425_probe_add
# %bb.0:
	addi	sp, sp, -112
	sd	ra, 104(sp)                     # 8-byte Folded Spill
	sd	s0, 96(sp)                      # 8-byte Folded Spill
	sd	s1, 88(sp)                      # 8-byte Folded Spill
	sd	s2, 80(sp)                      # 8-byte Folded Spill
	ld	a4, 0(a1)
	ld	a3, 0(a2)
	add	a4, a4, a3
	ld	a5, 8(a1)
	sltu	a3, a4, a3
	ld	a7, 8(a2)
	sd	a4, 0(sp)
	add	a3, a3, a5
	sltu	a5, a3, a5
	add	a7, a7, a3
	sltu	a3, a7, a3
	ld	s1, 16(a1)
	add	a3, a3, a5
	ld	a5, 16(a2)
	sd	a7, 8(sp)
	add	s1, s1, a3
	sltu	s0, s1, a3
	add	t2, s1, a5
	sltu	a5, t2, s1
	ld	s1, 24(a1)
	add	s0, s0, a5
	ld	a3, 24(a2)
	sd	t2, 16(sp)
	add	a5, s0, s1
	sltu	s0, a5, s0
	add	s1, a5, a3
	sltu	a3, s1, a5
	ld	a5, 32(a1)
	add	a3, a3, s0
	ld	s0, 32(a2)
	sd	s1, 24(sp)
	add	a5, a5, a3
	sltu	a3, a5, a3
	add	t3, a5, s0
	sltu	a5, t3, a5
	ld	s0, 40(a1)
	add	a3, a3, a5
	ld	a5, 40(a2)
	sd	t3, 32(sp)
	add	s0, s0, a3
	sltu	a3, s0, a3
	add	t4, s0, a5
	sltu	s0, t4, s0
	ld	a5, 48(a1)
	add	a3, a3, s0
	ld	t0, 48(a2)
	sd	t4, 40(sp)
	add	a5, a5, a3
	sltu	a3, a5, a3
	add	t0, t0, a5
	sltu	a5, t0, a5
	ld	s0, 56(a1)
	add	a3, a3, a5
	ld	a6, 56(a2)
	sd	t0, 48(sp)
	add	s0, s0, a3
	sltu	a3, s0, a3
	add	a6, a6, s0
	ld	a1, 64(a1)
	ld	a2, 64(a2)
	sltu	a5, a6, s0
	add	a3, a3, a5
	sd	a6, 56(sp)
	add	a1, a1, a2
.Lpcrel_hi11:
	auipc	a2, %pcrel_hi(.LCPI5_0)
	ld	a2, %pcrel_lo(.Lpcrel_hi11)(a2)
.Lpcrel_hi12:
	auipc	a5, %pcrel_hi(.LCPI5_1)
	ld	a5, %pcrel_lo(.Lpcrel_hi12)(a5)
	add	t1, a1, a3
	sd	t1, 64(sp)
	sltu	a1, a4, a2
	or	a1, a1, a5
.Lpcrel_hi13:
	auipc	a2, %pcrel_hi(.LCPI5_2)
	ld	a2, %pcrel_lo(.Lpcrel_hi13)(a2)
.Lpcrel_hi14:
	auipc	a3, %pcrel_hi(.LCPI5_3)
	ld	a3, %pcrel_lo(.Lpcrel_hi14)(a3)
	sltu	a1, a7, a1
	or	a1, a1, a2
	sltu	a1, t2, a1
	add	a3, a3, a1
	sltu	a1, a3, a1
	sltu	a2, s1, a3
	or	a1, a1, a2
	addi	a1, a1, -6
	sltu	a1, t3, a1
	and	a2, t4, t0
	and	a2, a2, a6
	sltiu	a2, a2, -1
	or	a1, a1, a2
	addi	a2, a1, 511
	sltu	a3, t1, a2
	sltu	a1, a2, a1
	or	a1, a1, a3
	xori	s2, a1, 1
	sw	s2, 76(sp)
	lw	a1, 76(sp)
.Lpcrel_hi15:
	auipc	a2, %pcrel_hi(.LCPI5_4)
	ld	a3, %pcrel_lo(.Lpcrel_hi15)(a2)
	neg	a2, a1
	addi	a1, a1, -1
	add	a3, a3, a4
	sltu	a5, a3, a4
	addi	a5, a5, -1
	and	a4, a4, a1
	and	a3, a3, a2
	or	a3, a3, a4
	sd	a3, 0(a0)
.Lpcrel_hi16:
	auipc	a3, %pcrel_hi(.LCPI5_5)
	ld	a3, %pcrel_lo(.Lpcrel_hi16)(a3)
	add	a4, a5, a7
	sltu	s0, a4, a5
	add	a5, a5, s0
	add	a3, a3, a4
	sltu	a4, a3, a4
	add	a4, a4, a5
	addi	a4, a4, -1
	srai	a4, a4, 63
	and	a5, a1, a7
	and	a3, a3, a2
	or	a3, a3, a5
	sd	a3, 8(a0)
.Lpcrel_hi17:
	auipc	a3, %pcrel_hi(.LCPI5_6)
	ld	a3, %pcrel_lo(.Lpcrel_hi17)(a3)
	add	a5, t2, a4
	sltu	s0, a5, t2
	add	a4, a4, s0
	add	a3, a3, a5
	sltu	a5, a3, a5
	add	a4, a4, a5
	addi	a4, a4, -1
	srai	a4, a4, 63
	and	a5, a1, t2
	and	a3, a3, a2
	or	a3, a3, a5
	sd	a3, 16(a0)
.Lpcrel_hi18:
	auipc	a3, %pcrel_hi(.LCPI5_7)
	ld	a3, %pcrel_lo(.Lpcrel_hi18)(a3)
	add	a5, s1, a4
	sltu	s0, a5, s1
	add	a4, a4, s0
	add	a3, a3, a5
	sltu	a5, a3, a5
	add	a4, a4, a5
	addi	a4, a4, -1
	srai	a4, a4, 63
	and	s1, s1, a1
	and	a3, a3, a2
	or	a3, a3, s1
	sd	a3, 24(a0)
	add	a3, t3, a4
	sltu	a5, a3, t3
	add	a4, a4, a5
	addi	a5, a3, 6
	sltu	a3, a5, a3
	add	a3, a3, a4
	addi	a3, a3, -1
	srai	a3, a3, 63
	and	a4, a1, t3
	and	a5, a5, a2
	or	a4, a4, a5
	sd	a4, 32(a0)
	add	a4, t4, a3
	sltu	a5, a4, t4
	add	a3, a3, a5
	addi	a4, a4, 1
	seqz	a5, a4
	add	a3, a3, a5
	addi	a3, a3, -1
	srai	a3, a3, 63
	and	a5, a1, t4
	and	a4, a4, a2
	or	a4, a4, a5
	sd	a4, 40(a0)
	add	a4, t0, a3
	sltu	a5, a4, t0
	add	a3, a3, a5
	addi	a4, a4, 1
	seqz	a5, a4
	add	a3, a3, a5
	addi	a3, a3, -1
	srai	a3, a3, 63
	and	a5, a1, t0
	and	a4, a4, a2
	or	a4, a4, a5
	sd	a4, 48(a0)
	add	a4, a6, a3
	sltu	a5, a4, a6
	add	a3, a3, a5
	addi	a4, a4, 1
	seqz	a5, a4
	add	a3, a3, a5
	addi	a3, a3, -1
	srai	a3, a3, 63
	and	a5, a1, a6
	and	a4, a4, a2
	or	a4, a4, a5
	sd	a4, 56(a0)
	add	a3, a3, t1
	addi	a3, a3, -511
	and	a1, a1, t1
	and	a2, a2, a3
	or	a1, a1, a2
	sd	a1, 64(a0)
	mv	a0, sp
	li	a2, 72
	mv	s0, sp
	li	a1, 0
	call	memset
	#APP
	#NO_APP
	mv	a0, s2
	ld	ra, 104(sp)                     # 8-byte Folded Reload
	ld	s0, 96(sp)                      # 8-byte Folded Reload
	ld	s1, 88(sp)                      # 8-byte Folded Reload
	ld	s2, 80(sp)                      # 8-byte Folded Reload
	addi	sp, sp, 112
	ret
.Lfunc_end5:
	.size	w1425_probe_add, .Lfunc_end5-w1425_probe_add
                                        # -- End function
	.globl	w1425_probe_equal               # -- Begin function w1425_probe_equal
	.p2align	1
	.type	w1425_probe_equal,@function
w1425_probe_equal:                      # @w1425_probe_equal
# %bb.0:
	addi	sp, sp, -80
	sd	s0, 72(sp)                      # 8-byte Folded Spill
	sd	s1, 64(sp)                      # 8-byte Folded Spill
	sd	s2, 56(sp)                      # 8-byte Folded Spill
	sd	s3, 48(sp)                      # 8-byte Folded Spill
	sd	s4, 40(sp)                      # 8-byte Folded Spill
	sd	s5, 32(sp)                      # 8-byte Folded Spill
	sd	s6, 24(sp)                      # 8-byte Folded Spill
	sd	s7, 16(sp)                      # 8-byte Folded Spill
	sd	s8, 8(sp)                       # 8-byte Folded Spill
	ld	a3, 0(a0)
	ld	t4, 8(a0)
	ld	t3, 16(a0)
	ld	t2, 24(a0)
	ld	a7, 32(a0)
	ld	t0, 40(a0)
	ld	t1, 48(a0)
	ld	a6, 56(a0)
	ld	a0, 64(a0)
	ld	a2, 0(a1)
	ld	a5, 8(a1)
	ld	a4, 16(a1)
	ld	t5, 24(a1)
	ld	t6, 32(a1)
	ld	s0, 64(a1)
	ld	s6, 40(a1)
	ld	s2, 48(a1)
	ld	s3, 56(a1)
	sub	s0, s0, a0
	li	a0, -97
	srli	a0, a0, 5
	add	s0, s0, a0
	srli	a1, s0, 57
	li	s4, -1
	srli	s7, s4, 7
	and	s5, s0, s7
	sub	a2, a2, a3
	li	a3, -49
	srli	a3, a3, 4
	add	a2, a2, a3
	add	s8, a2, a1
	srli	a2, s8, 58
	sub	a5, a5, t4
	add	a5, a5, a3
	add	t4, a5, a2
	srli	a5, t4, 58
	sub	a4, a4, t3
	add	a4, a4, a3
	add	t3, a4, a5
	or	a1, t4, s8
	srli	a4, t3, 58
	sub	s1, t5, t2
	add	s1, s1, a3
	add	a4, a4, s1
	or	a1, a1, t3
	srli	s1, a4, 58
	sub	a0, t6, a7
	add	a0, a0, a3
	add	a0, a0, s1
	or	a1, a1, a4
	srli	s1, a0, 58
	sub	s0, s6, t0
	add	s0, s0, a3
	add	s0, s0, s1
	or	a1, a1, a0
	srli	s1, s0, 58
	sub	a2, s2, t1
	add	a2, a2, a3
	add	a2, a2, s1
	or	a7, a1, s0
	srli	s1, a2, 58
	sub	a1, s3, a6
	add	a1, a1, a3
	add	s1, s1, a1
	or	a3, a7, a2
	srli	a1, s1, 58
	add	a1, a1, s5
	or	a3, a3, s1
	srli	a5, s4, 6
	and	a6, a3, a5
	and	a3, s8, t4
	and	a3, a3, t3
	and	a3, a3, a4
	and	a0, a0, a3
	and	a0, a0, s0
	and	a0, a0, a2
	and	a0, a0, a5
	and	a0, a0, s1
	or	a2, a6, a1
	seqz	a2, a2
	xor	a0, a0, a5
	xor	a1, a1, s7
	or	a0, a0, a1
	seqz	a0, a0
	or	a0, a0, a2
	ld	s0, 72(sp)                      # 8-byte Folded Reload
	ld	s1, 64(sp)                      # 8-byte Folded Reload
	ld	s2, 56(sp)                      # 8-byte Folded Reload
	ld	s3, 48(sp)                      # 8-byte Folded Reload
	ld	s4, 40(sp)                      # 8-byte Folded Reload
	ld	s5, 32(sp)                      # 8-byte Folded Reload
	ld	s6, 24(sp)                      # 8-byte Folded Reload
	ld	s7, 16(sp)                      # 8-byte Folded Reload
	ld	s8, 8(sp)                       # 8-byte Folded Reload
	addi	sp, sp, 80
	ret
.Lfunc_end6:
	.size	w1425_probe_equal, .Lfunc_end6-w1425_probe_equal
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
