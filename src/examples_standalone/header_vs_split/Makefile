include ../../../Makefile.mk

CXXFLAGS:=-I../../include -O2 -Wall -Werror -Wextra
ALL:=header_only/main.$(SUFFIX_BIN) split/main.$(SUFFIX_BIN)
OBJECTS:=header_only/main.o split/main.o split/counter.o

.PHONY: all
all: $(ALL)

header_only/main.$(SUFFIX_BIN): header_only/main.o
	$(info doing [$@])
	$(Q)g++ -o $@ $^

split/main.$(SUFFIX_BIN): split/main.o split/counter.o
	$(info doing [$@])
	$(Q)g++ -o $@ $^

header_only/%.o: header_only/%.cc header_only/counter.hh
	$(info doing [$@])
	$(Q)g++ $(CXXFLAGS) -c -o $@ $<

split/%.o: split/%.cc split/counter.hh
	$(info doing [$@])
	$(Q)g++ $(CXXFLAGS) -c -o $@ $<

.PHONY: run
run: $(ALL)
	$(info doing [$@])
	$(Q)./header_only/main.$(SUFFIX_BIN)
	$(Q)./split/main.$(SUFFIX_BIN)

.PHONY: show
show: $(OBJECTS)
	$(info doing [$@])
	$(Q)for x in $(OBJECTS); do echo $$x; nm -C $$x | grep Counter; done; true

.PHONY: clean
clean:
	$(info doing [$@])
	$(Q)-rm -f $(OBJECTS) $(ALL)
