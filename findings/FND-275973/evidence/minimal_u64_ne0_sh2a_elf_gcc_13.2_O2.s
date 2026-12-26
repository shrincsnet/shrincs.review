// minimal_u64_ne0_sh2a_elf_gcc_13.2_O2
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m2a -O2 -S probe_minimal.c
	.file	"probe_minimal.c"
	.text
	.text
	.align 1
	.align 2
	.global	_h
	.type	_h, @function
_h:
	tst	r4,r4
	bf	.L2
	tst	r5,r5
.L2:
	rts	
	movrt	r0
	.size	_h, .-_h
	.align 1
	.align 2
	.global	_o
	.type	_o, @function
_o:
	tst	r4,r4
	bf	.L5
	tst	r5,r5
.L5:
	movrt	r0
	rts	
	or	r6,r0
	.size	_o, .-_o
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
