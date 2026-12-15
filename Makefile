CC ?= gcc
NASM ?= nasm
LDLIBS ?= -lcurl

.PHONY: all clean

all: discord_hello

discord_hello: src/discord_hello.asm
	$(NASM) -f elf64 -o $@.o $<
	$(CC) -o $@ $@.o $(LDLIBS)

clean:
	rm -f discord_hello discord_hello.o
