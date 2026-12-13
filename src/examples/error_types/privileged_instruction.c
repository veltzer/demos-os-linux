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
#include <stdlib.h>	// for EXIT_SUCCESS

/*
 * This example tries to run a privileged instruction in user space.
 *
 * 'hlt' stops the CPU until the next interrupt, and is allowed only in
 * ring 0 (the kernel). In user space (ring 3) the CPU refuses to run it
 * and raises a general protection fault, which the kernel turns into
 * a SIGSEGV for the process. So although the instruction is "illegal" for
 * us, the signal is SIGSEGV and not SIGILL: SIGILL is for an opcode that
 * the CPU does not recognize at all (try 'ud2' instead of 'hlt' to see it).
 *
 * This example is x86 only.
 */

int main(void) {
	__asm__("hlt");
	return EXIT_SUCCESS;
}
