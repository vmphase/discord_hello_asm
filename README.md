# discord_hello_asm

The world's most laboriously written way to say hello on Discord, implemented in raw x86-64 assembly. It does exactly one thing: sends `Hello, World` to a single hardcoded channel. The program is assembly, a handful of string constants, and one HTTPS request, which is delegated to libcurl because writing TLS by hand is a different story. Built for fun.

## Build

On Linux (needs `nasm`, `gcc`, `make`, and libcurl headers):

```console
$ make
$ ./discord_hello <BOT_TOKEN>
```

Behind the scenes, `make` runs two commands: `nasm` assembles `src/discord_hello.asm` into an ELF object file, then `gcc` links it against libcurl to produce the `discord_hello` binary.

```console
$ nasm -f elf64 src/discord_hello.asm -o discord_hello.o
$ gcc discord_hello.o -o discord_hello -lcurl
```

This is not a Discord library. Please do not use it as one.

## License

Apache 2.0. See the [LICENSE](https://github.com/vmphase/apks_installer/blob/main/LICENSE) file.
