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
#include <sys/types.h>	// for getpid(2)
#include <unistd.h>	// for getpid(2), write(2)

static int func_imp1(int a, int b) {
	printf("in func_imp1\n");
	return a+b;
}

static int func_imp2(int a, int b) {
	printf("in func_imp2\n");
	return a-b;
}

/*
 * The resolver function must be a C function.
 *
 * It runs inside the dynamic linker, while it is still relocating the
 * program and before libc has been initialized. It must not use stdio,
 * malloc(3) or anything else that depends on an initialized libc: printf(3)
 * to a terminal allocates the stdout buffer here and crashes. Plain system
 * calls like write(2) and getpid(2) are safe.
 */
extern "C" {
static int (*resolve_func ())(int, int){
	const char msg[]="selecting implementation now...\n";
	if(write(STDOUT_FILENO, msg, sizeof(msg)-1)==-1) {
		// nothing sensible to do about it in a resolver
	}
	if(getpid()%2) {
		return func_imp1;
	} else {
		return func_imp2;
	}
}
}

int func(int, int) __attribute__ ((ifunc ("resolve_func")));
