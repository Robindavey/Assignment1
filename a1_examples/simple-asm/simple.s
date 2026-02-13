# Example software running in Logisim RISC-V Computer System model by Pavel Gladyshev
# licensed under Creative Commons Attribution International license 4.0
#
# This is a simple program written in RISC-V assembly language 

	.text            

	la t0, 0xffff0010         # TTY display output MMIO register
	li t1, 0
	addi t1, t1, 2
	addi t1, t1, 4
	addi t1, t1, 7
	addi t1, t1, 0
	addi t1, t1, 2
	addi t1, t1, 8
	addi t1, t1, 5
	addi t1, t1, 9
	li t2, 8
	div t1, t1, t2
	sw t1, 0(t0)

halt:
	j halt                    # keep looping forever after program finishes
