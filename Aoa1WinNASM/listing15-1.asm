; Listing 15-1
;
; Include demonstration: pull in aoa15lib.inc and print the string
; constants it defines (replaces MASM include aoalib.inc).

default rel
bits 64

%include "aoa15lib.inc"

section .rodata
titleStr db "Listing 15-1", 0
fmtStr   db "%s", NL, 0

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
    lea rdx, [rel aoa15banner]
    xor eax, eax
    call printf

    lea rcx, [rel fmtStr]
    lea rdx, [rel aoa15greet]
    xor eax, eax
    call printf

    lea rcx, [rel fmtStr]
    lea rdx, [rel aoa15name]
    xor eax, eax
    call printf

    leave
    ret