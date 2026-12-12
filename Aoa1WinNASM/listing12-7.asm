; Listing 12-7
;
; Build a mask with BLSI followed by DEC.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 12-7", 0
fmtLine  db "input=0x%I64x, blsi+dec mask=0x%I64x", nl, 0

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

    mov  r8, 12340000h
    mov  [rbp-8], r8
    blsi rdx, r8
    dec  rdx
    mov  [rbp-16], rdx

    lea  rcx, [rel fmtLine]
    mov  rdx, [rbp-8]
    mov  r8, [rbp-16]
    xor  eax, eax
    call printf

    leave
    ret