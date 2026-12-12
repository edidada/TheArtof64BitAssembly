; Listing 12-8
;
; PEXT: gather the bits selected by a mask (BMI2).

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 12-8", 0
fmtLine  db "src=0x%x, mask=0x%x, pext=0x%x", nl, 0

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
    mov  r9d, 0f0f000fh
    mov  [rbp-8], r8d
    mov  [rbp-16], r9d
    pext edx, r8d, r9d
    mov  [rbp-24], edx

    lea  rcx, [rel fmtLine]
    mov  edx, [rbp-8]
    mov  r8d, [rbp-16]
    mov  r9d, [rbp-24]
    xor  eax, eax
    call printf

    leave
    ret