/*
 * Simple example of a C program for RISC-V, by Pavel Gladyshev
 * Licensed under Creative Commons Attribution International License 4.0
 */

#define CONSOLE_DATA  (*(volatile int*)0xFFFF0010)

void putchar(int c) {
    CONSOLE_DATA = c;
}

void puts(const char *s) {
    while (*s != '\0') {
        putchar(*s);
        s++;
    }
}
int calc(char *studNum)
{
	int sums = 0;
	int i = 0;
	while (i < 8)
		{
		sums += studNum[i] - '0';
		i++;
		}
	return sums / 8;
	}


int main(void) {
    const char string[1] = {(calc("24702859"))}; // no '0' so we have the correct position in memory
    puts(string);
}
