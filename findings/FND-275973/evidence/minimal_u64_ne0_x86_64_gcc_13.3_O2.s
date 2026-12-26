// minimal_u64_ne0_x86_64_gcc_13.3_O2
// compiler: gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0
// cmd: gcc-13 -O2 -S probe_minimal.c
	.file	"probe_minimal.c"
	.text
	.p2align 4
	.globl	h
	.type	h, @function
h:
.LFB0:
	.cfi_startproc
	endbr64
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	ret
	.cfi_endproc
.LFE0:
	.size	h, .-h
	.p2align 4
	.globl	o
	.type	o, @function
o:
.LFB1:
	.cfi_startproc
	endbr64
	xorl	%eax, %eax
	testq	%rdi, %rdi
	setne	%al
	orl	%esi, %eax
	ret
	.cfi_endproc
.LFE1:
	.size	o, .-o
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
