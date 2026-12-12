; Listing 12-9
;
; PDEP: scatter the low bits of a value into the positions selected
; by a mask (BMI2).

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 12-9", 0
fmtLine  db "src=0x%x, mask=0x%x, pdep=0x%x", nl, 0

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

    mov  r8d, 1234h
    mov  r9d, 0f0ff00fh
    mov  [rbp-8], r8d
    mov  [rbp-16], r9d
    pdep edx, r8d, r9d
    mov  [rbp-24], edx

    lea  rcx, [rel fmtLine]
    mov  edx, [rbp-8]
    mov  r8d, [rbp-16]
    mov  r9d, [rbp-24]
    xor  eax, eax
    call printf

    leave
    ret