// SPDX-License-Identifier: GPL-2.0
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

#include <linux/module.h> /* for the MODULE_*, module_* */
#include <linux/kernel.h> /* for pr_info() */

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Mark Veltzer");
MODULE_DESCRIPTION("Show the current privilege level (the two lower bits of CS) from kernel space");

/*
 *	On x86 the two lower bits of the CS segment register are the
 *	Current Privilege Level (CPL), which is the ring that the CPU is
 *	running in. Kernel code runs in ring 0, so this module prints 0 both
 *	when it is loaded and when it is unloaded.
 *
 *	The user space side of this demo is src/examples/cpu/cpl.c, which
 *	reads the same register and prints 3.
 *
 *	This example is x86 only.
 */
static unsigned int read_cpl(unsigned short *cs_out)
{
	unsigned short cs;

	asm volatile ("mov %%cs, %0" : "=r" (cs));
	*cs_out = cs;
	return cs & 3;
}

static int __init mod_init(void)
{
	unsigned short cs;
	unsigned int cpl = read_cpl(&cs);

	pr_info("load: CS = 0x%04hx, CPL (CS & 3) = %u\n", cs, cpl);
	return 0;
}

static void __exit mod_exit(void)
{
	unsigned short cs;
	unsigned int cpl = read_cpl(&cs);

	pr_info("unload: CS = 0x%04hx, CPL (CS & 3) = %u\n", cs, cpl);
}

module_init(mod_init);
module_exit(mod_exit);
