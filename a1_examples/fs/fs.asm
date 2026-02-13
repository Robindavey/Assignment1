
fs:     file format elf32-littleriscv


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
  14:	085010ef          	jal	ra,1898 <main>

00000018 <exit>:
exit:
	j exit                    # keep looping forever after main() returns
  18:	0000006f          	j	18 <exit>

Disassembly of section .text:

0000001c <strlen>:
 * Licensed under Creative Commons Attribution International License 4.0
 */

#include "fs.h"

int strlen(const char *s) {
      1c:	00050713          	mv	a4,a0
    int len = 0;
    while (s[len]) len++;
      20:	00054783          	lbu	a5,0(a0)
      24:	00078e63          	beqz	a5,40 <strlen+0x24>
    int len = 0;
      28:	00000513          	li	a0,0
    while (s[len]) len++;
      2c:	00150513          	addi	a0,a0,1
      30:	00a707b3          	add	a5,a4,a0
      34:	0007c783          	lbu	a5,0(a5)
      38:	fe079ae3          	bnez	a5,2c <strlen+0x10>
      3c:	00008067          	ret
    int len = 0;
      40:	00000513          	li	a0,0
    return len;
}
      44:	00008067          	ret

00000048 <strcmp>:

int strcmp(const char *s1, const char *s2) {
    while (*s1 && *s1 == *s2) {
      48:	00054783          	lbu	a5,0(a0)
      4c:	00078e63          	beqz	a5,68 <strcmp+0x20>
      50:	0005c703          	lbu	a4,0(a1)
      54:	00f71a63          	bne	a4,a5,68 <strcmp+0x20>
        s1++;
      58:	00150513          	addi	a0,a0,1
        s2++;
      5c:	00158593          	addi	a1,a1,1
    while (*s1 && *s1 == *s2) {
      60:	00054783          	lbu	a5,0(a0)
      64:	fe0796e3          	bnez	a5,50 <strcmp+0x8>
    }
    return (uint8_t)*s1 - (uint8_t)*s2;
      68:	0005c503          	lbu	a0,0(a1)
}
      6c:	40a78533          	sub	a0,a5,a0
      70:	00008067          	ret

00000074 <strcpy>:

void strcpy(char *dst, const char *src) {
    while ((*dst++ = *src++));
      74:	00158593          	addi	a1,a1,1
      78:	00150513          	addi	a0,a0,1
      7c:	fff5c783          	lbu	a5,-1(a1)
      80:	fef50fa3          	sb	a5,-1(a0)
      84:	fe0798e3          	bnez	a5,74 <strcpy>
}
      88:	00008067          	ret

0000008c <memset>:

void memset(void *dst, int c, uint32_t n) {
    uint8_t *d = (uint8_t*)dst;
    while (n--) *d++ = (uint8_t)c;
      8c:	00060a63          	beqz	a2,a0 <memset+0x14>
      90:	00c50633          	add	a2,a0,a2
      94:	00150513          	addi	a0,a0,1
      98:	feb50fa3          	sb	a1,-1(a0)
      9c:	fea61ce3          	bne	a2,a0,94 <memset+0x8>
}
      a0:	00008067          	ret

000000a4 <memcpy>:

void memcpy(void *dst, const void *src, uint32_t n) {
    uint8_t *d = (uint8_t*)dst;
    const uint8_t *s = (const uint8_t*)src;
    while (n--) *d++ = *s++;
      a4:	00060e63          	beqz	a2,c0 <memcpy+0x1c>
      a8:	00c50633          	add	a2,a0,a2
      ac:	00158593          	addi	a1,a1,1
      b0:	00150513          	addi	a0,a0,1
      b4:	fff5c783          	lbu	a5,-1(a1)
      b8:	fef50fa3          	sb	a5,-1(a0)
      bc:	fea618e3          	bne	a2,a0,ac <memcpy+0x8>
}
      c0:	00008067          	ret

000000c4 <putchar>:
#define va_end(ap)          __builtin_va_end(ap)

#define CONSOLE_DATA  (*(volatile uint32_t*)0xFFFF000C)

void putchar(int c) {
    CONSOLE_DATA = (uint32_t)c;
      c4:	ffff07b7          	lui	a5,0xffff0
      c8:	00a7a623          	sw	a0,12(a5) # ffff000c <__stack_init+0xffdf0010>
}
      cc:	00008067          	ret

000000d0 <puts>:

void puts(const char *s) {
    while (*s) {
      d0:	00054783          	lbu	a5,0(a0)
      d4:	00078c63          	beqz	a5,ec <puts+0x1c>
    CONSOLE_DATA = (uint32_t)c;
      d8:	ffff0737          	lui	a4,0xffff0
        putchar(*s++);
      dc:	00150513          	addi	a0,a0,1
    CONSOLE_DATA = (uint32_t)c;
      e0:	00f72623          	sw	a5,12(a4) # ffff000c <__stack_init+0xffdf0010>
    while (*s) {
      e4:	00054783          	lbu	a5,0(a0)
      e8:	fe079ae3          	bnez	a5,dc <puts+0xc>
    }
}
      ec:	00008067          	ret

000000f0 <put_uint>:

void put_uint(uint32_t n) {
    char buf[12];
    int i = 0;

    if (n == 0) {
      f0:	04050e63          	beqz	a0,14c <put_uint+0x5c>
void put_uint(uint32_t n) {
      f4:	ff010113          	addi	sp,sp,-16
      f8:	00000693          	li	a3,0
        putchar('0');
        return;
    }

    while (n > 0) {
        buf[i++] = '0' + (n % 10);
      fc:	00a00613          	li	a2,10
    while (n > 0) {
     100:	00900593          	li	a1,9
        buf[i++] = '0' + (n % 10);
     104:	00168693          	addi	a3,a3,1
     108:	00410793          	addi	a5,sp,4
     10c:	00d787b3          	add	a5,a5,a3
     110:	02c57733          	remu	a4,a0,a2
     114:	03070713          	addi	a4,a4,48
     118:	fee78fa3          	sb	a4,-1(a5)
        n /= 10;
     11c:	00050713          	mv	a4,a0
     120:	02c55533          	divu	a0,a0,a2
    while (n > 0) {
     124:	fee5e0e3          	bltu	a1,a4,104 <put_uint+0x14>
    }

    while (i > 0) {
     128:	00d05e63          	blez	a3,144 <put_uint+0x54>
     12c:	00410613          	addi	a2,sp,4
    CONSOLE_DATA = (uint32_t)c;
     130:	ffff06b7          	lui	a3,0xffff0
     134:	fff7c703          	lbu	a4,-1(a5)
     138:	00e6a623          	sw	a4,12(a3) # ffff000c <__stack_init+0xffdf0010>
    while (i > 0) {
     13c:	fff78793          	addi	a5,a5,-1
     140:	fef61ae3          	bne	a2,a5,134 <put_uint+0x44>
        putchar(buf[--i]);
    }
}
     144:	01010113          	addi	sp,sp,16
     148:	00008067          	ret
    CONSOLE_DATA = (uint32_t)c;
     14c:	ffff07b7          	lui	a5,0xffff0
     150:	03000713          	li	a4,48
     154:	00e7a623          	sw	a4,12(a5) # ffff000c <__stack_init+0xffdf0010>
        return;
     158:	00008067          	ret

0000015c <put_int>:

void put_int(int n) {
     15c:	ff010113          	addi	sp,sp,-16
     160:	00112623          	sw	ra,12(sp)
    if (n < 0) {
     164:	00054a63          	bltz	a0,178 <put_int+0x1c>
        putchar('-');
        n = -n;
    }
    put_uint((uint32_t)n);
     168:	f89ff0ef          	jal	ra,f0 <put_uint>
}
     16c:	00c12083          	lw	ra,12(sp)
     170:	01010113          	addi	sp,sp,16
     174:	00008067          	ret
    CONSOLE_DATA = (uint32_t)c;
     178:	ffff07b7          	lui	a5,0xffff0
     17c:	02d00713          	li	a4,45
     180:	00e7a623          	sw	a4,12(a5) # ffff000c <__stack_init+0xffdf0010>
        n = -n;
     184:	40a00533          	neg	a0,a0
     188:	fe1ff06f          	j	168 <put_int+0xc>

0000018c <put_hex>:

void put_hex(uint32_t n) {
     18c:	ff010113          	addi	sp,sp,-16
     190:	00112623          	sw	ra,12(sp)
     194:	00812423          	sw	s0,8(sp)
     198:	00050413          	mv	s0,a0
    static const char hex[] = "0123456789abcdef";
    int i;
    int started = 0;

    puts("0x");
     19c:	00002517          	auipc	a0,0x2
     1a0:	c9050513          	addi	a0,a0,-880 # 1e2c <hex.0+0x14>
     1a4:	f2dff0ef          	jal	ra,d0 <puts>
    int started = 0;
     1a8:	00000693          	li	a3,0

    for (i = 28; i >= 0; i -= 4) {
     1ac:	01c00713          	li	a4,28
        int digit = (n >> i) & 0xF;
        if (digit != 0 || started || i == 0) {
            putchar(hex[digit]);
     1b0:	00002517          	auipc	a0,0x2
     1b4:	c6850513          	addi	a0,a0,-920 # 1e18 <hex.0>
    CONSOLE_DATA = (uint32_t)c;
     1b8:	ffff05b7          	lui	a1,0xffff0
    for (i = 28; i >= 0; i -= 4) {
     1bc:	ffc00613          	li	a2,-4
     1c0:	01c0006f          	j	1dc <put_hex+0x50>
            putchar(hex[digit]);
     1c4:	00f507b3          	add	a5,a0,a5
    CONSOLE_DATA = (uint32_t)c;
     1c8:	0007c783          	lbu	a5,0(a5)
     1cc:	00f5a623          	sw	a5,12(a1) # ffff000c <__stack_init+0xffdf0010>
            started = 1;
     1d0:	00100693          	li	a3,1
    for (i = 28; i >= 0; i -= 4) {
     1d4:	ffc70713          	addi	a4,a4,-4
     1d8:	00c70e63          	beq	a4,a2,1f4 <put_hex+0x68>
        int digit = (n >> i) & 0xF;
     1dc:	00e457b3          	srl	a5,s0,a4
     1e0:	00f7f793          	andi	a5,a5,15
        if (digit != 0 || started || i == 0) {
     1e4:	00f6e6b3          	or	a3,a3,a5
     1e8:	fc069ee3          	bnez	a3,1c4 <put_hex+0x38>
     1ec:	fe0714e3          	bnez	a4,1d4 <put_hex+0x48>
     1f0:	fd5ff06f          	j	1c4 <put_hex+0x38>
        }
    }
}
     1f4:	00c12083          	lw	ra,12(sp)
     1f8:	00812403          	lw	s0,8(sp)
     1fc:	01010113          	addi	sp,sp,16
     200:	00008067          	ret

00000204 <printf>:

/* Simple printf implementation supporting %s, %d, %u, %x, %c, %% */
void printf(const char *fmt, ...) {
     204:	fb010113          	addi	sp,sp,-80
     208:	02112623          	sw	ra,44(sp)
     20c:	02812423          	sw	s0,40(sp)
     210:	02912223          	sw	s1,36(sp)
     214:	03212023          	sw	s2,32(sp)
     218:	01312e23          	sw	s3,28(sp)
     21c:	01412c23          	sw	s4,24(sp)
     220:	01512a23          	sw	s5,20(sp)
     224:	01612823          	sw	s6,16(sp)
     228:	02b12a23          	sw	a1,52(sp)
     22c:	02c12c23          	sw	a2,56(sp)
     230:	02d12e23          	sw	a3,60(sp)
     234:	04e12023          	sw	a4,64(sp)
     238:	04f12223          	sw	a5,68(sp)
     23c:	05012423          	sw	a6,72(sp)
     240:	05112623          	sw	a7,76(sp)
    va_list ap;
    va_start(ap, fmt);
     244:	03410793          	addi	a5,sp,52
     248:	00f12623          	sw	a5,12(sp)

    while (*fmt) {
     24c:	00054783          	lbu	a5,0(a0)
     250:	10078263          	beqz	a5,354 <printf+0x150>
        if (*fmt == '%') {
     254:	02500413          	li	s0,37
    CONSOLE_DATA = (uint32_t)c;
     258:	ffff04b7          	lui	s1,0xffff0
            fmt++;
            switch (*fmt) {
     25c:	07800a93          	li	s5,120
     260:	06200a13          	li	s4,98
     264:	01500993          	li	s3,21
     268:	00002917          	auipc	s2,0x2
     26c:	b5890913          	addi	s2,s2,-1192 # 1dc0 <main+0x528>
     270:	0b00006f          	j	320 <printf+0x11c>
     274:	0e078063          	beqz	a5,354 <printf+0x150>
     278:	08879263          	bne	a5,s0,2fc <printf+0xf8>
    CONSOLE_DATA = (uint32_t)c;
     27c:	0084a623          	sw	s0,12(s1) # ffff000c <__stack_init+0xffdf0010>
}
     280:	0940006f          	j	314 <printf+0x110>
                case 's':
                    puts(va_arg(ap, const char*));
     284:	00c12783          	lw	a5,12(sp)
     288:	00478713          	addi	a4,a5,4
     28c:	00e12623          	sw	a4,12(sp)
     290:	0007a503          	lw	a0,0(a5)
     294:	e3dff0ef          	jal	ra,d0 <puts>
                    break;
     298:	07c0006f          	j	314 <printf+0x110>
                case 'd':
                    put_int(va_arg(ap, int));
     29c:	00c12783          	lw	a5,12(sp)
     2a0:	00478713          	addi	a4,a5,4
     2a4:	00e12623          	sw	a4,12(sp)
     2a8:	0007a503          	lw	a0,0(a5)
     2ac:	eb1ff0ef          	jal	ra,15c <put_int>
                    break;
     2b0:	0640006f          	j	314 <printf+0x110>
                case 'u':
                    put_uint(va_arg(ap, uint32_t));
     2b4:	00c12783          	lw	a5,12(sp)
     2b8:	00478713          	addi	a4,a5,4
     2bc:	00e12623          	sw	a4,12(sp)
     2c0:	0007a503          	lw	a0,0(a5)
     2c4:	e2dff0ef          	jal	ra,f0 <put_uint>
                    break;
     2c8:	04c0006f          	j	314 <printf+0x110>
                case 'x':
                    put_hex(va_arg(ap, uint32_t));
     2cc:	00c12783          	lw	a5,12(sp)
     2d0:	00478713          	addi	a4,a5,4
     2d4:	00e12623          	sw	a4,12(sp)
     2d8:	0007a503          	lw	a0,0(a5)
     2dc:	eb1ff0ef          	jal	ra,18c <put_hex>
                    break;
     2e0:	0340006f          	j	314 <printf+0x110>
                case 'c':
                    putchar(va_arg(ap, int));
     2e4:	00c12783          	lw	a5,12(sp)
     2e8:	00478713          	addi	a4,a5,4
     2ec:	00e12623          	sw	a4,12(sp)
    CONSOLE_DATA = (uint32_t)c;
     2f0:	0007a783          	lw	a5,0(a5)
     2f4:	00f4a623          	sw	a5,12(s1)
}
     2f8:	01c0006f          	j	314 <printf+0x110>
    CONSOLE_DATA = (uint32_t)c;
     2fc:	0084a623          	sw	s0,12(s1)
     300:	00154783          	lbu	a5,1(a0)
     304:	00f4a623          	sw	a5,12(s1)
}
     308:	00c0006f          	j	314 <printf+0x110>
    CONSOLE_DATA = (uint32_t)c;
     30c:	00f4a623          	sw	a5,12(s1)
}
     310:	00050b13          	mv	s6,a0
                    break;
            }
        } else {
            putchar(*fmt);
        }
        fmt++;
     314:	001b0513          	addi	a0,s6,1
    while (*fmt) {
     318:	001b4783          	lbu	a5,1(s6)
     31c:	02078c63          	beqz	a5,354 <printf+0x150>
        if (*fmt == '%') {
     320:	fe8796e3          	bne	a5,s0,30c <printf+0x108>
            fmt++;
     324:	00150b13          	addi	s6,a0,1
            switch (*fmt) {
     328:	00154783          	lbu	a5,1(a0)
     32c:	fcfae8e3          	bltu	s5,a5,2fc <printf+0xf8>
     330:	f4fa72e3          	bgeu	s4,a5,274 <printf+0x70>
     334:	f9d78793          	addi	a5,a5,-99
     338:	0ff7f713          	andi	a4,a5,255
     33c:	fce9e0e3          	bltu	s3,a4,2fc <printf+0xf8>
     340:	00271793          	slli	a5,a4,0x2
     344:	012787b3          	add	a5,a5,s2
     348:	0007a783          	lw	a5,0(a5)
     34c:	012787b3          	add	a5,a5,s2
     350:	00078067          	jr	a5
    }
    va_end(ap);
}
     354:	02c12083          	lw	ra,44(sp)
     358:	02812403          	lw	s0,40(sp)
     35c:	02412483          	lw	s1,36(sp)
     360:	02012903          	lw	s2,32(sp)
     364:	01c12983          	lw	s3,28(sp)
     368:	01812a03          	lw	s4,24(sp)
     36c:	01412a83          	lw	s5,20(sp)
     370:	01012b03          	lw	s6,16(sp)
     374:	05010113          	addi	sp,sp,80
     378:	00008067          	ret

0000037c <block_read>:
/*
 * Block device operations
 */

int block_read(uint32_t block_num, void *buf) {
    BLOCK_MEM_ADDR = (uint32_t)buf;
     37c:	002007b7          	lui	a5,0x200
     380:	00b7a223          	sw	a1,4(a5) # 200004 <__stack_init+0x8>
    BLOCK_NUM = block_num;
     384:	00a7a423          	sw	a0,8(a5)
    BLOCK_CMD = CMD_READ;
     388:	00100713          	li	a4,1
     38c:	00e7a023          	sw	a4,0(a5)

    /* Wait for operation to complete */
    while (BLOCK_STATE == STATE_BUSY);
     390:	002006b7          	lui	a3,0x200
     394:	00c6a783          	lw	a5,12(a3) # 20000c <__stack_init+0x10>
     398:	fee78ee3          	beq	a5,a4,394 <block_read+0x18>

    if (BLOCK_STATE == STATE_ERROR) {
     39c:	002007b7          	lui	a5,0x200
     3a0:	00c7a503          	lw	a0,12(a5) # 20000c <__stack_init+0x10>
     3a4:	ffd50513          	addi	a0,a0,-3
     3a8:	00153513          	seqz	a0,a0
        return FS_ERR_IO;
    }
    return FS_OK;
}
     3ac:	40a00533          	neg	a0,a0
     3b0:	00008067          	ret

000003b4 <block_write>:

int block_write(uint32_t block_num, const void *buf) {
    BLOCK_MEM_ADDR = (uint32_t)buf;
     3b4:	002007b7          	lui	a5,0x200
     3b8:	00b7a223          	sw	a1,4(a5) # 200004 <__stack_init+0x8>
    BLOCK_NUM = block_num;
     3bc:	00a7a423          	sw	a0,8(a5)
    BLOCK_CMD = CMD_WRITE;
     3c0:	00200713          	li	a4,2
     3c4:	00e7a023          	sw	a4,0(a5)

    /* Wait for operation to complete */
    while (BLOCK_STATE == STATE_BUSY);
     3c8:	002006b7          	lui	a3,0x200
     3cc:	00100713          	li	a4,1
     3d0:	00c6a783          	lw	a5,12(a3) # 20000c <__stack_init+0x10>
     3d4:	fee78ee3          	beq	a5,a4,3d0 <block_write+0x1c>

    if (BLOCK_STATE == STATE_ERROR) {
     3d8:	002007b7          	lui	a5,0x200
     3dc:	00c7a503          	lw	a0,12(a5) # 20000c <__stack_init+0x10>
     3e0:	ffd50513          	addi	a0,a0,-3
     3e4:	00153513          	seqz	a0,a0
        return FS_ERR_IO;
    }
    return FS_OK;
}
     3e8:	40a00533          	neg	a0,a0
     3ec:	00008067          	ret

000003f0 <bitmap_get>:

/*
 * Bitmap operations for block allocation
 */

int bitmap_get(uint32_t block) {
     3f0:	ff010113          	addi	sp,sp,-16
     3f4:	00112623          	sw	ra,12(sp)
     3f8:	00812423          	sw	s0,8(sp)
     3fc:	00912223          	sw	s1,4(sp)
    uint32_t bitmap_block = sb.bitmap_start + (block / (BLOCK_SIZE * 8));
    uint32_t byte_offset = (block % (BLOCK_SIZE * 8)) / 8;
     400:	01451793          	slli	a5,a0,0x14
     404:	0177d413          	srli	s0,a5,0x17
    uint32_t bit_offset = block % 8;
     408:	00757493          	andi	s1,a0,7
    uint32_t bitmap_block = sb.bitmap_start + (block / (BLOCK_SIZE * 8));
     40c:	00c55513          	srli	a0,a0,0xc

    if (block_read(bitmap_block, block_buf) != FS_OK) {
     410:	00100597          	auipc	a1,0x100
     414:	df058593          	addi	a1,a1,-528 # 100200 <block_buf>
     418:	00100797          	auipc	a5,0x100
     41c:	bfc7a783          	lw	a5,-1028(a5) # 100014 <sb+0x14>
     420:	00f50533          	add	a0,a0,a5
     424:	f59ff0ef          	jal	ra,37c <block_read>
     428:	02051863          	bnez	a0,458 <bitmap_get+0x68>
        return -1;
    }

    return (block_buf[byte_offset] >> bit_offset) & 1;
     42c:	00100797          	auipc	a5,0x100
     430:	dd478793          	addi	a5,a5,-556 # 100200 <block_buf>
     434:	008787b3          	add	a5,a5,s0
     438:	0007c503          	lbu	a0,0(a5)
     43c:	40955533          	sra	a0,a0,s1
     440:	00157513          	andi	a0,a0,1
}
     444:	00c12083          	lw	ra,12(sp)
     448:	00812403          	lw	s0,8(sp)
     44c:	00412483          	lw	s1,4(sp)
     450:	01010113          	addi	sp,sp,16
     454:	00008067          	ret
        return -1;
     458:	fff00513          	li	a0,-1
     45c:	fe9ff06f          	j	444 <bitmap_get+0x54>

00000460 <bitmap_set>:

int bitmap_set(uint32_t block, int value) {
     460:	fe010113          	addi	sp,sp,-32
     464:	00112e23          	sw	ra,28(sp)
     468:	00812c23          	sw	s0,24(sp)
     46c:	00912a23          	sw	s1,20(sp)
     470:	01212823          	sw	s2,16(sp)
     474:	01312623          	sw	s3,12(sp)
     478:	00058993          	mv	s3,a1
    uint32_t bitmap_block = sb.bitmap_start + (block / (BLOCK_SIZE * 8));
     47c:	00c55913          	srli	s2,a0,0xc
     480:	00100797          	auipc	a5,0x100
     484:	b947a783          	lw	a5,-1132(a5) # 100014 <sb+0x14>
     488:	00f90933          	add	s2,s2,a5
    uint32_t byte_offset = (block % (BLOCK_SIZE * 8)) / 8;
     48c:	01451493          	slli	s1,a0,0x14
    uint32_t bit_offset = block % 8;
     490:	00757413          	andi	s0,a0,7

    if (block_read(bitmap_block, block_buf) != FS_OK) {
     494:	00100597          	auipc	a1,0x100
     498:	d6c58593          	addi	a1,a1,-660 # 100200 <block_buf>
     49c:	00090513          	mv	a0,s2
     4a0:	eddff0ef          	jal	ra,37c <block_read>
     4a4:	08051263          	bnez	a0,528 <bitmap_set+0xc8>
     4a8:	0174d493          	srli	s1,s1,0x17
        return FS_ERR_IO;
    }

    if (value) {
     4ac:	04098c63          	beqz	s3,504 <bitmap_set+0xa4>
        block_buf[byte_offset] |= (1 << bit_offset);
     4b0:	00100797          	auipc	a5,0x100
     4b4:	d5078793          	addi	a5,a5,-688 # 100200 <block_buf>
     4b8:	009787b3          	add	a5,a5,s1
     4bc:	00100513          	li	a0,1
     4c0:	00851433          	sll	s0,a0,s0
     4c4:	0007c503          	lbu	a0,0(a5)
     4c8:	00a46433          	or	s0,s0,a0
     4cc:	0ff47413          	andi	s0,s0,255
     4d0:	00100597          	auipc	a1,0x100
     4d4:	d3058593          	addi	a1,a1,-720 # 100200 <block_buf>
     4d8:	009584b3          	add	s1,a1,s1
     4dc:	00848023          	sb	s0,0(s1)
    } else {
        block_buf[byte_offset] &= ~(1 << bit_offset);
    }

    return block_write(bitmap_block, block_buf);
     4e0:	00090513          	mv	a0,s2
     4e4:	ed1ff0ef          	jal	ra,3b4 <block_write>
}
     4e8:	01c12083          	lw	ra,28(sp)
     4ec:	01812403          	lw	s0,24(sp)
     4f0:	01412483          	lw	s1,20(sp)
     4f4:	01012903          	lw	s2,16(sp)
     4f8:	00c12983          	lw	s3,12(sp)
     4fc:	02010113          	addi	sp,sp,32
     500:	00008067          	ret
        block_buf[byte_offset] &= ~(1 << bit_offset);
     504:	00100513          	li	a0,1
     508:	00851433          	sll	s0,a0,s0
     50c:	fff44413          	not	s0,s0
     510:	00100797          	auipc	a5,0x100
     514:	cf078793          	addi	a5,a5,-784 # 100200 <block_buf>
     518:	009787b3          	add	a5,a5,s1
     51c:	0007c503          	lbu	a0,0(a5)
     520:	00a47433          	and	s0,s0,a0
     524:	fadff06f          	j	4d0 <bitmap_set+0x70>
        return FS_ERR_IO;
     528:	fff00513          	li	a0,-1
     52c:	fbdff06f          	j	4e8 <bitmap_set+0x88>

00000530 <block_alloc>:
/*
 * Block allocation
 */

int block_alloc(void) {
    if (sb.free_blocks == 0) {
     530:	00100797          	auipc	a5,0x100
     534:	adc7a783          	lw	a5,-1316(a5) # 10000c <sb+0xc>
     538:	0a078e63          	beqz	a5,5f4 <block_alloc+0xc4>
int block_alloc(void) {
     53c:	ff010113          	addi	sp,sp,-16
     540:	00112623          	sw	ra,12(sp)
     544:	00812423          	sw	s0,8(sp)
     548:	00912223          	sw	s1,4(sp)
        return FS_ERR_NO_SPACE;
    }

    /* Search for a free block starting from data area */
    for (uint32_t b = sb.data_start; b < sb.total_blocks; b++) {
     54c:	00100797          	auipc	a5,0x100
     550:	ab478793          	addi	a5,a5,-1356 # 100000 <sb>
     554:	0247a403          	lw	s0,36(a5)
     558:	0047a783          	lw	a5,4(a5)
     55c:	0af47063          	bgeu	s0,a5,5fc <block_alloc+0xcc>
     560:	00100497          	auipc	s1,0x100
     564:	aa048493          	addi	s1,s1,-1376 # 100000 <sb>
        if (bitmap_get(b) == 0) {
     568:	00040513          	mv	a0,s0
     56c:	e85ff0ef          	jal	ra,3f0 <bitmap_get>
     570:	02050463          	beqz	a0,598 <block_alloc+0x68>
    for (uint32_t b = sb.data_start; b < sb.total_blocks; b++) {
     574:	00140413          	addi	s0,s0,1
     578:	0044a783          	lw	a5,4(s1)
     57c:	fef466e3          	bltu	s0,a5,568 <block_alloc+0x38>
            }
            return b;
        }
    }

    return FS_ERR_NO_SPACE;
     580:	ffc00513          	li	a0,-4
}
     584:	00c12083          	lw	ra,12(sp)
     588:	00812403          	lw	s0,8(sp)
     58c:	00412483          	lw	s1,4(sp)
     590:	01010113          	addi	sp,sp,16
     594:	00008067          	ret
            if (bitmap_set(b, 1) != FS_OK) {
     598:	00100593          	li	a1,1
     59c:	00040513          	mv	a0,s0
     5a0:	ec1ff0ef          	jal	ra,460 <bitmap_set>
     5a4:	06051063          	bnez	a0,604 <block_alloc+0xd4>
            sb.free_blocks--;
     5a8:	00100597          	auipc	a1,0x100
     5ac:	a5858593          	addi	a1,a1,-1448 # 100000 <sb>
     5b0:	00c5a783          	lw	a5,12(a1)
     5b4:	fff78793          	addi	a5,a5,-1
     5b8:	00f5a623          	sw	a5,12(a1)
            if (block_write(0, &sb) != FS_OK) {
     5bc:	df9ff0ef          	jal	ra,3b4 <block_write>
     5c0:	04051663          	bnez	a0,60c <block_alloc+0xdc>
            memset(block_buf, 0, BLOCK_SIZE);
     5c4:	20000613          	li	a2,512
     5c8:	00000593          	li	a1,0
     5cc:	00100517          	auipc	a0,0x100
     5d0:	c3450513          	addi	a0,a0,-972 # 100200 <block_buf>
     5d4:	ab9ff0ef          	jal	ra,8c <memset>
            if (block_write(b, block_buf) != FS_OK) {
     5d8:	00100597          	auipc	a1,0x100
     5dc:	c2858593          	addi	a1,a1,-984 # 100200 <block_buf>
     5e0:	00040513          	mv	a0,s0
     5e4:	dd1ff0ef          	jal	ra,3b4 <block_write>
     5e8:	02051663          	bnez	a0,614 <block_alloc+0xe4>
            return b;
     5ec:	00040513          	mv	a0,s0
     5f0:	f95ff06f          	j	584 <block_alloc+0x54>
        return FS_ERR_NO_SPACE;
     5f4:	ffc00513          	li	a0,-4
}
     5f8:	00008067          	ret
    return FS_ERR_NO_SPACE;
     5fc:	ffc00513          	li	a0,-4
     600:	f85ff06f          	j	584 <block_alloc+0x54>
                return FS_ERR_IO;
     604:	fff00513          	li	a0,-1
     608:	f7dff06f          	j	584 <block_alloc+0x54>
                return FS_ERR_IO;
     60c:	fff00513          	li	a0,-1
     610:	f75ff06f          	j	584 <block_alloc+0x54>
                return FS_ERR_IO;
     614:	fff00513          	li	a0,-1
     618:	f6dff06f          	j	584 <block_alloc+0x54>

0000061c <block_free>:

int block_free(uint32_t block) {
    if (block < sb.data_start || block >= sb.total_blocks) {
     61c:	00100797          	auipc	a5,0x100
     620:	a087a783          	lw	a5,-1528(a5) # 100024 <sb+0x24>
     624:	04f56463          	bltu	a0,a5,66c <block_free+0x50>
     628:	00100797          	auipc	a5,0x100
     62c:	9dc7a783          	lw	a5,-1572(a5) # 100004 <sb+0x4>
     630:	04f57263          	bgeu	a0,a5,674 <block_free+0x58>
int block_free(uint32_t block) {
     634:	ff010113          	addi	sp,sp,-16
     638:	00112623          	sw	ra,12(sp)
        return FS_ERR_INVALID;
    }

    if (bitmap_set(block, 0) != FS_OK) {
     63c:	00000593          	li	a1,0
     640:	e21ff0ef          	jal	ra,460 <bitmap_set>
     644:	02051c63          	bnez	a0,67c <block_free+0x60>
        return FS_ERR_IO;
    }

    sb.free_blocks++;
     648:	00100597          	auipc	a1,0x100
     64c:	9b858593          	addi	a1,a1,-1608 # 100000 <sb>
     650:	00c5a783          	lw	a5,12(a1)
     654:	00178793          	addi	a5,a5,1
     658:	00f5a623          	sw	a5,12(a1)
    return block_write(0, &sb);
     65c:	d59ff0ef          	jal	ra,3b4 <block_write>
}
     660:	00c12083          	lw	ra,12(sp)
     664:	01010113          	addi	sp,sp,16
     668:	00008067          	ret
        return FS_ERR_INVALID;
     66c:	ff800513          	li	a0,-8
     670:	00008067          	ret
     674:	ff800513          	li	a0,-8
}
     678:	00008067          	ret
        return FS_ERR_IO;
     67c:	fff00513          	li	a0,-1
     680:	fe1ff06f          	j	660 <block_free+0x44>

00000684 <inode_read>:
/* External references to global filesystem state */
extern struct superblock sb;
extern uint8_t block_buf[BLOCK_SIZE];


int inode_read(uint32_t ino, struct inode *ip) {
     684:	ff010113          	addi	sp,sp,-16
     688:	00112623          	sw	ra,12(sp)
     68c:	00812423          	sw	s0,8(sp)
     690:	00912223          	sw	s1,4(sp)
     694:	01212023          	sw	s2,0(sp)
    if (ino >= sb.total_inodes) {
     698:	00100797          	auipc	a5,0x100
     69c:	9707a783          	lw	a5,-1680(a5) # 100008 <sb+0x8>
     6a0:	06f57863          	bgeu	a0,a5,710 <inode_read+0x8c>
     6a4:	00058913          	mv	s2,a1
        return FS_ERR_INVALID;
    }

    uint32_t block = sb.inode_start + (ino / INODES_PER_BLOCK);
    uint32_t offset = (ino % INODES_PER_BLOCK) * INODE_SIZE;
     6a8:	00757713          	andi	a4,a0,7
     6ac:	00471793          	slli	a5,a4,0x4
     6b0:	40e787b3          	sub	a5,a5,a4
     6b4:	00279413          	slli	s0,a5,0x2
    uint32_t block = sb.inode_start + (ino / INODES_PER_BLOCK);
     6b8:	00355513          	srli	a0,a0,0x3

    if (block_read(block, block_buf) != FS_OK) {
     6bc:	00100597          	auipc	a1,0x100
     6c0:	b4458593          	addi	a1,a1,-1212 # 100200 <block_buf>
     6c4:	00100797          	auipc	a5,0x100
     6c8:	9587a783          	lw	a5,-1704(a5) # 10001c <sb+0x1c>
     6cc:	00f50533          	add	a0,a0,a5
     6d0:	cadff0ef          	jal	ra,37c <block_read>
     6d4:	00050493          	mv	s1,a0
     6d8:	04051063          	bnez	a0,718 <inode_read+0x94>
        return FS_ERR_IO;
    }

    memcpy(ip, block_buf + offset, INODE_SIZE);
     6dc:	03c00613          	li	a2,60
     6e0:	00100597          	auipc	a1,0x100
     6e4:	b2058593          	addi	a1,a1,-1248 # 100200 <block_buf>
     6e8:	008585b3          	add	a1,a1,s0
     6ec:	00090513          	mv	a0,s2
     6f0:	9b5ff0ef          	jal	ra,a4 <memcpy>
    return FS_OK;
}
     6f4:	00048513          	mv	a0,s1
     6f8:	00c12083          	lw	ra,12(sp)
     6fc:	00812403          	lw	s0,8(sp)
     700:	00412483          	lw	s1,4(sp)
     704:	00012903          	lw	s2,0(sp)
     708:	01010113          	addi	sp,sp,16
     70c:	00008067          	ret
        return FS_ERR_INVALID;
     710:	ff800493          	li	s1,-8
     714:	fe1ff06f          	j	6f4 <inode_read+0x70>
        return FS_ERR_IO;
     718:	fff00493          	li	s1,-1
     71c:	fd9ff06f          	j	6f4 <inode_read+0x70>

00000720 <inode_write>:

int inode_write(uint32_t ino, const struct inode *ip) {
    if (ino >= sb.total_inodes) {
     720:	00100797          	auipc	a5,0x100
     724:	8e87a783          	lw	a5,-1816(a5) # 100008 <sb+0x8>
     728:	08f57a63          	bgeu	a0,a5,7bc <inode_write+0x9c>
int inode_write(uint32_t ino, const struct inode *ip) {
     72c:	fe010113          	addi	sp,sp,-32
     730:	00112e23          	sw	ra,28(sp)
     734:	00812c23          	sw	s0,24(sp)
     738:	00912a23          	sw	s1,20(sp)
     73c:	01212823          	sw	s2,16(sp)
     740:	01312623          	sw	s3,12(sp)
     744:	00058913          	mv	s2,a1
        return FS_ERR_INVALID;
    }

    uint32_t block = sb.inode_start + (ino / INODES_PER_BLOCK);
     748:	00355493          	srli	s1,a0,0x3
     74c:	00100797          	auipc	a5,0x100
     750:	8d07a783          	lw	a5,-1840(a5) # 10001c <sb+0x1c>
     754:	00f484b3          	add	s1,s1,a5
    uint32_t offset = (ino % INODES_PER_BLOCK) * INODE_SIZE;
     758:	00757513          	andi	a0,a0,7
     75c:	00451793          	slli	a5,a0,0x4
     760:	40a78533          	sub	a0,a5,a0
     764:	00251413          	slli	s0,a0,0x2

    if (block_read(block, block_buf) != FS_OK) {
     768:	00100597          	auipc	a1,0x100
     76c:	a9858593          	addi	a1,a1,-1384 # 100200 <block_buf>
     770:	00048513          	mv	a0,s1
     774:	c09ff0ef          	jal	ra,37c <block_read>
     778:	04051663          	bnez	a0,7c4 <inode_write+0xa4>
        return FS_ERR_IO;
    }

    memcpy(block_buf + offset, ip, INODE_SIZE);
     77c:	00100997          	auipc	s3,0x100
     780:	a8498993          	addi	s3,s3,-1404 # 100200 <block_buf>
     784:	03c00613          	li	a2,60
     788:	00090593          	mv	a1,s2
     78c:	00898533          	add	a0,s3,s0
     790:	915ff0ef          	jal	ra,a4 <memcpy>
    return block_write(block, block_buf);
     794:	00098593          	mv	a1,s3
     798:	00048513          	mv	a0,s1
     79c:	c19ff0ef          	jal	ra,3b4 <block_write>
}
     7a0:	01c12083          	lw	ra,28(sp)
     7a4:	01812403          	lw	s0,24(sp)
     7a8:	01412483          	lw	s1,20(sp)
     7ac:	01012903          	lw	s2,16(sp)
     7b0:	00c12983          	lw	s3,12(sp)
     7b4:	02010113          	addi	sp,sp,32
     7b8:	00008067          	ret
        return FS_ERR_INVALID;
     7bc:	ff800513          	li	a0,-8
}
     7c0:	00008067          	ret
        return FS_ERR_IO;
     7c4:	fff00513          	li	a0,-1
     7c8:	fd9ff06f          	j	7a0 <inode_write+0x80>

000007cc <inode_alloc>:

int inode_alloc(void) {
    if (sb.free_inodes == 0) {
     7cc:	00100797          	auipc	a5,0x100
     7d0:	8447a783          	lw	a5,-1980(a5) # 100010 <sb+0x10>
     7d4:	08078e63          	beqz	a5,870 <inode_alloc+0xa4>
        return FS_ERR_NO_SPACE;
    }

    struct inode in;
    for (uint32_t i = 0; i < sb.total_inodes; i++) {
     7d8:	00100797          	auipc	a5,0x100
     7dc:	8307a783          	lw	a5,-2000(a5) # 100008 <sb+0x8>
     7e0:	08078c63          	beqz	a5,878 <inode_alloc+0xac>
int inode_alloc(void) {
     7e4:	fb010113          	addi	sp,sp,-80
     7e8:	04112623          	sw	ra,76(sp)
     7ec:	04812423          	sw	s0,72(sp)
     7f0:	04912223          	sw	s1,68(sp)
    for (uint32_t i = 0; i < sb.total_inodes; i++) {
     7f4:	00000413          	li	s0,0
     7f8:	00100497          	auipc	s1,0x100
     7fc:	80848493          	addi	s1,s1,-2040 # 100000 <sb>
        if (inode_read(i, &in) != FS_OK) {
     800:	00410593          	addi	a1,sp,4
     804:	00040513          	mv	a0,s0
     808:	e7dff0ef          	jal	ra,684 <inode_read>
     80c:	06051a63          	bnez	a0,880 <inode_alloc+0xb4>
            return FS_ERR_IO;
        }
        if (in.type == FT_FREE) {
     810:	00814783          	lbu	a5,8(sp)
     814:	00078c63          	beqz	a5,82c <inode_alloc+0x60>
    for (uint32_t i = 0; i < sb.total_inodes; i++) {
     818:	00140413          	addi	s0,s0,1
     81c:	0084a783          	lw	a5,8(s1)
     820:	fef460e3          	bltu	s0,a5,800 <inode_alloc+0x34>
            }
            return i;
        }
    }

    return FS_ERR_NO_SPACE;
     824:	ffc00513          	li	a0,-4
     828:	05c0006f          	j	884 <inode_alloc+0xb8>
            memset(&in, 0, INODE_SIZE);
     82c:	03c00613          	li	a2,60
     830:	00000593          	li	a1,0
     834:	00410513          	addi	a0,sp,4
     838:	855ff0ef          	jal	ra,8c <memset>
            if (inode_write(i, &in) != FS_OK) {
     83c:	00410593          	addi	a1,sp,4
     840:	00040513          	mv	a0,s0
     844:	eddff0ef          	jal	ra,720 <inode_write>
     848:	04051863          	bnez	a0,898 <inode_alloc+0xcc>
            sb.free_inodes--;
     84c:	000ff597          	auipc	a1,0xff
     850:	7b458593          	addi	a1,a1,1972 # 100000 <sb>
     854:	0105a783          	lw	a5,16(a1)
     858:	fff78793          	addi	a5,a5,-1
     85c:	00f5a823          	sw	a5,16(a1)
            if (block_write(0, &sb) != FS_OK) {
     860:	b55ff0ef          	jal	ra,3b4 <block_write>
     864:	02051e63          	bnez	a0,8a0 <inode_alloc+0xd4>
            return i;
     868:	00040513          	mv	a0,s0
     86c:	0180006f          	j	884 <inode_alloc+0xb8>
        return FS_ERR_NO_SPACE;
     870:	ffc00513          	li	a0,-4
     874:	00008067          	ret
    return FS_ERR_NO_SPACE;
     878:	ffc00513          	li	a0,-4
}
     87c:	00008067          	ret
            return FS_ERR_IO;
     880:	fff00513          	li	a0,-1
}
     884:	04c12083          	lw	ra,76(sp)
     888:	04812403          	lw	s0,72(sp)
     88c:	04412483          	lw	s1,68(sp)
     890:	05010113          	addi	sp,sp,80
     894:	00008067          	ret
                return FS_ERR_IO;
     898:	fff00513          	li	a0,-1
     89c:	fe9ff06f          	j	884 <inode_alloc+0xb8>
                return FS_ERR_IO;
     8a0:	fff00513          	li	a0,-1
     8a4:	fe1ff06f          	j	884 <inode_alloc+0xb8>

000008a8 <inode_free>:

int inode_free(uint32_t ino) {
     8a8:	fb010113          	addi	sp,sp,-80
     8ac:	04112623          	sw	ra,76(sp)
     8b0:	04812423          	sw	s0,72(sp)
     8b4:	04912223          	sw	s1,68(sp)
     8b8:	05212023          	sw	s2,64(sp)
     8bc:	00050913          	mv	s2,a0
    struct inode in;

    if (inode_read(ino, &in) != FS_OK) {
     8c0:	00410593          	addi	a1,sp,4
     8c4:	dc1ff0ef          	jal	ra,684 <inode_read>
     8c8:	06051e63          	bnez	a0,944 <inode_free+0x9c>
     8cc:	00c10413          	addi	s0,sp,12
     8d0:	04010493          	addi	s1,sp,64
     8d4:	00c0006f          	j	8e0 <inode_free+0x38>
        return FS_ERR_IO;
    }

    /* Free all data blocks */
    for (int i = 0; i < DIRECT_BLOCKS; i++) {
     8d8:	00240413          	addi	s0,s0,2
     8dc:	00940a63          	beq	s0,s1,8f0 <inode_free+0x48>
        if (in.blocks[i] != 0) {
     8e0:	00045503          	lhu	a0,0(s0)
     8e4:	fe050ae3          	beqz	a0,8d8 <inode_free+0x30>
            block_free(in.blocks[i]);
     8e8:	d35ff0ef          	jal	ra,61c <block_free>
     8ec:	fedff06f          	j	8d8 <inode_free+0x30>
        }
    }

    /* Mark inode as free */
    memset(&in, 0, INODE_SIZE);
     8f0:	03c00613          	li	a2,60
     8f4:	00000593          	li	a1,0
     8f8:	00410513          	addi	a0,sp,4
     8fc:	f90ff0ef          	jal	ra,8c <memset>
    in.type = FT_FREE;
     900:	00010423          	sb	zero,8(sp)

    if (inode_write(ino, &in) != FS_OK) {
     904:	00410593          	addi	a1,sp,4
     908:	00090513          	mv	a0,s2
     90c:	e15ff0ef          	jal	ra,720 <inode_write>
     910:	02051e63          	bnez	a0,94c <inode_free+0xa4>
        return FS_ERR_IO;
    }

    sb.free_inodes++;
     914:	000ff597          	auipc	a1,0xff
     918:	6ec58593          	addi	a1,a1,1772 # 100000 <sb>
     91c:	0105a783          	lw	a5,16(a1)
     920:	00178793          	addi	a5,a5,1
     924:	00f5a823          	sw	a5,16(a1)
    return block_write(0, &sb);
     928:	a8dff0ef          	jal	ra,3b4 <block_write>
}
     92c:	04c12083          	lw	ra,76(sp)
     930:	04812403          	lw	s0,72(sp)
     934:	04412483          	lw	s1,68(sp)
     938:	04012903          	lw	s2,64(sp)
     93c:	05010113          	addi	sp,sp,80
     940:	00008067          	ret
        return FS_ERR_IO;
     944:	fff00513          	li	a0,-1
     948:	fe5ff06f          	j	92c <inode_free+0x84>
        return FS_ERR_IO;
     94c:	fff00513          	li	a0,-1
     950:	fddff06f          	j	92c <inode_free+0x84>

00000954 <dir_lookup>:
/* External references to global filesystem state */
extern struct superblock sb;
extern uint8_t block_buf[BLOCK_SIZE];


int dir_lookup(uint32_t dir_ino, const char *name, uint32_t *found_ino) {
     954:	f9010113          	addi	sp,sp,-112
     958:	06112623          	sw	ra,108(sp)
     95c:	06812423          	sw	s0,104(sp)
     960:	06912223          	sw	s1,100(sp)
     964:	07212023          	sw	s2,96(sp)
     968:	05312e23          	sw	s3,92(sp)
     96c:	05412c23          	sw	s4,88(sp)
     970:	05512a23          	sw	s5,84(sp)
     974:	05612823          	sw	s6,80(sp)
     978:	05712623          	sw	s7,76(sp)
     97c:	05812423          	sw	s8,72(sp)
     980:	05912223          	sw	s9,68(sp)
     984:	00058b13          	mv	s6,a1
     988:	00060c13          	mv	s8,a2
    struct inode dir;

    if (inode_read(dir_ino, &dir) != FS_OK) {
     98c:	00410593          	addi	a1,sp,4
     990:	cf5ff0ef          	jal	ra,684 <inode_read>
     994:	0e051063          	bnez	a0,a74 <dir_lookup+0x120>
        return FS_ERR_IO;
    }

    if (dir.type != FT_DIR) {
     998:	00814703          	lbu	a4,8(sp)
     99c:	00200793          	li	a5,2
     9a0:	0cf71e63          	bne	a4,a5,a7c <dir_lookup+0x128>
        return FS_ERR_NOT_DIR;
    }

    /* Search through all directory blocks */
    uint32_t entries = dir.size / DIRENT_SIZE;
     9a4:	00412783          	lw	a5,4(sp)
     9a8:	0057da13          	srli	s4,a5,0x5
    uint32_t entry_idx = 0;

    for (int b = 0; b < DIRECT_BLOCKS && entry_idx < entries; b++) {
     9ac:	01f00713          	li	a4,31
     9b0:	0cf77a63          	bgeu	a4,a5,a84 <dir_lookup+0x130>
     9b4:	00c10993          	addi	s3,sp,12
     9b8:	03e10b93          	addi	s7,sp,62
    uint32_t entry_idx = 0;
     9bc:	00000493          	li	s1,0
        if (dir.blocks[b] == 0) continue;

        if (block_read(dir.blocks[b], block_buf) != FS_OK) {
     9c0:	00100c97          	auipc	s9,0x100
     9c4:	840c8c93          	addi	s9,s9,-1984 # 100200 <block_buf>
     9c8:	00100a97          	auipc	s5,0x100
     9cc:	a18a8a93          	addi	s5,s5,-1512 # 1003e0 <block_buf+0x1e0>
     9d0:	0780006f          	j	a48 <dir_lookup+0xf4>
            return FS_ERR_IO;
        }

        struct dirent *de = (struct dirent*)block_buf;
        for (int i = 0; i < DIRENTS_PER_BLOCK && entry_idx < entries; i++, entry_idx++) {
     9d4:	00148493          	addi	s1,s1,1
     9d8:	07540263          	beq	s0,s5,a3c <dir_lookup+0xe8>
     9dc:	02040413          	addi	s0,s0,32
     9e0:	029a0263          	beq	s4,s1,a04 <dir_lookup+0xb0>
            if (de[i].inode != 0 && strcmp(de[i].name, name) == 0) {
     9e4:	00042903          	lw	s2,0(s0)
     9e8:	fe0906e3          	beqz	s2,9d4 <dir_lookup+0x80>
     9ec:	000b0593          	mv	a1,s6
     9f0:	00440513          	addi	a0,s0,4
     9f4:	e54ff0ef          	jal	ra,48 <strcmp>
     9f8:	fc051ee3          	bnez	a0,9d4 <dir_lookup+0x80>
                *found_ino = de[i].inode;
     9fc:	012c2023          	sw	s2,0(s8)
                return FS_OK;
     a00:	0080006f          	j	a08 <dir_lookup+0xb4>
            }
        }
    }

    return FS_ERR_NOT_FOUND;
     a04:	ffe00513          	li	a0,-2
}
     a08:	06c12083          	lw	ra,108(sp)
     a0c:	06812403          	lw	s0,104(sp)
     a10:	06412483          	lw	s1,100(sp)
     a14:	06012903          	lw	s2,96(sp)
     a18:	05c12983          	lw	s3,92(sp)
     a1c:	05812a03          	lw	s4,88(sp)
     a20:	05412a83          	lw	s5,84(sp)
     a24:	05012b03          	lw	s6,80(sp)
     a28:	04c12b83          	lw	s7,76(sp)
     a2c:	04812c03          	lw	s8,72(sp)
     a30:	04412c83          	lw	s9,68(sp)
     a34:	07010113          	addi	sp,sp,112
     a38:	00008067          	ret
    for (int b = 0; b < DIRECT_BLOCKS && entry_idx < entries; b++) {
     a3c:	07798063          	beq	s3,s7,a9c <dir_lookup+0x148>
     a40:	00298993          	addi	s3,s3,2
     a44:	0344f463          	bgeu	s1,s4,a6c <dir_lookup+0x118>
        if (dir.blocks[b] == 0) continue;
     a48:	0009d503          	lhu	a0,0(s3)
     a4c:	fe0508e3          	beqz	a0,a3c <dir_lookup+0xe8>
        if (block_read(dir.blocks[b], block_buf) != FS_OK) {
     a50:	000c8593          	mv	a1,s9
     a54:	929ff0ef          	jal	ra,37c <block_read>
     a58:	02051a63          	bnez	a0,a8c <dir_lookup+0x138>
        for (int i = 0; i < DIRENTS_PER_BLOCK && entry_idx < entries; i++, entry_idx++) {
     a5c:	0344fc63          	bgeu	s1,s4,a94 <dir_lookup+0x140>
     a60:	000ff417          	auipc	s0,0xff
     a64:	7a040413          	addi	s0,s0,1952 # 100200 <block_buf>
     a68:	f7dff06f          	j	9e4 <dir_lookup+0x90>
    return FS_ERR_NOT_FOUND;
     a6c:	ffe00513          	li	a0,-2
     a70:	f99ff06f          	j	a08 <dir_lookup+0xb4>
        return FS_ERR_IO;
     a74:	fff00513          	li	a0,-1
     a78:	f91ff06f          	j	a08 <dir_lookup+0xb4>
        return FS_ERR_NOT_DIR;
     a7c:	ffb00513          	li	a0,-5
     a80:	f89ff06f          	j	a08 <dir_lookup+0xb4>
    return FS_ERR_NOT_FOUND;
     a84:	ffe00513          	li	a0,-2
     a88:	f81ff06f          	j	a08 <dir_lookup+0xb4>
            return FS_ERR_IO;
     a8c:	fff00513          	li	a0,-1
     a90:	f79ff06f          	j	a08 <dir_lookup+0xb4>
    return FS_ERR_NOT_FOUND;
     a94:	ffe00513          	li	a0,-2
     a98:	f71ff06f          	j	a08 <dir_lookup+0xb4>
     a9c:	ffe00513          	li	a0,-2
     aa0:	f69ff06f          	j	a08 <dir_lookup+0xb4>

00000aa4 <dir_add>:

int dir_add(uint32_t dir_ino, const char *name, uint32_t ino) {
     aa4:	f9010113          	addi	sp,sp,-112
     aa8:	06112623          	sw	ra,108(sp)
     aac:	06812423          	sw	s0,104(sp)
     ab0:	06912223          	sw	s1,100(sp)
     ab4:	07212023          	sw	s2,96(sp)
     ab8:	05312e23          	sw	s3,92(sp)
     abc:	05412c23          	sw	s4,88(sp)
     ac0:	05512a23          	sw	s5,84(sp)
     ac4:	05612823          	sw	s6,80(sp)
     ac8:	05712623          	sw	s7,76(sp)
     acc:	05812423          	sw	s8,72(sp)
     ad0:	05912223          	sw	s9,68(sp)
     ad4:	00050b93          	mv	s7,a0
     ad8:	00058b13          	mv	s6,a1
     adc:	00060c13          	mv	s8,a2
    struct inode dir;
    uint32_t dummy;

    if (inode_read(dir_ino, &dir) != FS_OK) {
     ae0:	00410593          	addi	a1,sp,4
     ae4:	ba1ff0ef          	jal	ra,684 <inode_read>
     ae8:	1c051663          	bnez	a0,cb4 <dir_add+0x210>
     aec:	00050993          	mv	s3,a0
        return FS_ERR_IO;
    }

    if (dir.type != FT_DIR) {
     af0:	00814703          	lbu	a4,8(sp)
     af4:	00200793          	li	a5,2
     af8:	1cf71263          	bne	a4,a5,cbc <dir_add+0x218>
        return FS_ERR_NOT_DIR;
    }

    /* Check if name already exists */
    if (dir_lookup(dir_ino, name, &dummy) == FS_OK) {
     afc:	00010613          	mv	a2,sp
     b00:	000b0593          	mv	a1,s6
     b04:	000b8513          	mv	a0,s7
     b08:	e4dff0ef          	jal	ra,954 <dir_lookup>
     b0c:	1a050c63          	beqz	a0,cc4 <dir_add+0x220>
        return FS_ERR_EXISTS;
    }

    /* Check filename length */
    if (strlen(name) >= MAX_FILENAME) {
     b10:	000b0513          	mv	a0,s6
     b14:	d08ff0ef          	jal	ra,1c <strlen>
     b18:	01b00793          	li	a5,27
     b1c:	1aa7c863          	blt	a5,a0,ccc <dir_add+0x228>
     b20:	00c10a13          	addi	s4,sp,12
     b24:	000a0493          	mv	s1,s4
        return FS_ERR_INVALID;
    }

    /* Find a free slot in existing blocks */
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
     b28:	00098413          	mv	s0,s3
        if (dir.blocks[b] == 0) continue;

        if (block_read(dir.blocks[b], block_buf) != FS_OK) {
     b2c:	000ffc97          	auipc	s9,0xff
     b30:	6d4c8c93          	addi	s9,s9,1748 # 100200 <block_buf>
     b34:	00100917          	auipc	s2,0x100
     b38:	8cc90913          	addi	s2,s2,-1844 # 100400 <block_buf+0x200>
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
     b3c:	01a00a93          	li	s5,26
     b40:	0940006f          	j	bd4 <dir_add+0x130>

        struct dirent *de = (struct dirent*)block_buf;
        for (int i = 0; i < DIRENTS_PER_BLOCK; i++) {
            if (de[i].inode == 0) {
                /* Found free slot */
                de[i].inode = ino;
     b44:	0187a023          	sw	s8,0(a5)
                strcpy(de[i].name, name);
     b48:	000b0593          	mv	a1,s6
     b4c:	00478513          	addi	a0,a5,4
     b50:	d24ff0ef          	jal	ra,74 <strcpy>
                if (block_write(dir.blocks[b], block_buf) != FS_OK) {
     b54:	00141413          	slli	s0,s0,0x1
     b58:	04010793          	addi	a5,sp,64
     b5c:	00878433          	add	s0,a5,s0
     b60:	000ff597          	auipc	a1,0xff
     b64:	6a058593          	addi	a1,a1,1696 # 100200 <block_buf>
     b68:	fcc45503          	lhu	a0,-52(s0)
     b6c:	849ff0ef          	jal	ra,3b4 <block_write>
     b70:	16051663          	bnez	a0,cdc <dir_add+0x238>
                    return FS_ERR_IO;
                }
                dir.size += DIRENT_SIZE;
     b74:	00412783          	lw	a5,4(sp)
     b78:	02078793          	addi	a5,a5,32
     b7c:	00f12223          	sw	a5,4(sp)
                return inode_write(dir_ino, &dir);
     b80:	00410593          	addi	a1,sp,4
     b84:	000b8513          	mv	a0,s7
     b88:	b99ff0ef          	jal	ra,720 <inode_write>
     b8c:	00050413          	mv	s0,a0
            return inode_write(dir_ino, &dir);
        }
    }

    return FS_ERR_NO_SPACE;
}
     b90:	00040513          	mv	a0,s0
     b94:	06c12083          	lw	ra,108(sp)
     b98:	06812403          	lw	s0,104(sp)
     b9c:	06412483          	lw	s1,100(sp)
     ba0:	06012903          	lw	s2,96(sp)
     ba4:	05c12983          	lw	s3,92(sp)
     ba8:	05812a03          	lw	s4,88(sp)
     bac:	05412a83          	lw	s5,84(sp)
     bb0:	05012b03          	lw	s6,80(sp)
     bb4:	04c12b83          	lw	s7,76(sp)
     bb8:	04812c03          	lw	s8,72(sp)
     bbc:	04412c83          	lw	s9,68(sp)
     bc0:	07010113          	addi	sp,sp,112
     bc4:	00008067          	ret
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
     bc8:	00140413          	addi	s0,s0,1
     bcc:	00248493          	addi	s1,s1,2
     bd0:	03540a63          	beq	s0,s5,c04 <dir_add+0x160>
        if (dir.blocks[b] == 0) continue;
     bd4:	0004d503          	lhu	a0,0(s1)
     bd8:	fe0508e3          	beqz	a0,bc8 <dir_add+0x124>
        if (block_read(dir.blocks[b], block_buf) != FS_OK) {
     bdc:	000c8593          	mv	a1,s9
     be0:	f9cff0ef          	jal	ra,37c <block_read>
     be4:	0e051863          	bnez	a0,cd4 <dir_add+0x230>
     be8:	000ff797          	auipc	a5,0xff
     bec:	61878793          	addi	a5,a5,1560 # 100200 <block_buf>
            if (de[i].inode == 0) {
     bf0:	0007a703          	lw	a4,0(a5)
     bf4:	f40708e3          	beqz	a4,b44 <dir_add+0xa0>
        for (int i = 0; i < DIRENTS_PER_BLOCK; i++) {
     bf8:	02078793          	addi	a5,a5,32
     bfc:	ff279ae3          	bne	a5,s2,bf0 <dir_add+0x14c>
     c00:	fc9ff06f          	j	bc8 <dir_add+0x124>
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
     c04:	01a00713          	li	a4,26
        if (dir.blocks[b] == 0) {
     c08:	000a5783          	lhu	a5,0(s4)
     c0c:	00078c63          	beqz	a5,c24 <dir_add+0x180>
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
     c10:	00198993          	addi	s3,s3,1
     c14:	002a0a13          	addi	s4,s4,2
     c18:	fee998e3          	bne	s3,a4,c08 <dir_add+0x164>
    return FS_ERR_NO_SPACE;
     c1c:	ffc00413          	li	s0,-4
     c20:	f71ff06f          	j	b90 <dir_add+0xec>
            int new_block = block_alloc();
     c24:	90dff0ef          	jal	ra,530 <block_alloc>
     c28:	00050413          	mv	s0,a0
            if (new_block < 0) {
     c2c:	f60542e3          	bltz	a0,b90 <dir_add+0xec>
            dir.blocks[b] = new_block;
     c30:	00199793          	slli	a5,s3,0x1
     c34:	04010713          	addi	a4,sp,64
     c38:	00f707b3          	add	a5,a4,a5
     c3c:	fca79623          	sh	a0,-52(a5)
            if (block_read(new_block, block_buf) != FS_OK) {
     c40:	000ff597          	auipc	a1,0xff
     c44:	5c058593          	addi	a1,a1,1472 # 100200 <block_buf>
     c48:	f34ff0ef          	jal	ra,37c <block_read>
     c4c:	08051c63          	bnez	a0,ce4 <dir_add+0x240>
            de[0].inode = ino;
     c50:	000ff497          	auipc	s1,0xff
     c54:	5b048493          	addi	s1,s1,1456 # 100200 <block_buf>
     c58:	01848023          	sb	s8,0(s1)
     c5c:	008c5793          	srli	a5,s8,0x8
     c60:	00f480a3          	sb	a5,1(s1)
     c64:	010c5793          	srli	a5,s8,0x10
     c68:	00f48123          	sb	a5,2(s1)
     c6c:	018c5c13          	srli	s8,s8,0x18
     c70:	018481a3          	sb	s8,3(s1)
            strcpy(de[0].name, name);
     c74:	000b0593          	mv	a1,s6
     c78:	000ff517          	auipc	a0,0xff
     c7c:	58c50513          	addi	a0,a0,1420 # 100204 <block_buf+0x4>
     c80:	bf4ff0ef          	jal	ra,74 <strcpy>
            if (block_write(new_block, block_buf) != FS_OK) {
     c84:	00048593          	mv	a1,s1
     c88:	00040513          	mv	a0,s0
     c8c:	f28ff0ef          	jal	ra,3b4 <block_write>
     c90:	04051e63          	bnez	a0,cec <dir_add+0x248>
            dir.size += DIRENT_SIZE;
     c94:	00412783          	lw	a5,4(sp)
     c98:	02078793          	addi	a5,a5,32
     c9c:	00f12223          	sw	a5,4(sp)
            return inode_write(dir_ino, &dir);
     ca0:	00410593          	addi	a1,sp,4
     ca4:	000b8513          	mv	a0,s7
     ca8:	a79ff0ef          	jal	ra,720 <inode_write>
     cac:	00050413          	mv	s0,a0
     cb0:	ee1ff06f          	j	b90 <dir_add+0xec>
        return FS_ERR_IO;
     cb4:	fff00413          	li	s0,-1
     cb8:	ed9ff06f          	j	b90 <dir_add+0xec>
        return FS_ERR_NOT_DIR;
     cbc:	ffb00413          	li	s0,-5
     cc0:	ed1ff06f          	j	b90 <dir_add+0xec>
        return FS_ERR_EXISTS;
     cc4:	ffd00413          	li	s0,-3
     cc8:	ec9ff06f          	j	b90 <dir_add+0xec>
        return FS_ERR_INVALID;
     ccc:	ff800413          	li	s0,-8
     cd0:	ec1ff06f          	j	b90 <dir_add+0xec>
            return FS_ERR_IO;
     cd4:	fff00413          	li	s0,-1
     cd8:	eb9ff06f          	j	b90 <dir_add+0xec>
                    return FS_ERR_IO;
     cdc:	fff00413          	li	s0,-1
     ce0:	eb1ff06f          	j	b90 <dir_add+0xec>
                return FS_ERR_IO;
     ce4:	fff00413          	li	s0,-1
     ce8:	ea9ff06f          	j	b90 <dir_add+0xec>
                return FS_ERR_IO;
     cec:	fff00413          	li	s0,-1
     cf0:	ea1ff06f          	j	b90 <dir_add+0xec>

00000cf4 <dir_remove>:

int dir_remove(uint32_t dir_ino, const char *name) {
     cf4:	f9010113          	addi	sp,sp,-112
     cf8:	06112623          	sw	ra,108(sp)
     cfc:	06812423          	sw	s0,104(sp)
     d00:	06912223          	sw	s1,100(sp)
     d04:	07212023          	sw	s2,96(sp)
     d08:	05312e23          	sw	s3,92(sp)
     d0c:	05412c23          	sw	s4,88(sp)
     d10:	05512a23          	sw	s5,84(sp)
     d14:	05612823          	sw	s6,80(sp)
     d18:	05712623          	sw	s7,76(sp)
     d1c:	05812423          	sw	s8,72(sp)
     d20:	00050b13          	mv	s6,a0
     d24:	00058a93          	mv	s5,a1
    struct inode dir;

    if (inode_read(dir_ino, &dir) != FS_OK) {
     d28:	00410593          	addi	a1,sp,4
     d2c:	959ff0ef          	jal	ra,684 <inode_read>
     d30:	0e051a63          	bnez	a0,e24 <dir_remove+0x130>
     d34:	00050493          	mv	s1,a0
        return FS_ERR_IO;
    }

    if (dir.type != FT_DIR) {
     d38:	00814703          	lbu	a4,8(sp)
     d3c:	00200793          	li	a5,2
     d40:	0ef71663          	bne	a4,a5,e2c <dir_remove+0x138>
     d44:	00c10993          	addi	s3,sp,12

    /* Search for the entry */
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
        if (dir.blocks[b] == 0) continue;

        if (block_read(dir.blocks[b], block_buf) != FS_OK) {
     d48:	000ffc17          	auipc	s8,0xff
     d4c:	4b8c0c13          	addi	s8,s8,1208 # 100200 <block_buf>
     d50:	000ffa17          	auipc	s4,0xff
     d54:	6b0a0a13          	addi	s4,s4,1712 # 100400 <block_buf+0x200>
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
     d58:	01a00b93          	li	s7,26
     d5c:	0a00006f          	j	dfc <dir_remove+0x108>
            return FS_ERR_IO;
        }

        struct dirent *de = (struct dirent*)block_buf;
        for (int i = 0; i < DIRENTS_PER_BLOCK; i++) {
     d60:	02040413          	addi	s0,s0,32
     d64:	09440663          	beq	s0,s4,df0 <dir_remove+0xfc>
            if (de[i].inode != 0 && strcmp(de[i].name, name) == 0) {
     d68:	00042783          	lw	a5,0(s0)
     d6c:	fe078ae3          	beqz	a5,d60 <dir_remove+0x6c>
     d70:	000a8593          	mv	a1,s5
     d74:	00440513          	addi	a0,s0,4
     d78:	ad0ff0ef          	jal	ra,48 <strcmp>
     d7c:	fe0512e3          	bnez	a0,d60 <dir_remove+0x6c>
                /* Found it - clear the entry */
                de[i].inode = 0;
     d80:	00042023          	sw	zero,0(s0)
                de[i].name[0] = '\0';
     d84:	00040223          	sb	zero,4(s0)

                if (block_write(dir.blocks[b], block_buf) != FS_OK) {
     d88:	00149493          	slli	s1,s1,0x1
     d8c:	04010793          	addi	a5,sp,64
     d90:	009784b3          	add	s1,a5,s1
     d94:	000ff597          	auipc	a1,0xff
     d98:	46c58593          	addi	a1,a1,1132 # 100200 <block_buf>
     d9c:	fcc4d503          	lhu	a0,-52(s1)
     da0:	e14ff0ef          	jal	ra,3b4 <block_write>
     da4:	08051c63          	bnez	a0,e3c <dir_remove+0x148>
                    return FS_ERR_IO;
                }

                dir.size -= DIRENT_SIZE;
     da8:	00412783          	lw	a5,4(sp)
     dac:	fe078793          	addi	a5,a5,-32
     db0:	00f12223          	sw	a5,4(sp)
                return inode_write(dir_ino, &dir);
     db4:	00410593          	addi	a1,sp,4
     db8:	000b0513          	mv	a0,s6
     dbc:	965ff0ef          	jal	ra,720 <inode_write>
            }
        }
    }

    return FS_ERR_NOT_FOUND;
}
     dc0:	06c12083          	lw	ra,108(sp)
     dc4:	06812403          	lw	s0,104(sp)
     dc8:	06412483          	lw	s1,100(sp)
     dcc:	06012903          	lw	s2,96(sp)
     dd0:	05c12983          	lw	s3,92(sp)
     dd4:	05812a03          	lw	s4,88(sp)
     dd8:	05412a83          	lw	s5,84(sp)
     ddc:	05012b03          	lw	s6,80(sp)
     de0:	04c12b83          	lw	s7,76(sp)
     de4:	04812c03          	lw	s8,72(sp)
     de8:	07010113          	addi	sp,sp,112
     dec:	00008067          	ret
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
     df0:	00148493          	addi	s1,s1,1
     df4:	00298993          	addi	s3,s3,2
     df8:	03748263          	beq	s1,s7,e1c <dir_remove+0x128>
        if (dir.blocks[b] == 0) continue;
     dfc:	0009d503          	lhu	a0,0(s3)
     e00:	fe0508e3          	beqz	a0,df0 <dir_remove+0xfc>
        if (block_read(dir.blocks[b], block_buf) != FS_OK) {
     e04:	000c0593          	mv	a1,s8
     e08:	d74ff0ef          	jal	ra,37c <block_read>
     e0c:	02051463          	bnez	a0,e34 <dir_remove+0x140>
     e10:	000ff417          	auipc	s0,0xff
     e14:	3f040413          	addi	s0,s0,1008 # 100200 <block_buf>
     e18:	f51ff06f          	j	d68 <dir_remove+0x74>
    return FS_ERR_NOT_FOUND;
     e1c:	ffe00513          	li	a0,-2
     e20:	fa1ff06f          	j	dc0 <dir_remove+0xcc>
        return FS_ERR_IO;
     e24:	fff00513          	li	a0,-1
     e28:	f99ff06f          	j	dc0 <dir_remove+0xcc>
        return FS_ERR_NOT_DIR;
     e2c:	ffb00513          	li	a0,-5
     e30:	f91ff06f          	j	dc0 <dir_remove+0xcc>
            return FS_ERR_IO;
     e34:	fff00513          	li	a0,-1
     e38:	f89ff06f          	j	dc0 <dir_remove+0xcc>
                    return FS_ERR_IO;
     e3c:	fff00513          	li	a0,-1
     e40:	f81ff06f          	j	dc0 <dir_remove+0xcc>

00000e44 <fs_mkdir>:
    }

    return 1;  /* Directory is empty */
}

int fs_mkdir(uint32_t parent_ino, const char *name) {
     e44:	fa010113          	addi	sp,sp,-96
     e48:	04112e23          	sw	ra,92(sp)
     e4c:	04812c23          	sw	s0,88(sp)
     e50:	04912a23          	sw	s1,84(sp)
     e54:	05212823          	sw	s2,80(sp)
     e58:	05312623          	sw	s3,76(sp)
     e5c:	00050493          	mv	s1,a0
     e60:	00058913          	mv	s2,a1
    /* Allocate a new inode */
    int ino = inode_alloc();
     e64:	969ff0ef          	jal	ra,7cc <inode_alloc>
     e68:	00050413          	mv	s0,a0
    if (ino < 0) {
     e6c:	04054463          	bltz	a0,eb4 <fs_mkdir+0x70>
        return ino;
    }

    /* Initialize the inode as a directory */
    struct inode in;
    memset(&in, 0, INODE_SIZE);
     e70:	03c00613          	li	a2,60
     e74:	00000593          	li	a1,0
     e78:	00410513          	addi	a0,sp,4
     e7c:	a10ff0ef          	jal	ra,8c <memset>
    in.type = FT_DIR;
     e80:	00200793          	li	a5,2
     e84:	00f10423          	sb	a5,8(sp)
    in.size = 0;
     e88:	00012223          	sw	zero,4(sp)

    if (inode_write(ino, &in) != FS_OK) {
     e8c:	00410593          	addi	a1,sp,4
     e90:	00040513          	mv	a0,s0
     e94:	88dff0ef          	jal	ra,720 <inode_write>
     e98:	02051e63          	bnez	a0,ed4 <fs_mkdir+0x90>
        inode_free(ino);
        return FS_ERR_IO;
    }

    /* Add entry to parent directory */
    int err = dir_add(parent_ino, name, ino);
     e9c:	00040613          	mv	a2,s0
     ea0:	00090593          	mv	a1,s2
     ea4:	00048513          	mv	a0,s1
     ea8:	bfdff0ef          	jal	ra,aa4 <dir_add>
     eac:	00050493          	mv	s1,a0
    if (err != FS_OK) {
     eb0:	02051a63          	bnez	a0,ee4 <fs_mkdir+0xa0>
        inode_free(ino);
        return err;
    }

    return ino;
}
     eb4:	00040513          	mv	a0,s0
     eb8:	05c12083          	lw	ra,92(sp)
     ebc:	05812403          	lw	s0,88(sp)
     ec0:	05412483          	lw	s1,84(sp)
     ec4:	05012903          	lw	s2,80(sp)
     ec8:	04c12983          	lw	s3,76(sp)
     ecc:	06010113          	addi	sp,sp,96
     ed0:	00008067          	ret
        inode_free(ino);
     ed4:	00040513          	mv	a0,s0
     ed8:	9d1ff0ef          	jal	ra,8a8 <inode_free>
        return FS_ERR_IO;
     edc:	fff00413          	li	s0,-1
     ee0:	fd5ff06f          	j	eb4 <fs_mkdir+0x70>
        inode_free(ino);
     ee4:	00040513          	mv	a0,s0
     ee8:	9c1ff0ef          	jal	ra,8a8 <inode_free>
        return err;
     eec:	00048413          	mv	s0,s1
     ef0:	fc5ff06f          	j	eb4 <fs_mkdir+0x70>

00000ef4 <fs_rmdir>:

int fs_rmdir(uint32_t parent_ino, const char *name) {
     ef4:	f6010113          	addi	sp,sp,-160
     ef8:	08112e23          	sw	ra,156(sp)
     efc:	08812c23          	sw	s0,152(sp)
     f00:	08912a23          	sw	s1,148(sp)
     f04:	09212823          	sw	s2,144(sp)
     f08:	09312623          	sw	s3,140(sp)
     f0c:	09412423          	sw	s4,136(sp)
     f10:	09512223          	sw	s5,132(sp)
     f14:	00050993          	mv	s3,a0
     f18:	00058913          	mv	s2,a1
    uint32_t dir_ino;

    /* Find the directory */
    int err = dir_lookup(parent_ino, name, &dir_ino);
     f1c:	07c10613          	addi	a2,sp,124
     f20:	a35ff0ef          	jal	ra,954 <dir_lookup>
    if (err != FS_OK) {
     f24:	02050463          	beqz	a0,f4c <fs_rmdir+0x58>
        return err;
    }

    /* Free the inode */
    return inode_free(dir_ino);
}
     f28:	09c12083          	lw	ra,156(sp)
     f2c:	09812403          	lw	s0,152(sp)
     f30:	09412483          	lw	s1,148(sp)
     f34:	09012903          	lw	s2,144(sp)
     f38:	08c12983          	lw	s3,140(sp)
     f3c:	08812a03          	lw	s4,136(sp)
     f40:	08412a83          	lw	s5,132(sp)
     f44:	0a010113          	addi	sp,sp,160
     f48:	00008067          	ret
    if (inode_read(dir_ino, &in) != FS_OK) {
     f4c:	04010593          	addi	a1,sp,64
     f50:	07c12503          	lw	a0,124(sp)
     f54:	f30ff0ef          	jal	ra,684 <inode_read>
     f58:	06051a63          	bnez	a0,fcc <fs_rmdir+0xd8>
    if (in.type != FT_DIR) {
     f5c:	04414703          	lbu	a4,68(sp)
     f60:	00200793          	li	a5,2
     f64:	06f71863          	bne	a4,a5,fd4 <fs_rmdir+0xe0>
    if (inode_read(dir_ino, &dir) != FS_OK) {
     f68:	00410593          	addi	a1,sp,4
     f6c:	07c12503          	lw	a0,124(sp)
     f70:	f14ff0ef          	jal	ra,684 <inode_read>
     f74:	06051463          	bnez	a0,fdc <fs_rmdir+0xe8>
     f78:	00c10413          	addi	s0,sp,12
     f7c:	04010a13          	addi	s4,sp,64
        if (block_read(dir.blocks[b], block_buf) != FS_OK) {
     f80:	000ffa97          	auipc	s5,0xff
     f84:	280a8a93          	addi	s5,s5,640 # 100200 <block_buf>
     f88:	000ff497          	auipc	s1,0xff
     f8c:	47848493          	addi	s1,s1,1144 # 100400 <block_buf+0x200>
     f90:	00c0006f          	j	f9c <fs_rmdir+0xa8>
    for (int b = 0; b < DIRECT_BLOCKS; b++) {
     f94:	00240413          	addi	s0,s0,2
     f98:	05440663          	beq	s0,s4,fe4 <fs_rmdir+0xf0>
        if (dir.blocks[b] == 0) continue;
     f9c:	00045503          	lhu	a0,0(s0)
     fa0:	fe050ae3          	beqz	a0,f94 <fs_rmdir+0xa0>
        if (block_read(dir.blocks[b], block_buf) != FS_OK) {
     fa4:	000a8593          	mv	a1,s5
     fa8:	bd4ff0ef          	jal	ra,37c <block_read>
     fac:	02051863          	bnez	a0,fdc <fs_rmdir+0xe8>
     fb0:	000ff797          	auipc	a5,0xff
     fb4:	25078793          	addi	a5,a5,592 # 100200 <block_buf>
            if (de[i].inode != 0) {
     fb8:	0007a703          	lw	a4,0(a5)
     fbc:	02071063          	bnez	a4,fdc <fs_rmdir+0xe8>
        for (int i = 0; i < DIRENTS_PER_BLOCK; i++) {
     fc0:	02078793          	addi	a5,a5,32
     fc4:	fe979ae3          	bne	a5,s1,fb8 <fs_rmdir+0xc4>
     fc8:	fcdff06f          	j	f94 <fs_rmdir+0xa0>
        return FS_ERR_IO;
     fcc:	fff00513          	li	a0,-1
     fd0:	f59ff06f          	j	f28 <fs_rmdir+0x34>
        return FS_ERR_NOT_DIR;
     fd4:	ffb00513          	li	a0,-5
     fd8:	f51ff06f          	j	f28 <fs_rmdir+0x34>
        return FS_ERR_NOT_EMPTY;
     fdc:	ff900513          	li	a0,-7
     fe0:	f49ff06f          	j	f28 <fs_rmdir+0x34>
    err = dir_remove(parent_ino, name);
     fe4:	00090593          	mv	a1,s2
     fe8:	00098513          	mv	a0,s3
     fec:	d09ff0ef          	jal	ra,cf4 <dir_remove>
    if (err != FS_OK) {
     ff0:	f2051ce3          	bnez	a0,f28 <fs_rmdir+0x34>
    return inode_free(dir_ino);
     ff4:	07c12503          	lw	a0,124(sp)
     ff8:	8b1ff0ef          	jal	ra,8a8 <inode_free>
     ffc:	f2dff06f          	j	f28 <fs_rmdir+0x34>

00001000 <file_create>:
/* External references to global filesystem state */
extern struct superblock sb;
extern uint8_t block_buf[BLOCK_SIZE];


int file_create(uint32_t dir_ino, const char *name) {
    1000:	fa010113          	addi	sp,sp,-96
    1004:	04112e23          	sw	ra,92(sp)
    1008:	04812c23          	sw	s0,88(sp)
    100c:	04912a23          	sw	s1,84(sp)
    1010:	05212823          	sw	s2,80(sp)
    1014:	05312623          	sw	s3,76(sp)
    1018:	00050493          	mv	s1,a0
    101c:	00058913          	mv	s2,a1
    /* Allocate a new inode */
    int ino = inode_alloc();
    1020:	facff0ef          	jal	ra,7cc <inode_alloc>
    1024:	00050413          	mv	s0,a0
    if (ino < 0) {
    1028:	04054463          	bltz	a0,1070 <file_create+0x70>
        return ino;
    }

    /* Initialize the inode as a regular file */
    struct inode in;
    memset(&in, 0, INODE_SIZE);
    102c:	03c00613          	li	a2,60
    1030:	00000593          	li	a1,0
    1034:	00410513          	addi	a0,sp,4
    1038:	854ff0ef          	jal	ra,8c <memset>
    in.type = FT_FILE;
    103c:	00100793          	li	a5,1
    1040:	00f10423          	sb	a5,8(sp)
    in.size = 0;
    1044:	00012223          	sw	zero,4(sp)

    if (inode_write(ino, &in) != FS_OK) {
    1048:	00410593          	addi	a1,sp,4
    104c:	00040513          	mv	a0,s0
    1050:	ed0ff0ef          	jal	ra,720 <inode_write>
    1054:	02051e63          	bnez	a0,1090 <file_create+0x90>
        inode_free(ino);
        return FS_ERR_IO;
    }

    /* Add entry to directory */
    int err = dir_add(dir_ino, name, ino);
    1058:	00040613          	mv	a2,s0
    105c:	00090593          	mv	a1,s2
    1060:	00048513          	mv	a0,s1
    1064:	a41ff0ef          	jal	ra,aa4 <dir_add>
    1068:	00050493          	mv	s1,a0
    if (err != FS_OK) {
    106c:	02051a63          	bnez	a0,10a0 <file_create+0xa0>
        inode_free(ino);
        return err;
    }

    return ino;
}
    1070:	00040513          	mv	a0,s0
    1074:	05c12083          	lw	ra,92(sp)
    1078:	05812403          	lw	s0,88(sp)
    107c:	05412483          	lw	s1,84(sp)
    1080:	05012903          	lw	s2,80(sp)
    1084:	04c12983          	lw	s3,76(sp)
    1088:	06010113          	addi	sp,sp,96
    108c:	00008067          	ret
        inode_free(ino);
    1090:	00040513          	mv	a0,s0
    1094:	815ff0ef          	jal	ra,8a8 <inode_free>
        return FS_ERR_IO;
    1098:	fff00413          	li	s0,-1
    109c:	fd5ff06f          	j	1070 <file_create+0x70>
        inode_free(ino);
    10a0:	00040513          	mv	a0,s0
    10a4:	805ff0ef          	jal	ra,8a8 <inode_free>
        return err;
    10a8:	00048413          	mv	s0,s1
    10ac:	fc5ff06f          	j	1070 <file_create+0x70>

000010b0 <file_read>:

int file_read(uint32_t ino, uint32_t offset, void *buf, uint32_t len) {
    10b0:	f9010113          	addi	sp,sp,-112
    10b4:	06112623          	sw	ra,108(sp)
    10b8:	06812423          	sw	s0,104(sp)
    10bc:	06912223          	sw	s1,100(sp)
    10c0:	07212023          	sw	s2,96(sp)
    10c4:	05312e23          	sw	s3,92(sp)
    10c8:	05412c23          	sw	s4,88(sp)
    10cc:	05512a23          	sw	s5,84(sp)
    10d0:	05612823          	sw	s6,80(sp)
    10d4:	05712623          	sw	s7,76(sp)
    10d8:	05812423          	sw	s8,72(sp)
    10dc:	00058493          	mv	s1,a1
    10e0:	00060993          	mv	s3,a2
    10e4:	00068913          	mv	s2,a3
    struct inode in;

    if (inode_read(ino, &in) != FS_OK) {
    10e8:	00410593          	addi	a1,sp,4
    10ec:	d98ff0ef          	jal	ra,684 <inode_read>
    10f0:	10051463          	bnez	a0,11f8 <file_read+0x148>
        return FS_ERR_IO;
    }

    if (in.type != FT_FILE) {
    10f4:	00814703          	lbu	a4,8(sp)
    10f8:	00100793          	li	a5,1
    10fc:	10f71263          	bne	a4,a5,1200 <file_read+0x150>
        return FS_ERR_IS_DIR;
    }

    /* Adjust length if reading past end of file */
    if (offset >= in.size) {
    1100:	00412783          	lw	a5,4(sp)
    1104:	04f4fe63          	bgeu	s1,a5,1160 <file_read+0xb0>
        return 0;
    }
    if (offset + len > in.size) {
    1108:	01248733          	add	a4,s1,s2
    110c:	04e7f463          	bgeu	a5,a4,1154 <file_read+0xa4>
        len = in.size - offset;
    1110:	40978933          	sub	s2,a5,s1

    uint8_t *dst = (uint8_t*)buf;
    uint32_t bytes_read = 0;

    while (len > 0) {
        uint32_t block_idx = offset / BLOCK_SIZE;
    1114:	0094d793          	srli	a5,s1,0x9
        uint32_t block_offset = offset % BLOCK_SIZE;
    1118:	1ff4fa93          	andi	s5,s1,511
        uint32_t chunk = BLOCK_SIZE - block_offset;
    111c:	20000713          	li	a4,512
    1120:	41570733          	sub	a4,a4,s5
        if (chunk > len) chunk = len;
    1124:	00090413          	mv	s0,s2
    1128:	01277463          	bgeu	a4,s2,1130 <file_read+0x80>
    112c:	00070413          	mv	s0,a4

        if (block_idx >= DIRECT_BLOCKS || in.blocks[block_idx] == 0) {
    1130:	00003737          	lui	a4,0x3
    1134:	3ff70713          	addi	a4,a4,1023 # 33ff <MAX_NAME_LEN+0xfff>
    1138:	0a976c63          	bltu	a4,s1,11f0 <file_read+0x140>
    113c:	00000a13          	li	s4,0
            break;
        }

        if (block_read(in.blocks[block_idx], block_buf) != FS_OK) {
    1140:	000ffb17          	auipc	s6,0xff
    1144:	0c0b0b13          	addi	s6,s6,192 # 100200 <block_buf>
        uint32_t chunk = BLOCK_SIZE - block_offset;
    1148:	20000c13          	li	s8,512
        if (block_idx >= DIRECT_BLOCKS || in.blocks[block_idx] == 0) {
    114c:	00070b93          	mv	s7,a4
    1150:	0440006f          	j	1194 <file_read+0xe4>
    while (len > 0) {
    1154:	fc0910e3          	bnez	s2,1114 <file_read+0x64>
    1158:	00090a13          	mv	s4,s2
        offset += chunk;
        len -= chunk;
        bytes_read += chunk;
    }

    return bytes_read;
    115c:	000a0513          	mv	a0,s4
}
    1160:	06c12083          	lw	ra,108(sp)
    1164:	06812403          	lw	s0,104(sp)
    1168:	06412483          	lw	s1,100(sp)
    116c:	06012903          	lw	s2,96(sp)
    1170:	05c12983          	lw	s3,92(sp)
    1174:	05812a03          	lw	s4,88(sp)
    1178:	05412a83          	lw	s5,84(sp)
    117c:	05012b03          	lw	s6,80(sp)
    1180:	04c12b83          	lw	s7,76(sp)
    1184:	04812c03          	lw	s8,72(sp)
    1188:	07010113          	addi	sp,sp,112
    118c:	00008067          	ret
        if (block_idx >= DIRECT_BLOCKS || in.blocks[block_idx] == 0) {
    1190:	fc9be6e3          	bltu	s7,s1,115c <file_read+0xac>
    1194:	00179793          	slli	a5,a5,0x1
    1198:	04010713          	addi	a4,sp,64
    119c:	00f707b3          	add	a5,a4,a5
    11a0:	fcc7d503          	lhu	a0,-52(a5)
    11a4:	fa050ce3          	beqz	a0,115c <file_read+0xac>
        if (block_read(in.blocks[block_idx], block_buf) != FS_OK) {
    11a8:	000b0593          	mv	a1,s6
    11ac:	9d0ff0ef          	jal	ra,37c <block_read>
    11b0:	04051c63          	bnez	a0,1208 <file_read+0x158>
        memcpy(dst, block_buf + block_offset, chunk);
    11b4:	00040613          	mv	a2,s0
    11b8:	016a85b3          	add	a1,s5,s6
    11bc:	00098513          	mv	a0,s3
    11c0:	ee5fe0ef          	jal	ra,a4 <memcpy>
        dst += chunk;
    11c4:	008989b3          	add	s3,s3,s0
        offset += chunk;
    11c8:	008484b3          	add	s1,s1,s0
        len -= chunk;
    11cc:	40890933          	sub	s2,s2,s0
        bytes_read += chunk;
    11d0:	008a0a33          	add	s4,s4,s0
    while (len > 0) {
    11d4:	f80904e3          	beqz	s2,115c <file_read+0xac>
        uint32_t block_idx = offset / BLOCK_SIZE;
    11d8:	0094d793          	srli	a5,s1,0x9
        uint32_t block_offset = offset % BLOCK_SIZE;
    11dc:	1ff4fa93          	andi	s5,s1,511
        uint32_t chunk = BLOCK_SIZE - block_offset;
    11e0:	415c0433          	sub	s0,s8,s5
        if (chunk > len) chunk = len;
    11e4:	fa8976e3          	bgeu	s2,s0,1190 <file_read+0xe0>
    11e8:	00090413          	mv	s0,s2
    11ec:	fa5ff06f          	j	1190 <file_read+0xe0>
        if (block_idx >= DIRECT_BLOCKS || in.blocks[block_idx] == 0) {
    11f0:	00000a13          	li	s4,0
    11f4:	f69ff06f          	j	115c <file_read+0xac>
        return FS_ERR_IO;
    11f8:	fff00513          	li	a0,-1
    11fc:	f65ff06f          	j	1160 <file_read+0xb0>
        return FS_ERR_IS_DIR;
    1200:	ffa00513          	li	a0,-6
    1204:	f5dff06f          	j	1160 <file_read+0xb0>
            return FS_ERR_IO;
    1208:	fff00513          	li	a0,-1
    120c:	f55ff06f          	j	1160 <file_read+0xb0>

00001210 <file_write>:

int file_write(uint32_t ino, uint32_t offset, const void *buf, uint32_t len) {
    1210:	f8010113          	addi	sp,sp,-128
    1214:	06112e23          	sw	ra,124(sp)
    1218:	06812c23          	sw	s0,120(sp)
    121c:	06912a23          	sw	s1,116(sp)
    1220:	07212823          	sw	s2,112(sp)
    1224:	07312623          	sw	s3,108(sp)
    1228:	07412423          	sw	s4,104(sp)
    122c:	07512223          	sw	s5,100(sp)
    1230:	07612023          	sw	s6,96(sp)
    1234:	05712e23          	sw	s7,92(sp)
    1238:	05812c23          	sw	s8,88(sp)
    123c:	05912a23          	sw	s9,84(sp)
    1240:	05a12823          	sw	s10,80(sp)
    1244:	05b12623          	sw	s11,76(sp)
    1248:	00050d13          	mv	s10,a0
    124c:	00058913          	mv	s2,a1
    1250:	00060a93          	mv	s5,a2
    1254:	00068993          	mv	s3,a3
    struct inode in;

    if (inode_read(ino, &in) != FS_OK) {
    1258:	00410593          	addi	a1,sp,4
    125c:	c28ff0ef          	jal	ra,684 <inode_read>
    1260:	18051c63          	bnez	a0,13f8 <file_write+0x1e8>
        return FS_ERR_IO;
    }

    if (in.type != FT_FILE) {
    1264:	00814703          	lbu	a4,8(sp)
    1268:	00100793          	li	a5,1
    126c:	18f71a63          	bne	a4,a5,1400 <file_write+0x1f0>
    }

    const uint8_t *src = (const uint8_t*)buf;
    uint32_t bytes_written = 0;

    while (len > 0) {
    1270:	10098e63          	beqz	s3,138c <file_write+0x17c>
        uint32_t block_idx = offset / BLOCK_SIZE;
    1274:	00995413          	srli	s0,s2,0x9
        uint32_t block_offset = offset % BLOCK_SIZE;
    1278:	1ff97a13          	andi	s4,s2,511
        uint32_t chunk = BLOCK_SIZE - block_offset;
    127c:	20000793          	li	a5,512
    1280:	414787b3          	sub	a5,a5,s4
        if (chunk > len) chunk = len;
    1284:	00098493          	mv	s1,s3
    1288:	0137f463          	bgeu	a5,s3,1290 <file_write+0x80>
    128c:	00078493          	mv	s1,a5

        if (block_idx >= DIRECT_BLOCKS) {
    1290:	000037b7          	lui	a5,0x3
    1294:	3ff78793          	addi	a5,a5,1023 # 33ff <MAX_NAME_LEN+0xfff>
    1298:	1527ec63          	bltu	a5,s2,13f0 <file_write+0x1e0>
    uint32_t bytes_written = 0;
    129c:	00000b93          	li	s7,0
            in.blocks[block_idx] = new_block;
        }

        /* Read-modify-write for partial block writes */
        if (block_offset != 0 || chunk != BLOCK_SIZE) {
            if (block_read(in.blocks[block_idx], block_buf) != FS_OK) {
    12a0:	000ffb17          	auipc	s6,0xff
    12a4:	f60b0b13          	addi	s6,s6,-160 # 100200 <block_buf>
        if (block_offset != 0 || chunk != BLOCK_SIZE) {
    12a8:	20000c13          	li	s8,512
        if (block_idx >= DIRECT_BLOCKS) {
    12ac:	00078c93          	mv	s9,a5
    12b0:	0bc0006f          	j	136c <file_write+0x15c>
            int new_block = block_alloc();
    12b4:	a7cff0ef          	jal	ra,530 <block_alloc>
    12b8:	00050d93          	mv	s11,a0
            if (new_block < 0) {
    12bc:	00054c63          	bltz	a0,12d4 <file_write+0xc4>
            in.blocks[block_idx] = new_block;
    12c0:	00141793          	slli	a5,s0,0x1
    12c4:	04010713          	addi	a4,sp,64
    12c8:	00f707b3          	add	a5,a4,a5
    12cc:	fca79623          	sh	a0,-52(a5)
    12d0:	0b00006f          	j	1380 <file_write+0x170>
                if (offset > in.size) in.size = offset;
    12d4:	00412783          	lw	a5,4(sp)
    12d8:	0127f463          	bgeu	a5,s2,12e0 <file_write+0xd0>
    12dc:	01212223          	sw	s2,4(sp)
                inode_write(ino, &in);
    12e0:	00410593          	addi	a1,sp,4
    12e4:	000d0513          	mv	a0,s10
    12e8:	c38ff0ef          	jal	ra,720 <inode_write>
                return bytes_written > 0 ? bytes_written : new_block;
    12ec:	0c0b8263          	beqz	s7,13b0 <file_write+0x1a0>
    12f0:	000b8d93          	mv	s11,s7
    12f4:	0bc0006f          	j	13b0 <file_write+0x1a0>
            if (block_read(in.blocks[block_idx], block_buf) != FS_OK) {
    12f8:	00141793          	slli	a5,s0,0x1
    12fc:	04010713          	addi	a4,sp,64
    1300:	00f707b3          	add	a5,a4,a5
    1304:	000b0593          	mv	a1,s6
    1308:	fcc7d503          	lhu	a0,-52(a5)
    130c:	870ff0ef          	jal	ra,37c <block_read>
    1310:	0e051c63          	bnez	a0,1408 <file_write+0x1f8>
                return FS_ERR_IO;
            }
        }

        memcpy(block_buf + block_offset, src, chunk);
    1314:	00048613          	mv	a2,s1
    1318:	000a8593          	mv	a1,s5
    131c:	016a0533          	add	a0,s4,s6
    1320:	d85fe0ef          	jal	ra,a4 <memcpy>

        if (block_write(in.blocks[block_idx], block_buf) != FS_OK) {
    1324:	00141413          	slli	s0,s0,0x1
    1328:	04010793          	addi	a5,sp,64
    132c:	00878433          	add	s0,a5,s0
    1330:	000b0593          	mv	a1,s6
    1334:	fcc45503          	lhu	a0,-52(s0)
    1338:	87cff0ef          	jal	ra,3b4 <block_write>
    133c:	0c051a63          	bnez	a0,1410 <file_write+0x200>
            return FS_ERR_IO;
        }

        src += chunk;
    1340:	009a8ab3          	add	s5,s5,s1
        offset += chunk;
    1344:	00990933          	add	s2,s2,s1
        len -= chunk;
    1348:	409989b3          	sub	s3,s3,s1
        bytes_written += chunk;
    134c:	009b8bb3          	add	s7,s7,s1
    while (len > 0) {
    1350:	04098063          	beqz	s3,1390 <file_write+0x180>
        uint32_t block_idx = offset / BLOCK_SIZE;
    1354:	00995413          	srli	s0,s2,0x9
        uint32_t block_offset = offset % BLOCK_SIZE;
    1358:	1ff97a13          	andi	s4,s2,511
        uint32_t chunk = BLOCK_SIZE - block_offset;
    135c:	414c04b3          	sub	s1,s8,s4
        if (chunk > len) chunk = len;
    1360:	0099f463          	bgeu	s3,s1,1368 <file_write+0x158>
    1364:	00098493          	mv	s1,s3
        if (block_idx >= DIRECT_BLOCKS) {
    1368:	032ce463          	bltu	s9,s2,1390 <file_write+0x180>
        if (in.blocks[block_idx] == 0) {
    136c:	00141793          	slli	a5,s0,0x1
    1370:	04010713          	addi	a4,sp,64
    1374:	00f707b3          	add	a5,a4,a5
    1378:	fcc7d783          	lhu	a5,-52(a5)
    137c:	f2078ce3          	beqz	a5,12b4 <file_write+0xa4>
        if (block_offset != 0 || chunk != BLOCK_SIZE) {
    1380:	f60a1ce3          	bnez	s4,12f8 <file_write+0xe8>
    1384:	f7849ae3          	bne	s1,s8,12f8 <file_write+0xe8>
    1388:	f8dff06f          	j	1314 <file_write+0x104>
    uint32_t bytes_written = 0;
    138c:	00098b93          	mv	s7,s3
    }

    /* Update file size if we extended the file */
    if (offset > in.size) {
    1390:	00412783          	lw	a5,4(sp)
    1394:	0127f463          	bgeu	a5,s2,139c <file_write+0x18c>
        in.size = offset;
    1398:	01212223          	sw	s2,4(sp)
    }

    if (inode_write(ino, &in) != FS_OK) {
    139c:	00410593          	addi	a1,sp,4
    13a0:	000d0513          	mv	a0,s10
    13a4:	b7cff0ef          	jal	ra,720 <inode_write>
    13a8:	06051863          	bnez	a0,1418 <file_write+0x208>
        return FS_ERR_IO;
    }

    return bytes_written;
    13ac:	000b8d93          	mv	s11,s7
}
    13b0:	000d8513          	mv	a0,s11
    13b4:	07c12083          	lw	ra,124(sp)
    13b8:	07812403          	lw	s0,120(sp)
    13bc:	07412483          	lw	s1,116(sp)
    13c0:	07012903          	lw	s2,112(sp)
    13c4:	06c12983          	lw	s3,108(sp)
    13c8:	06812a03          	lw	s4,104(sp)
    13cc:	06412a83          	lw	s5,100(sp)
    13d0:	06012b03          	lw	s6,96(sp)
    13d4:	05c12b83          	lw	s7,92(sp)
    13d8:	05812c03          	lw	s8,88(sp)
    13dc:	05412c83          	lw	s9,84(sp)
    13e0:	05012d03          	lw	s10,80(sp)
    13e4:	04c12d83          	lw	s11,76(sp)
    13e8:	08010113          	addi	sp,sp,128
    13ec:	00008067          	ret
    uint32_t bytes_written = 0;
    13f0:	00000b93          	li	s7,0
    13f4:	f9dff06f          	j	1390 <file_write+0x180>
        return FS_ERR_IO;
    13f8:	fff00d93          	li	s11,-1
    13fc:	fb5ff06f          	j	13b0 <file_write+0x1a0>
        return FS_ERR_IS_DIR;
    1400:	ffa00d93          	li	s11,-6
    1404:	fadff06f          	j	13b0 <file_write+0x1a0>
                return FS_ERR_IO;
    1408:	fff00d93          	li	s11,-1
    140c:	fa5ff06f          	j	13b0 <file_write+0x1a0>
            return FS_ERR_IO;
    1410:	fff00d93          	li	s11,-1
    1414:	f9dff06f          	j	13b0 <file_write+0x1a0>
        return FS_ERR_IO;
    1418:	fff00d93          	li	s11,-1
    141c:	f95ff06f          	j	13b0 <file_write+0x1a0>

00001420 <file_truncate>:

int file_truncate(uint32_t ino, uint32_t new_size) {
    1420:	fa010113          	addi	sp,sp,-96
    1424:	04112e23          	sw	ra,92(sp)
    1428:	04812c23          	sw	s0,88(sp)
    142c:	04912a23          	sw	s1,84(sp)
    1430:	05212823          	sw	s2,80(sp)
    1434:	05312623          	sw	s3,76(sp)
    1438:	05412423          	sw	s4,72(sp)
    143c:	00050a13          	mv	s4,a0
    1440:	00058993          	mv	s3,a1
    struct inode in;

    if (inode_read(ino, &in) != FS_OK) {
    1444:	00410593          	addi	a1,sp,4
    1448:	a3cff0ef          	jal	ra,684 <inode_read>
    144c:	08051663          	bnez	a0,14d8 <file_truncate+0xb8>
        return FS_ERR_IO;
    }

    if (in.type != FT_FILE) {
    1450:	00814703          	lbu	a4,8(sp)
    1454:	00100793          	li	a5,1
    1458:	08f71463          	bne	a4,a5,14e0 <file_truncate+0xc0>
        return FS_ERR_IS_DIR;
    }

    /* Free blocks that are no longer needed */
    uint32_t first_free_block = (new_size + BLOCK_SIZE - 1) / BLOCK_SIZE;
    145c:	1ff98713          	addi	a4,s3,511
    1460:	00975493          	srli	s1,a4,0x9
    for (uint32_t i = first_free_block; i < DIRECT_BLOCKS; i++) {
    1464:	000037b7          	lui	a5,0x3
    1468:	3ff78793          	addi	a5,a5,1023 # 33ff <MAX_NAME_LEN+0xfff>
    146c:	02e7ee63          	bltu	a5,a4,14a8 <file_truncate+0x88>
    1470:	00448413          	addi	s0,s1,4
    1474:	00141413          	slli	s0,s0,0x1
    1478:	00410793          	addi	a5,sp,4
    147c:	00878433          	add	s0,a5,s0
    1480:	01900913          	li	s2,25
    1484:	0100006f          	j	1494 <file_truncate+0x74>
    1488:	00148493          	addi	s1,s1,1
    148c:	00240413          	addi	s0,s0,2
    1490:	00996c63          	bltu	s2,s1,14a8 <file_truncate+0x88>
        if (in.blocks[i] != 0) {
    1494:	00045503          	lhu	a0,0(s0)
    1498:	fe0508e3          	beqz	a0,1488 <file_truncate+0x68>
            block_free(in.blocks[i]);
    149c:	980ff0ef          	jal	ra,61c <block_free>
            in.blocks[i] = 0;
    14a0:	00041023          	sh	zero,0(s0)
    14a4:	fe5ff06f          	j	1488 <file_truncate+0x68>
        }
    }

    in.size = new_size;
    14a8:	01312223          	sw	s3,4(sp)
    return inode_write(ino, &in);
    14ac:	00410593          	addi	a1,sp,4
    14b0:	000a0513          	mv	a0,s4
    14b4:	a6cff0ef          	jal	ra,720 <inode_write>
}
    14b8:	05c12083          	lw	ra,92(sp)
    14bc:	05812403          	lw	s0,88(sp)
    14c0:	05412483          	lw	s1,84(sp)
    14c4:	05012903          	lw	s2,80(sp)
    14c8:	04c12983          	lw	s3,76(sp)
    14cc:	04812a03          	lw	s4,72(sp)
    14d0:	06010113          	addi	sp,sp,96
    14d4:	00008067          	ret
        return FS_ERR_IO;
    14d8:	fff00513          	li	a0,-1
    14dc:	fddff06f          	j	14b8 <file_truncate+0x98>
        return FS_ERR_IS_DIR;
    14e0:	ffa00513          	li	a0,-6
    14e4:	fd5ff06f          	j	14b8 <file_truncate+0x98>

000014e8 <file_delete>:

int file_delete(uint32_t dir_ino, const char *name) {
    14e8:	fb010113          	addi	sp,sp,-80
    14ec:	04112623          	sw	ra,76(sp)
    14f0:	04812423          	sw	s0,72(sp)
    14f4:	04912223          	sw	s1,68(sp)
    14f8:	00050413          	mv	s0,a0
    14fc:	00058493          	mv	s1,a1
    uint32_t file_ino;

    /* Find the file */
    int err = dir_lookup(dir_ino, name, &file_ino);
    1500:	03c10613          	addi	a2,sp,60
    1504:	c50ff0ef          	jal	ra,954 <dir_lookup>
    if (err != FS_OK) {
    1508:	00050c63          	beqz	a0,1520 <file_delete+0x38>
        return err;
    }

    /* Free the inode */
    return inode_free(file_ino);
}
    150c:	04c12083          	lw	ra,76(sp)
    1510:	04812403          	lw	s0,72(sp)
    1514:	04412483          	lw	s1,68(sp)
    1518:	05010113          	addi	sp,sp,80
    151c:	00008067          	ret
    if (inode_read(file_ino, &in) != FS_OK) {
    1520:	00010593          	mv	a1,sp
    1524:	03c12503          	lw	a0,60(sp)
    1528:	95cff0ef          	jal	ra,684 <inode_read>
    152c:	02051663          	bnez	a0,1558 <file_delete+0x70>
    if (in.type != FT_FILE) {
    1530:	00414703          	lbu	a4,4(sp)
    1534:	00100793          	li	a5,1
    1538:	02f71463          	bne	a4,a5,1560 <file_delete+0x78>
    err = dir_remove(dir_ino, name);
    153c:	00048593          	mv	a1,s1
    1540:	00040513          	mv	a0,s0
    1544:	fb0ff0ef          	jal	ra,cf4 <dir_remove>
    if (err != FS_OK) {
    1548:	fc0512e3          	bnez	a0,150c <file_delete+0x24>
    return inode_free(file_ino);
    154c:	03c12503          	lw	a0,60(sp)
    1550:	b58ff0ef          	jal	ra,8a8 <inode_free>
    1554:	fb9ff06f          	j	150c <file_delete+0x24>
        return FS_ERR_IO;
    1558:	fff00513          	li	a0,-1
    155c:	fb1ff06f          	j	150c <file_delete+0x24>
        return FS_ERR_IS_DIR;
    1560:	ffa00513          	li	a0,-6
    1564:	fa9ff06f          	j	150c <file_delete+0x24>

00001568 <fs_format>:
/*
 * Filesystem format
 */

int fs_format(uint32_t total_blocks) {
    if (total_blocks > MAX_BLOCKS || total_blocks < 16) {
    1568:	ff050713          	addi	a4,a0,-16
    156c:	3f000793          	li	a5,1008
    1570:	18e7e263          	bltu	a5,a4,16f4 <fs_format+0x18c>
int fs_format(uint32_t total_blocks) {
    1574:	fa010113          	addi	sp,sp,-96
    1578:	04112e23          	sw	ra,92(sp)
    157c:	04812c23          	sw	s0,88(sp)
    1580:	04912a23          	sw	s1,84(sp)
    1584:	05212823          	sw	s2,80(sp)
    1588:	05312623          	sw	s3,76(sp)
    158c:	00050493          	mv	s1,a0
    uint32_t bitmap_blocks = (total_blocks + BLOCK_SIZE * 8 - 1) / (BLOCK_SIZE * 8);
    uint32_t inode_blocks = (MAX_INODES * INODE_SIZE + BLOCK_SIZE - 1) / BLOCK_SIZE;
    uint32_t data_start = 1 + bitmap_blocks + inode_blocks;

    /* Initialize superblock */
    memset(&sb, 0, sizeof(sb));
    1590:	000ff417          	auipc	s0,0xff
    1594:	a7040413          	addi	s0,s0,-1424 # 100000 <sb>
    1598:	20000613          	li	a2,512
    159c:	00000593          	li	a1,0
    15a0:	00040513          	mv	a0,s0
    15a4:	ae9fe0ef          	jal	ra,8c <memset>
    sb.magic = FS_MAGIC;
    15a8:	534657b7          	lui	a5,0x53465
    15ac:	34678793          	addi	a5,a5,838 # 53465346 <__stack_init+0x5326534a>
    15b0:	00f42023          	sw	a5,0(s0)
    sb.total_blocks = total_blocks;
    15b4:	00942223          	sw	s1,4(s0)
    sb.total_inodes = MAX_INODES;
    15b8:	02000793          	li	a5,32
    15bc:	00f42423          	sw	a5,8(s0)
    sb.free_blocks = total_blocks - data_start;
    15c0:	ffa48493          	addi	s1,s1,-6
    15c4:	00942623          	sw	s1,12(s0)
    sb.free_inodes = MAX_INODES - 1;  /* Root inode is used */
    15c8:	01f00793          	li	a5,31
    15cc:	00f42823          	sw	a5,16(s0)
    sb.bitmap_start = 1;
    15d0:	00100793          	li	a5,1
    15d4:	00f42a23          	sw	a5,20(s0)
    sb.bitmap_blocks = bitmap_blocks;
    15d8:	00f42c23          	sw	a5,24(s0)
    sb.inode_start = 1 + bitmap_blocks;
    15dc:	00200793          	li	a5,2
    15e0:	00f42e23          	sw	a5,28(s0)
    sb.inode_blocks = inode_blocks;
    15e4:	00400793          	li	a5,4
    15e8:	02f42023          	sw	a5,32(s0)
    sb.data_start = data_start;
    15ec:	00600793          	li	a5,6
    15f0:	02f42223          	sw	a5,36(s0)

    /* Write superblock */
    if (block_write(0, &sb) != FS_OK) {
    15f4:	00040593          	mv	a1,s0
    15f8:	00000513          	li	a0,0
    15fc:	db9fe0ef          	jal	ra,3b4 <block_write>
    1600:	0e051e63          	bnez	a0,16fc <fs_format+0x194>
        return FS_ERR_IO;
    }

    /* Initialize bitmap - mark metadata blocks as used */
    memset(block_buf, 0, BLOCK_SIZE);
    1604:	20000613          	li	a2,512
    1608:	00000593          	li	a1,0
    160c:	000ff517          	auipc	a0,0xff
    1610:	bf450513          	addi	a0,a0,-1036 # 100200 <block_buf>
    1614:	a79fe0ef          	jal	ra,8c <memset>
    for (uint32_t i = 0; i < data_start; i++) {
    1618:	00000793          	li	a5,0
        uint32_t byte = i / 8;
        uint32_t bit = i % 8;
        block_buf[byte] |= (1 << bit);
    161c:	00040813          	mv	a6,s0
    1620:	00100513          	li	a0,1
    for (uint32_t i = 0; i < data_start; i++) {
    1624:	00600593          	li	a1,6
        uint32_t byte = i / 8;
    1628:	0037d713          	srli	a4,a5,0x3
        block_buf[byte] |= (1 << bit);
    162c:	00e80733          	add	a4,a6,a4
    1630:	00f516b3          	sll	a3,a0,a5
    1634:	20074603          	lbu	a2,512(a4)
    1638:	00c6e6b3          	or	a3,a3,a2
    163c:	20d70023          	sb	a3,512(a4)
    for (uint32_t i = 0; i < data_start; i++) {
    1640:	00178793          	addi	a5,a5,1
    1644:	feb792e3          	bne	a5,a1,1628 <fs_format+0xc0>
    }

    /* Write bitmap block(s) */
    if (block_write(sb.bitmap_start, block_buf) != FS_OK) {
    1648:	000ff597          	auipc	a1,0xff
    164c:	bb858593          	addi	a1,a1,-1096 # 100200 <block_buf>
    1650:	000ff517          	auipc	a0,0xff
    1654:	9c452503          	lw	a0,-1596(a0) # 100014 <sb+0x14>
    1658:	d5dfe0ef          	jal	ra,3b4 <block_write>
    165c:	0a051463          	bnez	a0,1704 <fs_format+0x19c>
            }
        }
    }

    /* Initialize inode table - all inodes free */
    memset(block_buf, 0, BLOCK_SIZE);
    1660:	20000613          	li	a2,512
    1664:	00000593          	li	a1,0
    1668:	000ff517          	auipc	a0,0xff
    166c:	b9850513          	addi	a0,a0,-1128 # 100200 <block_buf>
    1670:	a1dfe0ef          	jal	ra,8c <memset>
    for (uint32_t i = 0; i < inode_blocks; i++) {
    1674:	00000413          	li	s0,0
        if (block_write(sb.inode_start + i, block_buf) != FS_OK) {
    1678:	000ff917          	auipc	s2,0xff
    167c:	98890913          	addi	s2,s2,-1656 # 100000 <sb>
    1680:	000ff497          	auipc	s1,0xff
    1684:	b8048493          	addi	s1,s1,-1152 # 100200 <block_buf>
    for (uint32_t i = 0; i < inode_blocks; i++) {
    1688:	00400993          	li	s3,4
        if (block_write(sb.inode_start + i, block_buf) != FS_OK) {
    168c:	01c92503          	lw	a0,28(s2)
    1690:	00048593          	mv	a1,s1
    1694:	00a40533          	add	a0,s0,a0
    1698:	d1dfe0ef          	jal	ra,3b4 <block_write>
    169c:	06051863          	bnez	a0,170c <fs_format+0x1a4>
    for (uint32_t i = 0; i < inode_blocks; i++) {
    16a0:	00140413          	addi	s0,s0,1
    16a4:	ff3414e3          	bne	s0,s3,168c <fs_format+0x124>
        }
    }

    /* Create root directory (inode 0) */
    struct inode root;
    memset(&root, 0, INODE_SIZE);
    16a8:	03c00613          	li	a2,60
    16ac:	00000593          	li	a1,0
    16b0:	00410513          	addi	a0,sp,4
    16b4:	9d9fe0ef          	jal	ra,8c <memset>
    root.type = FT_DIR;
    16b8:	00200793          	li	a5,2
    16bc:	00f10423          	sb	a5,8(sp)
    root.size = 0;
    16c0:	00012223          	sw	zero,4(sp)

    if (inode_write(ROOT_INODE, &root) != FS_OK) {
    16c4:	00410593          	addi	a1,sp,4
    16c8:	00000513          	li	a0,0
    16cc:	854ff0ef          	jal	ra,720 <inode_write>
    16d0:	00a03533          	snez	a0,a0
    16d4:	40a00533          	neg	a0,a0
        return FS_ERR_IO;
    }

    return FS_OK;
}
    16d8:	05c12083          	lw	ra,92(sp)
    16dc:	05812403          	lw	s0,88(sp)
    16e0:	05412483          	lw	s1,84(sp)
    16e4:	05012903          	lw	s2,80(sp)
    16e8:	04c12983          	lw	s3,76(sp)
    16ec:	06010113          	addi	sp,sp,96
    16f0:	00008067          	ret
        return FS_ERR_INVALID;
    16f4:	ff800513          	li	a0,-8
}
    16f8:	00008067          	ret
        return FS_ERR_IO;
    16fc:	fff00513          	li	a0,-1
    1700:	fd9ff06f          	j	16d8 <fs_format+0x170>
        return FS_ERR_IO;
    1704:	fff00513          	li	a0,-1
    1708:	fd1ff06f          	j	16d8 <fs_format+0x170>
            return FS_ERR_IO;
    170c:	fff00513          	li	a0,-1
    1710:	fc9ff06f          	j	16d8 <fs_format+0x170>

00001714 <fs_mount>:

/*
 * Filesystem mount
 */

int fs_mount(void) {
    1714:	ff010113          	addi	sp,sp,-16
    1718:	00112623          	sw	ra,12(sp)
    /* Read superblock */
    if (block_read(0, &sb) != FS_OK) {
    171c:	000ff597          	auipc	a1,0xff
    1720:	8e458593          	addi	a1,a1,-1820 # 100000 <sb>
    1724:	00000513          	li	a0,0
    1728:	c55fe0ef          	jal	ra,37c <block_read>
    172c:	02051663          	bnez	a0,1758 <fs_mount+0x44>
        return FS_ERR_IO;
    }

    /* Verify magic number */
    if (sb.magic != FS_MAGIC) {
    1730:	000ff717          	auipc	a4,0xff
    1734:	8d072703          	lw	a4,-1840(a4) # 100000 <sb>
    1738:	534657b7          	lui	a5,0x53465
    173c:	34678793          	addi	a5,a5,838 # 53465346 <__stack_init+0x5326534a>
    1740:	00f71863          	bne	a4,a5,1750 <fs_mount+0x3c>
        return FS_ERR_INVALID;
    }

    return FS_OK;
}
    1744:	00c12083          	lw	ra,12(sp)
    1748:	01010113          	addi	sp,sp,16
    174c:	00008067          	ret
        return FS_ERR_INVALID;
    1750:	ff800513          	li	a0,-8
    1754:	ff1ff06f          	j	1744 <fs_mount+0x30>
        return FS_ERR_IO;
    1758:	fff00513          	li	a0,-1
    175c:	fe9ff06f          	j	1744 <fs_mount+0x30>

00001760 <fs_open>:

int fs_open(const char *path, uint32_t *ino)
{
    if (path[0] != '/')
    1760:	00054703          	lbu	a4,0(a0)
    1764:	02f00793          	li	a5,47
    1768:	12f71463          	bne	a4,a5,1890 <fs_open+0x130>
{
    176c:	f8010113          	addi	sp,sp,-128
    1770:	06112e23          	sw	ra,124(sp)
    1774:	06812c23          	sw	s0,120(sp)
    1778:	06912a23          	sw	s1,116(sp)
    177c:	07212823          	sw	s2,112(sp)
    1780:	07312623          	sw	s3,108(sp)
    1784:	07412423          	sw	s4,104(sp)
    1788:	00050493          	mv	s1,a0
    178c:	00058993          	mv	s3,a1
        return FS_ERR_INVALID;

    /* Root directory */
    if (strcmp(path, "/") == 0) {
    1790:	00000597          	auipc	a1,0x0
    1794:	6a058593          	addi	a1,a1,1696 # 1e30 <hex.0+0x18>
    1798:	8b1fe0ef          	jal	ra,48 <strcmp>
    179c:	02050263          	beqz	a0,17c0 <fs_open+0x60>
        *ino = ROOT_INODE;
        return FS_OK;
    }

    uint32_t current_ino = ROOT_INODE;
    const char *p = path + 1;   /* skip leading '/' */
    17a0:	00148413          	addi	s0,s1,1
    char name[MAX_FILENAME];

    while (*p) {
    17a4:	0014c783          	lbu	a5,1(s1)
    uint32_t current_ino = ROOT_INODE;
    17a8:	00000513          	li	a0,0
    while (*p) {
    17ac:	00078e63          	beqz	a5,17c8 <fs_open+0x68>

        /* Extract next path component */
        int i = 0;
        while (*p && *p != '/') {
    17b0:	02f00493          	li	s1,47
            if (i >= MAX_FILENAME - 1)
    17b4:	01b00913          	li	s2,27
        if (*p == '/') {
            struct inode in;
            if (inode_read(next_ino, &in) != FS_OK)
                return FS_ERR_IO;

            if (in.type != FT_DIR)
    17b8:	00200a13          	li	s4,2
    17bc:	04c0006f          	j	1808 <fs_open+0xa8>
        *ino = ROOT_INODE;
    17c0:	0009a023          	sw	zero,0(s3)
        return FS_OK;
    17c4:	0ac0006f          	j	1870 <fs_open+0x110>
    uint32_t current_ino = ROOT_INODE;
    17c8:	00000513          	li	a0,0
        }

        current_ino = next_ino;
    }

    *ino = current_ino;
    17cc:	00a9a023          	sw	a0,0(s3)
    return FS_OK;
    17d0:	00000513          	li	a0,0
    17d4:	09c0006f          	j	1870 <fs_open+0x110>
        name[i] = '\0';
    17d8:	06010713          	addi	a4,sp,96
    17dc:	00f707b3          	add	a5,a4,a5
    17e0:	fe078223          	sb	zero,-28(a5)
        int err = dir_lookup(current_ino, name, &next_ino);
    17e4:	00410613          	addi	a2,sp,4
    17e8:	04410593          	addi	a1,sp,68
    17ec:	968ff0ef          	jal	ra,954 <dir_lookup>
        if (err != FS_OK)
    17f0:	08051063          	bnez	a0,1870 <fs_open+0x110>
        if (*p == '/') {
    17f4:	00044783          	lbu	a5,0(s0)
    17f8:	04978263          	beq	a5,s1,183c <fs_open+0xdc>
        current_ino = next_ino;
    17fc:	00412503          	lw	a0,4(sp)
    while (*p) {
    1800:	00044783          	lbu	a5,0(s0)
    1804:	fc0784e3          	beqz	a5,17cc <fs_open+0x6c>
        while (*p && *p != '/') {
    1808:	00044703          	lbu	a4,0(s0)
        int i = 0;
    180c:	00000793          	li	a5,0
        while (*p && *p != '/') {
    1810:	fc0704e3          	beqz	a4,17d8 <fs_open+0x78>
    1814:	fc9702e3          	beq	a4,s1,17d8 <fs_open+0x78>
            if (i >= MAX_FILENAME - 1)
    1818:	05278a63          	beq	a5,s2,186c <fs_open+0x10c>
            name[i++] = *p++;
    181c:	00140413          	addi	s0,s0,1
    1820:	00178793          	addi	a5,a5,1
    1824:	04410693          	addi	a3,sp,68
    1828:	00f686b3          	add	a3,a3,a5
    182c:	fee68fa3          	sb	a4,-1(a3)
        while (*p && *p != '/') {
    1830:	00044703          	lbu	a4,0(s0)
    1834:	fe0710e3          	bnez	a4,1814 <fs_open+0xb4>
    1838:	fa1ff06f          	j	17d8 <fs_open+0x78>
            if (inode_read(next_ino, &in) != FS_OK)
    183c:	00810593          	addi	a1,sp,8
    1840:	00412503          	lw	a0,4(sp)
    1844:	e41fe0ef          	jal	ra,684 <inode_read>
    1848:	00051a63          	bnez	a0,185c <fs_open+0xfc>
            if (in.type != FT_DIR)
    184c:	00c14783          	lbu	a5,12(sp)
    1850:	01479a63          	bne	a5,s4,1864 <fs_open+0x104>
            p++;   /* skip '/' */
    1854:	00140413          	addi	s0,s0,1
    1858:	fa5ff06f          	j	17fc <fs_open+0x9c>
                return FS_ERR_IO;
    185c:	fff00513          	li	a0,-1
    1860:	0100006f          	j	1870 <fs_open+0x110>
                return FS_ERR_NOT_DIR;
    1864:	ffb00513          	li	a0,-5
    1868:	0080006f          	j	1870 <fs_open+0x110>
                return FS_ERR_INVALID;   /* name too long */
    186c:	ff800513          	li	a0,-8
}
    1870:	07c12083          	lw	ra,124(sp)
    1874:	07812403          	lw	s0,120(sp)
    1878:	07412483          	lw	s1,116(sp)
    187c:	07012903          	lw	s2,112(sp)
    1880:	06c12983          	lw	s3,108(sp)
    1884:	06812a03          	lw	s4,104(sp)
    1888:	08010113          	addi	sp,sp,128
    188c:	00008067          	ret
        return FS_ERR_INVALID;
    1890:	ff800513          	li	a0,-8
}
    1894:	00008067          	ret

00001898 <main>:

/*
 * Main function - demonstrates filesystem operations
 */

int main(void) {
    1898:	f9010113          	addi	sp,sp,-112
    189c:	06112623          	sw	ra,108(sp)
    18a0:	06812423          	sw	s0,104(sp)
    18a4:	06912223          	sw	s1,100(sp)
    18a8:	07212023          	sw	s2,96(sp)
    18ac:	05312e23          	sw	s3,92(sp)
    18b0:	05412c23          	sw	s4,88(sp)
    18b4:	05512a23          	sw	s5,84(sp)
    int result;

    printf("=== Simple Unix-like Filesystem Demo ===\n\n");
    18b8:	00000517          	auipc	a0,0x0
    18bc:	57c50513          	addi	a0,a0,1404 # 1e34 <hex.0+0x1c>
    18c0:	945fe0ef          	jal	ra,204 <printf>

    /* Format the filesystem with 256 blocks (128KB) */
    printf("Formatting filesystem with 256 blocks...\n");
    18c4:	00000517          	auipc	a0,0x0
    18c8:	59c50513          	addi	a0,a0,1436 # 1e60 <hex.0+0x48>
    18cc:	939fe0ef          	jal	ra,204 <printf>
    result = fs_format(256);
    18d0:	10000513          	li	a0,256
    18d4:	c95ff0ef          	jal	ra,1568 <fs_format>
    if (result != FS_OK) {
    18d8:	36051a63          	bnez	a0,1c4c <main+0x3b4>
        printf("ERROR: fs_format failed with code %d\n", result);
        return result;
    }
    printf("  Superblock at block 0\n");
    18dc:	00000517          	auipc	a0,0x0
    18e0:	5d850513          	addi	a0,a0,1496 # 1eb4 <hex.0+0x9c>
    18e4:	921fe0ef          	jal	ra,204 <printf>
    printf("  Bitmap starts at block %u (%u blocks)\n", sb.bitmap_start, sb.bitmap_blocks);
    18e8:	000fe417          	auipc	s0,0xfe
    18ec:	71840413          	addi	s0,s0,1816 # 100000 <sb>
    18f0:	01842603          	lw	a2,24(s0)
    18f4:	01442583          	lw	a1,20(s0)
    18f8:	00000517          	auipc	a0,0x0
    18fc:	5d850513          	addi	a0,a0,1496 # 1ed0 <hex.0+0xb8>
    1900:	905fe0ef          	jal	ra,204 <printf>
    printf("  Inode table starts at block %u (%u blocks)\n", sb.inode_start, sb.inode_blocks);
    1904:	02042603          	lw	a2,32(s0)
    1908:	01c42583          	lw	a1,28(s0)
    190c:	00000517          	auipc	a0,0x0
    1910:	5f050513          	addi	a0,a0,1520 # 1efc <hex.0+0xe4>
    1914:	8f1fe0ef          	jal	ra,204 <printf>
    printf("  Data area starts at block %u\n", sb.data_start);
    1918:	02442583          	lw	a1,36(s0)
    191c:	00000517          	auipc	a0,0x0
    1920:	61050513          	addi	a0,a0,1552 # 1f2c <hex.0+0x114>
    1924:	8e1fe0ef          	jal	ra,204 <printf>
    printf("  Free blocks: %u, Free inodes: %u\n", sb.free_blocks, sb.free_inodes);
    1928:	01042603          	lw	a2,16(s0)
    192c:	00c42583          	lw	a1,12(s0)
    1930:	00000517          	auipc	a0,0x0
    1934:	61c50513          	addi	a0,a0,1564 # 1f4c <hex.0+0x134>
    1938:	8cdfe0ef          	jal	ra,204 <printf>
    printf("Format complete.\n\n");
    193c:	00000517          	auipc	a0,0x0
    1940:	63450513          	addi	a0,a0,1588 # 1f70 <hex.0+0x158>
    1944:	8c1fe0ef          	jal	ra,204 <printf>

    /* Mount the filesystem */
    printf("Mounting filesystem...\n");
    1948:	00000517          	auipc	a0,0x0
    194c:	63c50513          	addi	a0,a0,1596 # 1f84 <hex.0+0x16c>
    1950:	8b5fe0ef          	jal	ra,204 <printf>
    result = fs_mount();
    1954:	dc1ff0ef          	jal	ra,1714 <fs_mount>
    1958:	00050413          	mv	s0,a0
    if (result != FS_OK) {
    195c:	32051663          	bnez	a0,1c88 <main+0x3f0>
        printf("ERROR: fs_mount failed with code %d\n", result);
        return result;
    }
    printf("Filesystem mounted. Magic: %x\n\n", sb.magic);
    1960:	000fe597          	auipc	a1,0xfe
    1964:	6a05a583          	lw	a1,1696(a1) # 100000 <sb>
    1968:	00000517          	auipc	a0,0x0
    196c:	65c50513          	addi	a0,a0,1628 # 1fc4 <hex.0+0x1ac>
    1970:	895fe0ef          	jal	ra,204 <printf>

    /* Create a test file in root directory */
    printf("Creating file 'hello.txt' in root directory...\n");
    1974:	00000517          	auipc	a0,0x0
    1978:	67050513          	addi	a0,a0,1648 # 1fe4 <hex.0+0x1cc>
    197c:	889fe0ef          	jal	ra,204 <printf>
    int file_ino = file_create(ROOT_INODE, "hello.txt");
    1980:	00000597          	auipc	a1,0x0
    1984:	69458593          	addi	a1,a1,1684 # 2014 <hex.0+0x1fc>
    1988:	00000513          	li	a0,0
    198c:	e74ff0ef          	jal	ra,1000 <file_create>
    1990:	00050413          	mv	s0,a0
    if (file_ino < 0) {
    1994:	30054463          	bltz	a0,1c9c <main+0x404>
        printf("ERROR: file_create failed with code %d\n", file_ino);
        return file_ino;
    }
    printf("  File created with inode %d\n", file_ino);
    1998:	00050593          	mv	a1,a0
    199c:	00000517          	auipc	a0,0x0
    19a0:	6ac50513          	addi	a0,a0,1708 # 2048 <hex.0+0x230>
    19a4:	861fe0ef          	jal	ra,204 <printf>

    /* Write some data to the file */
    const char *message = "Hello, filesystem!";
    printf("Writing '%s' to file...\n", message);
    19a8:	00000597          	auipc	a1,0x0
    19ac:	6c058593          	addi	a1,a1,1728 # 2068 <hex.0+0x250>
    19b0:	00000517          	auipc	a0,0x0
    19b4:	6cc50513          	addi	a0,a0,1740 # 207c <hex.0+0x264>
    19b8:	84dfe0ef          	jal	ra,204 <printf>
    result = file_write(file_ino, 0, message, 18);
    19bc:	00040993          	mv	s3,s0
    19c0:	01200693          	li	a3,18
    19c4:	00000617          	auipc	a2,0x0
    19c8:	6a460613          	addi	a2,a2,1700 # 2068 <hex.0+0x250>
    19cc:	00000593          	li	a1,0
    19d0:	00040513          	mv	a0,s0
    19d4:	83dff0ef          	jal	ra,1210 <file_write>
    19d8:	00050413          	mv	s0,a0
    if (result < 0) {
    19dc:	2c054a63          	bltz	a0,1cb0 <main+0x418>
        printf("ERROR: file_write failed with code %d\n", result);
        return result;
    }
    printf("  Wrote %d bytes\n\n", result);
    19e0:	00050593          	mv	a1,a0
    19e4:	00000517          	auipc	a0,0x0
    19e8:	6dc50513          	addi	a0,a0,1756 # 20c0 <hex.0+0x2a8>
    19ec:	819fe0ef          	jal	ra,204 <printf>

    /* Create a subdirectory */
    printf("Creating directory 'subdir' in root...\n");
    19f0:	00000517          	auipc	a0,0x0
    19f4:	6e450513          	addi	a0,a0,1764 # 20d4 <hex.0+0x2bc>
    19f8:	80dfe0ef          	jal	ra,204 <printf>
    int subdir_ino = fs_mkdir(ROOT_INODE, "subdir");
    19fc:	00000597          	auipc	a1,0x0
    1a00:	70058593          	addi	a1,a1,1792 # 20fc <hex.0+0x2e4>
    1a04:	00000513          	li	a0,0
    1a08:	c3cff0ef          	jal	ra,e44 <fs_mkdir>
    1a0c:	00050413          	mv	s0,a0
    if (subdir_ino < 0) {
    1a10:	2a054a63          	bltz	a0,1cc4 <main+0x42c>
        printf("ERROR: fs_mkdir failed with code %d\n", subdir_ino);
        return subdir_ino;
    }
    printf("  Directory created with inode %d\n\n", subdir_ino);
    1a14:	00050593          	mv	a1,a0
    1a18:	00000517          	auipc	a0,0x0
    1a1c:	71450513          	addi	a0,a0,1812 # 212c <hex.0+0x314>
    1a20:	fe4fe0ef          	jal	ra,204 <printf>

    /* Create a file in the subdirectory */
    printf("Creating file 'test.txt' in subdir...\n");
    1a24:	00000517          	auipc	a0,0x0
    1a28:	72c50513          	addi	a0,a0,1836 # 2150 <hex.0+0x338>
    1a2c:	fd8fe0ef          	jal	ra,204 <printf>
    int file2_ino = file_create(subdir_ino, "test.txt");
    1a30:	00001597          	auipc	a1,0x1
    1a34:	98058593          	addi	a1,a1,-1664 # 23b0 <hex.0+0x598>
    1a38:	00040513          	mv	a0,s0
    1a3c:	dc4ff0ef          	jal	ra,1000 <file_create>
    1a40:	00050913          	mv	s2,a0
    if (file2_ino < 0) {
    1a44:	28054a63          	bltz	a0,1cd8 <main+0x440>
        printf("ERROR: file_create failed with code %d\n", file2_ino);
        return file2_ino;
    }
    printf("  File created with inode %d\n", file2_ino);
    1a48:	00050593          	mv	a1,a0
    1a4c:	00000517          	auipc	a0,0x0
    1a50:	5fc50513          	addi	a0,a0,1532 # 2048 <hex.0+0x230>
    1a54:	fb0fe0ef          	jal	ra,204 <printf>

    /* Write data to the second file */
    const char *message2 = "This is a test file in a subdirectory.";
    printf("Writing to subdir/test.txt...\n");
    1a58:	00000517          	auipc	a0,0x0
    1a5c:	72050513          	addi	a0,a0,1824 # 2178 <hex.0+0x360>
    1a60:	fa4fe0ef          	jal	ra,204 <printf>
    result = file_write(file2_ino, 0, message2, 39);
    1a64:	02700693          	li	a3,39
    1a68:	00000617          	auipc	a2,0x0
    1a6c:	73060613          	addi	a2,a2,1840 # 2198 <hex.0+0x380>
    1a70:	00000593          	li	a1,0
    1a74:	00090513          	mv	a0,s2
    1a78:	f98ff0ef          	jal	ra,1210 <file_write>
    1a7c:	00050493          	mv	s1,a0
    if (result < 0) {
    1a80:	26054863          	bltz	a0,1cf0 <main+0x458>
        printf("ERROR: file_write failed with code %d\n", result);
        return result;
    }
    printf("  Wrote %d bytes\n\n", result);
    1a84:	00050593          	mv	a1,a0
    1a88:	00000517          	auipc	a0,0x0
    1a8c:	63850513          	addi	a0,a0,1592 # 20c0 <hex.0+0x2a8>
    1a90:	f74fe0ef          	jal	ra,204 <printf>

    /* Read back the data from first file */
    printf("Reading back from 'hello.txt'...\n");
    1a94:	00000517          	auipc	a0,0x0
    1a98:	72c50513          	addi	a0,a0,1836 # 21c0 <hex.0+0x3a8>
    1a9c:	f68fe0ef          	jal	ra,204 <printf>
    char read_buf[64];
    memset(read_buf, 0, 64);
    1aa0:	04000613          	li	a2,64
    1aa4:	00000593          	li	a1,0
    1aa8:	01010513          	addi	a0,sp,16
    1aac:	de0fe0ef          	jal	ra,8c <memset>
    result = file_read(file_ino, 0, read_buf, 18);
    1ab0:	01200693          	li	a3,18
    1ab4:	01010613          	addi	a2,sp,16
    1ab8:	00000593          	li	a1,0
    1abc:	00098513          	mv	a0,s3
    1ac0:	df0ff0ef          	jal	ra,10b0 <file_read>
    1ac4:	00050493          	mv	s1,a0
    if (result < 0) {
    1ac8:	24054063          	bltz	a0,1d08 <main+0x470>
        printf("ERROR: file_read failed with code %d\n", result);
        return result;
    }
    printf("  Read %d bytes: '%s'\n\n", result, read_buf);
    1acc:	01010613          	addi	a2,sp,16
    1ad0:	00050593          	mv	a1,a0
    1ad4:	00000517          	auipc	a0,0x0
    1ad8:	73850513          	addi	a0,a0,1848 # 220c <hex.0+0x3f4>
    1adc:	f28fe0ef          	jal	ra,204 <printf>

    /* Look up the subdir we created */
    printf("Looking up 'subdir' in root directory...\n");
    1ae0:	00000517          	auipc	a0,0x0
    1ae4:	74450513          	addi	a0,a0,1860 # 2224 <hex.0+0x40c>
    1ae8:	f1cfe0ef          	jal	ra,204 <printf>
    uint32_t subdir2_ino;
    result = dir_lookup(ROOT_INODE, "subdir", &subdir2_ino);
    1aec:	00c10613          	addi	a2,sp,12
    1af0:	00000597          	auipc	a1,0x0
    1af4:	60c58593          	addi	a1,a1,1548 # 20fc <hex.0+0x2e4>
    1af8:	00000513          	li	a0,0
    1afc:	e59fe0ef          	jal	ra,954 <dir_lookup>
    1b00:	00050493          	mv	s1,a0
    if (result != FS_OK) {
    1b04:	20051e63          	bnez	a0,1d20 <main+0x488>
        printf("ERROR: dir_lookup failed with code %d\n", result);
        return result;
    }
    printf("  Found at inode %u\n", subdir2_ino);
    1b08:	00c12583          	lw	a1,12(sp)
    1b0c:	00000517          	auipc	a0,0x0
    1b10:	76c50513          	addi	a0,a0,1900 # 2278 <hex.0+0x460>
    1b14:	ef0fe0ef          	jal	ra,204 <printf>

    /* Verify it's the same inode */
    if (subdir2_ino != (uint32_t)subdir_ino) {
    1b18:	00c12603          	lw	a2,12(sp)
    1b1c:	20c41e63          	bne	s0,a2,1d38 <main+0x4a0>
        printf("ERROR: Inode mismatch! Expected %d, got %u\n", subdir_ino, subdir2_ino);
        return FS_ERR_INVALID;
    }

    /* Look up the file we created */
    printf("Looking up 'test.txt' in root directory...\n");
    1b20:	00000517          	auipc	a0,0x0
    1b24:	79c50513          	addi	a0,a0,1948 # 22bc <hex.0+0x4a4>
    1b28:	edcfe0ef          	jal	ra,204 <printf>
    uint32_t found2_ino;
    result = dir_lookup(subdir2_ino, "test.txt", &found2_ino);
    1b2c:	00810613          	addi	a2,sp,8
    1b30:	00001597          	auipc	a1,0x1
    1b34:	88058593          	addi	a1,a1,-1920 # 23b0 <hex.0+0x598>
    1b38:	00c12503          	lw	a0,12(sp)
    1b3c:	e19fe0ef          	jal	ra,954 <dir_lookup>
    1b40:	00050413          	mv	s0,a0
    if (result != FS_OK) {
    1b44:	20051663          	bnez	a0,1d50 <main+0x4b8>
        printf("ERROR: dir_lookup failed with code %d\n", result);
        return result;
    }
    printf("  Found at inode %u\n", found2_ino);
    1b48:	00812583          	lw	a1,8(sp)
    1b4c:	00000517          	auipc	a0,0x0
    1b50:	72c50513          	addi	a0,a0,1836 # 2278 <hex.0+0x460>
    1b54:	eb0fe0ef          	jal	ra,204 <printf>

    /* Verify it's the same inode */
    if (found2_ino != (uint32_t)file2_ino) {
    1b58:	00812483          	lw	s1,8(sp)
    1b5c:	20991463          	bne	s2,s1,1d64 <main+0x4cc>
        printf("ERROR: Inode mismatch! Expected %d, got %u\n", file2_ino, found2_ino);
        return FS_ERR_INVALID;
    }
    printf("  Inode verified correct.\n\n");
    1b60:	00000517          	auipc	a0,0x0
    1b64:	78850513          	addi	a0,a0,1928 # 22e8 <hex.0+0x4d0>
    1b68:	e9cfe0ef          	jal	ra,204 <printf>

    memset(read_buf, 0, 64);
    1b6c:	04000613          	li	a2,64
    1b70:	00000593          	li	a1,0
    1b74:	01010513          	addi	a0,sp,16
    1b78:	d14fe0ef          	jal	ra,8c <memset>
    result = file_read(found2_ino, 0, read_buf, 39);
    1b7c:	02700693          	li	a3,39
    1b80:	01010613          	addi	a2,sp,16
    1b84:	00000593          	li	a1,0
    1b88:	00812503          	lw	a0,8(sp)
    1b8c:	d24ff0ef          	jal	ra,10b0 <file_read>
    1b90:	00050413          	mv	s0,a0
    if (result < 0) {
    1b94:	1e054663          	bltz	a0,1d80 <main+0x4e8>
        printf("ERROR: file_read failed with code %d\n", result);
        return result;
    }
    printf("  Read %d bytes: '%s'\n\n", result, read_buf);
    1b98:	01010613          	addi	a2,sp,16
    1b9c:	00050593          	mv	a1,a0
    1ba0:	00000517          	auipc	a0,0x0
    1ba4:	66c50513          	addi	a0,a0,1644 # 220c <hex.0+0x3f4>
    1ba8:	e5cfe0ef          	jal	ra,204 <printf>

    /* Print final stats */
    printf("=== Final Filesystem State ===\n");
    1bac:	00000517          	auipc	a0,0x0
    1bb0:	75850513          	addi	a0,a0,1880 # 2304 <hex.0+0x4ec>
    1bb4:	e50fe0ef          	jal	ra,204 <printf>
    printf("  Total blocks: %u\n", sb.total_blocks);
    1bb8:	000fe417          	auipc	s0,0xfe
    1bbc:	44840413          	addi	s0,s0,1096 # 100000 <sb>
    1bc0:	00442583          	lw	a1,4(s0)
    1bc4:	00000517          	auipc	a0,0x0
    1bc8:	76050513          	addi	a0,a0,1888 # 2324 <hex.0+0x50c>
    1bcc:	e38fe0ef          	jal	ra,204 <printf>
    printf("  Free blocks: %u\n", sb.free_blocks);
    1bd0:	00c42583          	lw	a1,12(s0)
    1bd4:	00000517          	auipc	a0,0x0
    1bd8:	76450513          	addi	a0,a0,1892 # 2338 <hex.0+0x520>
    1bdc:	e28fe0ef          	jal	ra,204 <printf>
    printf("  Total inodes: %u\n", sb.total_inodes);
    1be0:	00842583          	lw	a1,8(s0)
    1be4:	00000517          	auipc	a0,0x0
    1be8:	76850513          	addi	a0,a0,1896 # 234c <hex.0+0x534>
    1bec:	e18fe0ef          	jal	ra,204 <printf>
    printf("  Free inodes: %u\n", sb.free_inodes);
    1bf0:	01042583          	lw	a1,16(s0)
    1bf4:	00000517          	auipc	a0,0x0
    1bf8:	76c50513          	addi	a0,a0,1900 # 2360 <hex.0+0x548>
    1bfc:	e08fe0ef          	jal	ra,204 <printf>

    printf("Opening file '/subdir/test.txt' using fs_open...\n");
    1c00:	00000517          	auipc	a0,0x0
    1c04:	77450513          	addi	a0,a0,1908 # 2374 <hex.0+0x55c>
    1c08:	dfcfe0ef          	jal	ra,204 <printf>

    uint32_t opened_ino;
    result = fs_open("/subdir/test.txt", &opened_ino);
    1c0c:	00410593          	addi	a1,sp,4
    1c10:	00000517          	auipc	a0,0x0
    1c14:	79850513          	addi	a0,a0,1944 # 23a8 <hex.0+0x590>
    1c18:	b49ff0ef          	jal	ra,1760 <fs_open>
    1c1c:	00050413          	mv	s0,a0
    if (result != FS_OK) {
    1c20:	16051a63          	bnez	a0,1d94 <main+0x4fc>
        printf("ERROR: fs_open failed with code %d\n", result);
        return result;
    }

    printf("  fs_open returned inode %u\n", opened_ino);
    1c24:	00412583          	lw	a1,4(sp)
    1c28:	00000517          	auipc	a0,0x0
    1c2c:	7b850513          	addi	a0,a0,1976 # 23e0 <hex.0+0x5c8>
    1c30:	dd4fe0ef          	jal	ra,204 <printf>

    /* Verify inode matches earlier created file */
    if (opened_ino != (uint32_t)file2_ino) {
    1c34:	00412603          	lw	a2,4(sp)
    1c38:	16c49863          	bne	s1,a2,1da8 <main+0x510>
        printf("ERROR: Inode mismatch! Expected %d, got %u\n",
               file2_ino, opened_ino);
        return FS_ERR_INVALID;
    }

    printf("  Inode verified correct.\n\n");
    1c3c:	00000517          	auipc	a0,0x0
    1c40:	6ac50513          	addi	a0,a0,1708 # 22e8 <hex.0+0x4d0>
    1c44:	dc0fe0ef          	jal	ra,204 <printf>

    return 0;
    1c48:	0180006f          	j	1c60 <main+0x3c8>
    1c4c:	00050413          	mv	s0,a0
        printf("ERROR: fs_format failed with code %d\n", result);
    1c50:	00050593          	mv	a1,a0
    1c54:	00000517          	auipc	a0,0x0
    1c58:	23850513          	addi	a0,a0,568 # 1e8c <hex.0+0x74>
    1c5c:	da8fe0ef          	jal	ra,204 <printf>
}
    1c60:	00040513          	mv	a0,s0
    1c64:	06c12083          	lw	ra,108(sp)
    1c68:	06812403          	lw	s0,104(sp)
    1c6c:	06412483          	lw	s1,100(sp)
    1c70:	06012903          	lw	s2,96(sp)
    1c74:	05c12983          	lw	s3,92(sp)
    1c78:	05812a03          	lw	s4,88(sp)
    1c7c:	05412a83          	lw	s5,84(sp)
    1c80:	07010113          	addi	sp,sp,112
    1c84:	00008067          	ret
        printf("ERROR: fs_mount failed with code %d\n", result);
    1c88:	00050593          	mv	a1,a0
    1c8c:	00000517          	auipc	a0,0x0
    1c90:	31050513          	addi	a0,a0,784 # 1f9c <hex.0+0x184>
    1c94:	d70fe0ef          	jal	ra,204 <printf>
        return result;
    1c98:	fc9ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: file_create failed with code %d\n", file_ino);
    1c9c:	00050593          	mv	a1,a0
    1ca0:	00000517          	auipc	a0,0x0
    1ca4:	38050513          	addi	a0,a0,896 # 2020 <hex.0+0x208>
    1ca8:	d5cfe0ef          	jal	ra,204 <printf>
        return file_ino;
    1cac:	fb5ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: file_write failed with code %d\n", result);
    1cb0:	00050593          	mv	a1,a0
    1cb4:	00000517          	auipc	a0,0x0
    1cb8:	3e450513          	addi	a0,a0,996 # 2098 <hex.0+0x280>
    1cbc:	d48fe0ef          	jal	ra,204 <printf>
        return result;
    1cc0:	fa1ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: fs_mkdir failed with code %d\n", subdir_ino);
    1cc4:	00050593          	mv	a1,a0
    1cc8:	00000517          	auipc	a0,0x0
    1ccc:	43c50513          	addi	a0,a0,1084 # 2104 <hex.0+0x2ec>
    1cd0:	d34fe0ef          	jal	ra,204 <printf>
        return subdir_ino;
    1cd4:	f8dff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: file_create failed with code %d\n", file2_ino);
    1cd8:	00050593          	mv	a1,a0
    1cdc:	00000517          	auipc	a0,0x0
    1ce0:	34450513          	addi	a0,a0,836 # 2020 <hex.0+0x208>
    1ce4:	d20fe0ef          	jal	ra,204 <printf>
        return file2_ino;
    1ce8:	00090413          	mv	s0,s2
    1cec:	f75ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: file_write failed with code %d\n", result);
    1cf0:	00050593          	mv	a1,a0
    1cf4:	00000517          	auipc	a0,0x0
    1cf8:	3a450513          	addi	a0,a0,932 # 2098 <hex.0+0x280>
    1cfc:	d08fe0ef          	jal	ra,204 <printf>
        return result;
    1d00:	00048413          	mv	s0,s1
    1d04:	f5dff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: file_read failed with code %d\n", result);
    1d08:	00050593          	mv	a1,a0
    1d0c:	00000517          	auipc	a0,0x0
    1d10:	4d850513          	addi	a0,a0,1240 # 21e4 <hex.0+0x3cc>
    1d14:	cf0fe0ef          	jal	ra,204 <printf>
        return result;
    1d18:	00048413          	mv	s0,s1
    1d1c:	f45ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: dir_lookup failed with code %d\n", result);
    1d20:	00050593          	mv	a1,a0
    1d24:	00000517          	auipc	a0,0x0
    1d28:	52c50513          	addi	a0,a0,1324 # 2250 <hex.0+0x438>
    1d2c:	cd8fe0ef          	jal	ra,204 <printf>
        return result;
    1d30:	00048413          	mv	s0,s1
    1d34:	f2dff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: Inode mismatch! Expected %d, got %u\n", subdir_ino, subdir2_ino);
    1d38:	00040593          	mv	a1,s0
    1d3c:	00000517          	auipc	a0,0x0
    1d40:	55450513          	addi	a0,a0,1364 # 2290 <hex.0+0x478>
    1d44:	cc0fe0ef          	jal	ra,204 <printf>
        return FS_ERR_INVALID;
    1d48:	ff800413          	li	s0,-8
    1d4c:	f15ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: dir_lookup failed with code %d\n", result);
    1d50:	00050593          	mv	a1,a0
    1d54:	00000517          	auipc	a0,0x0
    1d58:	4fc50513          	addi	a0,a0,1276 # 2250 <hex.0+0x438>
    1d5c:	ca8fe0ef          	jal	ra,204 <printf>
        return result;
    1d60:	f01ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: Inode mismatch! Expected %d, got %u\n", file2_ino, found2_ino);
    1d64:	00048613          	mv	a2,s1
    1d68:	00090593          	mv	a1,s2
    1d6c:	00000517          	auipc	a0,0x0
    1d70:	52450513          	addi	a0,a0,1316 # 2290 <hex.0+0x478>
    1d74:	c90fe0ef          	jal	ra,204 <printf>
        return FS_ERR_INVALID;
    1d78:	ff800413          	li	s0,-8
    1d7c:	ee5ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: file_read failed with code %d\n", result);
    1d80:	00050593          	mv	a1,a0
    1d84:	00000517          	auipc	a0,0x0
    1d88:	46050513          	addi	a0,a0,1120 # 21e4 <hex.0+0x3cc>
    1d8c:	c78fe0ef          	jal	ra,204 <printf>
        return result;
    1d90:	ed1ff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: fs_open failed with code %d\n", result);
    1d94:	00050593          	mv	a1,a0
    1d98:	00000517          	auipc	a0,0x0
    1d9c:	62450513          	addi	a0,a0,1572 # 23bc <hex.0+0x5a4>
    1da0:	c64fe0ef          	jal	ra,204 <printf>
        return result;
    1da4:	ebdff06f          	j	1c60 <main+0x3c8>
        printf("ERROR: Inode mismatch! Expected %d, got %u\n",
    1da8:	00090593          	mv	a1,s2
    1dac:	00000517          	auipc	a0,0x0
    1db0:	4e450513          	addi	a0,a0,1252 # 2290 <hex.0+0x478>
    1db4:	c50fe0ef          	jal	ra,204 <printf>
        return FS_ERR_INVALID;
    1db8:	ff800413          	li	s0,-8
    1dbc:	ea5ff06f          	j	1c60 <main+0x3c8>
