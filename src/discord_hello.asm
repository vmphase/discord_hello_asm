; build:  nasm -f elf64 hello_discord.asm -o hello_discord.o
;         gcc hello_discord.o -o hello_discord -lcurl
; run:    ./hello_discord <BOT_TOKEN>
;
; POST https://discord.com/api/v10/channels/{channel.id}/messages
;   Authorization: Bot <token>
;   Content-Type: application/json
;   body: {"content":"Hello, World"}
;
; TLS is delegated to libcurl (called directly from asm)

default rel
global main

extern curl_global_init, curl_global_cleanup
extern curl_easy_init, curl_easy_setopt, curl_easy_perform, curl_easy_cleanup
extern curl_slist_append, curl_slist_free_all
extern snprintf, puts

%define URL     10002
%define POST    10015
%define UA      10018
%define HEADERS 10023

section .rodata
usage:  db "need bot token as arg", 0
url:    db "https://discord.com/api/v10/channels/CHANNEL_ID/messages", 0 ; replace with your channel_id
body:   db '{"content":"Hello, World"}', 0
ua:     db "DiscordBot (https://github.com/vmphase/discord_hello_asm, 0.1)", 0
ctype:  db "Content-Type: application/json", 0
afmt:   db "Authorization: Bot %s", 0

section .text
main:
    push rbx
    push r12
    push r13
    push r14
    sub  rsp, 520 ; 512 buf + keeps stack 16 aligned

    cmp  edi, 2
    jl   .usage
    mov  r12, [rsi+8]

    mov  rdi, rsp
    mov  esi, 512
    lea  rdx, [afmt]
    mov  rcx, r12
    xor  eax, eax
    call snprintf wrt ..plt

    mov  edi, 3
    call curl_global_init wrt ..plt
    call curl_easy_init wrt ..plt
    test rax, rax
    jz   .fail
    mov  rbx, rax

    xor  edi, edi
    mov  rsi, rsp
    call curl_slist_append wrt ..plt
    mov  rdi, rax
    lea  rsi, [ctype]
    call curl_slist_append wrt ..plt
    mov  r13, rax

    mov  rdi, rbx
    mov  esi, URL
    lea  rdx, [url]
    xor  eax, eax
    call curl_easy_setopt wrt ..plt

    mov  rdi, rbx
    mov  esi, UA
    lea  rdx, [ua]
    xor  eax, eax
    call curl_easy_setopt wrt ..plt

    mov  rdi, rbx
    mov  esi, HEADERS
    mov  rdx, r13
    xor  eax, eax
    call curl_easy_setopt wrt ..plt

    mov  rdi, rbx
    mov  esi, POST ; this makes it a POST too
    lea  rdx, [body]
    xor  eax, eax
    call curl_easy_setopt wrt ..plt

    mov  rdi, rbx
    call curl_easy_perform wrt ..plt
    mov  r14d, eax ; response json gets printed by curl itself

    mov  rdi, r13
    call curl_slist_free_all wrt ..plt
    mov  rdi, rbx
    call curl_easy_cleanup wrt ..plt
    call curl_global_cleanup wrt ..plt
    mov  eax, r14d
    jmp  .out

.usage:
    lea  rdi, [usage]
    call puts wrt ..plt
.fail:
    mov  eax, 1
.out:
    add  rsp, 520
    pop  r14
    pop  r13
    pop  r12
    pop  rbx
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
