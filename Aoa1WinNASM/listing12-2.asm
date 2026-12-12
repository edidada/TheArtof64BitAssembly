; Listing 12-2
;
; Extract a bit string with BEXTR (BMI1).
; RBX control bits 7:0 = start, 15:8 = length.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 12-2", 0
fmtIn    db "value=0x%I64x, start=%d, len=%d", nl, 0
fmtOut   db "bextr extracted=0x%I64x", nl, 0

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

    mov  rax, 123456788abcdefh
    mov  [rbp-8], rax
    mov  ebx, (16 << 8) | 4    ; start=4, len=16
    bextr rdx, rax, rbx
    mov  [rbp-16], rdx

    lea  rcx, [rel fmtIn]
    mov  rdx, [rbp-8]
    mov  r8d, 4
    mov  r9d, 16
    xor  eax, eax
    call printf

    lea  rcx, [rel fmtOut]
    mov  rdx, [rbp-16]
    xor  eax, eax
    call printf

    leave
    ret