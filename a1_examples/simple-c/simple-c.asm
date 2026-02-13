
simple-c:     file format elf32-littleriscv


Disassembly of section .init:

00000000 <_start>:
    .extern __stack_init      # address of the initial top of C call stack (calculated externally 
                              # by linker)

	.globl _start
_start:                       # this is where CPU starts executing instructions after reset / power-on
	la sp,__stack_init        # initialise sp (with the value that points to the last word of RAM)
   0:	00200117          	auipc	sp,0x200
   4:	ffc10113          	addi	sp,sp,-4 # 1ffffc <__stack_init>
	li a0,0                   # populate optional main() parameters with dummy values (just in case)
   8:	00000513          	li	a0,0
	li a1,0
   c:	00000593          	li	a1,0
	li a2,0
  10:	00000613          	li	a2,0
	jal main                  # call C main() function
  14:	064000ef          	jal	ra,78 <main>

00000018 <exit>:
exit:
	j exit                    # keep looping forever after main() returns
  18:	0000006f          	j	18 <exit>

Disassembly of section .text:

0000001c <putchar>:
 */

#define CONSOLE_DATA  (*(volatile int*)0xFFFF0010)

void putchar(int c) {
    CONSOLE_DATA = c;
  1c:	ffff07b7          	lui	a5,0xffff0
  20:	00a7a823          	sw	a0,16(a5) # ffff0010 <__stack_init+0xffdf0014>
}
  24:	00008067          	ret

00000028 <puts>:

void puts(const char *s) {
    while (*s != '\0') {
  28:	00054783          	lbu	a5,0(a0)
  2c:	00078c63          	beqz	a5,44 <puts+0x1c>
    CONSOLE_DATA = c;
  30:	ffff0737          	lui	a4,0xffff0
  34:	00f72823          	sw	a5,16(a4) # ffff0010 <__stack_init+0xffdf0014>
        putchar(*s);
        s++;
  38:	00150513          	addi	a0,a0,1
    while (*s != '\0') {
  3c:	00054783          	lbu	a5,0(a0)
  40:	fe079ae3          	bnez	a5,34 <puts+0xc>
    }
}
  44:	00008067          	ret

00000048 <calc>:
int calc(char *studNum)
{
	int sums = 0;
	int i = 0;
	while (i < 8)
  48:	00850693          	addi	a3,a0,8
	int sums = 0;
  4c:	00000713          	li	a4,0
		{
		sums += studNum[i] - '0';
  50:	00054783          	lbu	a5,0(a0)
  54:	fd078793          	addi	a5,a5,-48
  58:	00f70733          	add	a4,a4,a5
	while (i < 8)
  5c:	00150513          	addi	a0,a0,1
  60:	fed518e3          	bne	a0,a3,50 <calc+0x8>
		i++;
		}
	return sums / 8;
  64:	41f75513          	srai	a0,a4,0x1f
  68:	00757513          	andi	a0,a0,7
  6c:	00e50533          	add	a0,a0,a4
	}
  70:	40355513          	srai	a0,a0,0x3
  74:	00008067          	ret

00000078 <main>:


int main(void) {
  78:	fe010113          	addi	sp,sp,-32
  7c:	00112e23          	sw	ra,28(sp)
    const char string[1] = {(calc("24702859"))};
  80:	00000517          	auipc	a0,0x0
  84:	02850513          	addi	a0,a0,40 # a8 <main+0x30>
  88:	fc1ff0ef          	jal	ra,48 <calc>
  8c:	00a10623          	sb	a0,12(sp)
    puts(string);
  90:	00c10513          	addi	a0,sp,12
  94:	f95ff0ef          	jal	ra,28 <puts>
}
  98:	00000513          	li	a0,0
  9c:	01c12083          	lw	ra,28(sp)
  a0:	02010113          	addi	sp,sp,32
  a4:	00008067          	ret
