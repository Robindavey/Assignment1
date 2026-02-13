/*
 * Console output functions for RISC-V
 * Licensed under Creative Commons Attribution International License 4.0
 */

#ifndef CONSOLE_H
#define CONSOLE_H

#include "types.h"

void putchar(int c);
void puts(const char *s);
void put_int(int n);
void put_uint(uint32_t n);
void put_hex(uint32_t n);
void printf(const char *fmt, ...);

#endif /* CONSOLE_H */
