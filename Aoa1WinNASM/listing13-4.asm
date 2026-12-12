; Listing 13-4
;
; neg128 macro: two's complement negation of a 128-bit value held in
; two 64-bit registers (high, low).

default rel
bits 64

nl equ 10

%macro neg128 2
    neg  %1
    neg  %2
    sbb  %1, 0
%endmacro

section .rodata
titleStr db "Listing 13-4", 0
fmtBefore db "before: hi=0x%I64x lo=0x%I64x", nl, 0
fmtAfter  db "after : hi=0x%I64x lo=0x%I64x", nl, 0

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

    mov  rdx, 12345678h
    mov  rax, 90123456h
    mov  [rbp-8], rdx
    mov  [rbp-16], rax

    lea  rcx, [rel fmtBefore]
    mov  rdx, [rbp-8]
    mov  r8, [rbp-16]
    xor  eax, eax
    call printf

    mov  rdx, [rbp-8]
    mov  rax, [rbp-16]
    neg128 rdx, rax
    mov  [rbp-24], rdx
    mov  [rbp-32], rax

    lea  rcx, [rel fmtAfter]
    mov  rdx, [rbp-24]
    mov  r8, [rbp-32]
    xor  eax, eax
    call printf

    leave
    ret