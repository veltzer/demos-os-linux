/*
 * This file is part of the demos-os-linux package.
 * Copyright (C) 2011-2026 Mark Veltzer <mark.veltzer@gmail.com>
 *
 * demos-os-linux is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * demos-os-linux is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with demos-os-linux. If not, see <http://www.gnu.org/licenses/>.
 */

#include <firstinclude.h>
#include <stdio.h>	// for printf(3)
#include <stdlib.h>	// for EXIT_SUCCESS

/*
 * This example prints the current privilege level from user space.
 *
 * On x86 the two lower bits of the CS segment register are the Current
 * Privilege Level (CPL), which is the ring that the CPU is running in.
 * User code runs in ring 3, so this prints 3.
 *
 * The kernel side of this demo is src/kernel/mod_cpl.c, which reads the
 * same register and prints 0 to the kernel log. Load it with:
 *	scripts/kmod.sh insmod src/kernel mod_cpl_mod
 *	scripts/kmod.sh dmesg
 *	scripts/kmod.sh rmmod src/kernel mod_cpl_mod
 *
 * For what happens when ring 3 tries an instruction that only ring 0 may
 * run see src/examples/error_types/privileged_instruction.c
 *
 * This example is x86 only.
 */

int main(void) {
	unsigned short cs;
	__asm__ volatile ("mov %%cs, %0" : "=r" (cs));
	printf("CS = 0x%04hx, CPL (CS & 3) = %u\n", cs, cs & 3U);
	return EXIT_SUCCESS;
}
