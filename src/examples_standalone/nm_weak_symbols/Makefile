include ../../../Makefile.mk

# no optimization on purpose: with -O2 the constructor is inlined and never
# emitted, and there would be no weak symbol to show.
CXXFLAGS:=-I. -I../../include -O0 -Wall -Werror

.PHONY: all
all: main.$(SUFFIX_BIN)

main.$(SUFFIX_BIN): main.o
	$(info doing [$@])
	$(Q)g++ -o $@ $^

main.o: main.cc a.hh
	$(info doing [$@])
	$(Q)g++ $(CXXFLAGS) -c -o $@ $<

.PHONY: show
show: main.o
	$(info doing [$@])
	$(Q)nm -C main.o | grep ' W '

.PHONY: clean
clean:
	$(info doing [$@])
	$(Q)-rm -f main.o main.$(SUFFIX_BIN)
