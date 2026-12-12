; Listing 15-4
;
; Multi-include demonstration: aoa15lib.inc, aoa15proc.inc and
; aoa15data.inc are all combined into this one translation unit, then
; the code calls into the procedure and sums the data table.

default rel
bits 64

%include "aoa15lib.inc"
%include "aoa15proc.inc"
%include "aoa15data.inc"

section .rodata
titleStr db "Listing 15-4", 0
fmtStr   db "%s", NL, 0
fmtSum   db "combined table sum = %d", NL, 0
fmtDone  db "Listing 15-4: all three include units linked", NL, 0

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

    mov ecx, 7
    mov edx, 35
    call printSum

    lea rax, [rel aoa15table]
    mov ecx, aoa15tblLen
    xor edx, edx
.sumLoop:
    add edx, dword [rax]
    add rax, 8
    dec ecx
    jnz .sumLoop

    lea rcx, [rel fmtSum]
    xor eax, eax
    call printf

    lea rcx, [rel fmtDone]
    xor eax, eax
    call printf

    leave
    ret