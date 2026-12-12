; Listing 12-4
;
; BLSI plus ANDN: extract the lowest set bit and remove it.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 12-4", 0
fmtLine  db "input=0x%x, blsi=0x%x, andn=0x%x", nl, 0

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
    blsi edx, r8d              ; isolated bit
    andn r8d, edx, r8d         ; ~isolated & original
    mov  [rbp-16], edx

    lea  rcx, [rel fmtLine]
    mov  edx, [rbp-8]
    mov  r9d, r8d
    mov  r8d, [rbp-16]
    xor  eax, eax
    call printf

    leave
    ret