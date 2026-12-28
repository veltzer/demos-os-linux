# This is the one demo of this repository that make(1) builds, because make
# is what it demonstrates. Everything else is described by a cc.yaml.

# variables
CFLAGS:=-O2 -Wall -Werror -I../../include

.PHONY: all
all: prog.elf
prog.elf: main.o add.o
	gcc -o $@ main.o add.o
main.o: main.c
	gcc $(CFLAGS) -c -o $@ $<
add.o: add.c
	gcc $(CFLAGS) -c -o $@ $<

.PHONY: clean
clean:
	-rm -f *.o prog.elf
