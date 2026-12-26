// minimal_u64_ne0_or1k_elf_gcc_13.2_O2
// compiler: or1k-elf-gcc (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0
// cmd: or1k-elf-gcc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc -isystem /home/marian/.local/share/cross-shims/or1k-elf/include -O2 -S probe_minimal.c
	.file	"probe_minimal.c"
	.section	.text
	.align 4
	.global	h
	.type	h, @function
h:
	l.or	r3, r3, r4
	l.movhi	r17, hi(0)
	l.sfne	r3, r17
	l.bnf	.L4
	l.ori	r11, r0, 1
	l.jr	r9
	 l.nop

.L4:
	l.jr	r9
	l.movhi	r11, hi(0)
	.size	h, .-h
	.align 4
	.global	o
	.type	o, @function
o:
	l.or	r3, r3, r4
	l.movhi	r17, hi(0)
	l.sfne	r3, r17
	l.bf	.L6
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L6:
	l.jr	r9
	l.or	r11, r11, r5
	.size	o, .-o
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
