
simple-asm:     file format elf32-littleriscv


Disassembly of section .text:

00000000 <halt-0x38>:
#
# This is a simple program written in RISC-V assembly language 

	.text            

	la t0, 0xffff0010         # TTY display output MMIO register
   0:	ffff02b7          	lui	t0,0xffff0
   4:	01028293          	addi	t0,t0,16 # ffff0010 <halt+0xfffeffd8>
	li t1, 0
   8:	00000313          	li	t1,0
	addi t1, t1, 2
   c:	00230313          	addi	t1,t1,2
	addi t1, t1, 4
  10:	00430313          	addi	t1,t1,4
	addi t1, t1, 7
  14:	00730313          	addi	t1,t1,7
	addi t1, t1, 0
  18:	00030313          	mv	t1,t1
	addi t1, t1, 2
  1c:	00230313          	addi	t1,t1,2
	addi t1, t1, 8
  20:	00830313          	addi	t1,t1,8
	addi t1, t1, 5
  24:	00530313          	addi	t1,t1,5
	addi t1, t1, 9
  28:	00930313          	addi	t1,t1,9
	li t2, 8
  2c:	00800393          	li	t2,8
	div t1, t1, t2
  30:	02734333          	div	t1,t1,t2
	sw t1, 0(t0)
  34:	0062a023          	sw	t1,0(t0)

00000038 <halt>:

halt:
	j halt                    # keep looping forever after program finishes
  38:	0000006f          	j	38 <halt>
