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
#include <a.hh>	// for A

/*
 * Two ways of getting a weak ('W' in nm(1)) symbol into an object file:
 * - a method defined inside the class body (here the constructor of A).
 *	Every compilation unit that uses it emits its own copy, so the
 *	copies must be weak for the linker to keep just one.
 * - a function explicitly marked with __attribute__((weak)).
 */

int add(int a, int b) __attribute__((weak));
int add(int a, int b) {
	return a+b;
}

int main() {
	A a(5);
	printf("secret is %d, 2+2=%d\n", a.get_secret(), add(2, 2));
	return EXIT_SUCCESS;
}
