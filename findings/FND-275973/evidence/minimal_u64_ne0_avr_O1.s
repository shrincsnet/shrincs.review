// minimal_u64_ne0_avr_O1
// compiler: avr-gcc (GCC) 7.3.0
// cmd: avr-gcc -mmcu=atmega328p -O1 -S probe_minimal.c
	.file	"probe_minimal.c"
__SP_H__ = 0x3e
__SP_L__ = 0x3d
__SREG__ = 0x3f
__tmp_reg__ = 0
__zero_reg__ = 1
	.text
.global	h
	.type	h, @function
h:
/* prologue: function */
/* frame size = 0 */
/* stack size = 0 */
.L__stack_usage = 0
	ldi r30,lo8(1)
	ldi r31,0
	ldi r26,0
	call __cmpdi2_s8
	breq .L3
.L2:
	movw r24,r30
/* epilogue start */
	ret
.L3:
	ldi r31,0
	ldi r30,0
	rjmp .L2
	.size	h, .-h
.global	o
	.type	o, @function
o:
	push r16
	push r17
/* prologue: function */
/* frame size = 0 */
/* stack size = 2 */
.L__stack_usage = 2
	ldi r30,lo8(1)
	ldi r31,0
	ldi r26,0
	call __cmpdi2_s8
	breq .L6
.L5:
	movw r24,r30
	or r24,r16
	or r25,r17
/* epilogue start */
	pop r17
	pop r16
	ret
.L6:
	ldi r31,0
	ldi r30,0
	rjmp .L5
	.size	o, .-o
	.ident	"GCC: (GNU) 7.3.0"
