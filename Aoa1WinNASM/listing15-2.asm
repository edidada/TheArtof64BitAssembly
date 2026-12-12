; Listing 15-2
;
; Include demonstration: pull in aoa15proc.inc, which defines the
; printSum procedure, then call it (replaces MASM include print.asm).

default rel
bits 64

%include "aoa15proc.inc"

section .rodata
titleStr db "Listing 15-2", 0
fmtStr   db "Listing 15-2: calling printSum from aoa15proc.inc", NL, 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 32

    lea rcx, [rel fmtStr]
    xor eax, eax
    call printf

    mov ecx, 12
    mov edx, 30
    call printSum

    mov ecx, 100
    mov edx, -7
    call printSum

    leave
    ret