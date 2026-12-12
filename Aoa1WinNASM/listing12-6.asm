; Listing 12-6
;
; BLSMSK: build a mask up to and including the lowest set bit.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 12-6", 0
fmtLine  db "input=0x%x, blsmsk mask=0x%x", nl, 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

global asmMain
asmMain:
    push rbp
    mov  rbp, rsp
    sub  rsp, 64

    mov  r8d, 12340000h
    mov  [rbp-8], r8d
    blsmsk edx, r8d
    mov  [rbp-16], edx

    lea  rcx, [rel fmtLine]
    mov  edx, [rbp-8]
    mov  r8d, [rbp-16]
    xor  eax, eax
    call printf

    leave
    ret