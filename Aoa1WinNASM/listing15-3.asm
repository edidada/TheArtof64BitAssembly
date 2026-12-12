; Listing 15-3
;
; Include demonstration: pull in aoa15data.inc and sum the table it
; defines (replaces the getTitle.asm/data include of the MASM version).

default rel
bits 64

%include "aoa15lib.inc"
%include "aoa15data.inc"

section .rodata
titleStr db "Listing 15-3", 0
fmtHdr   db "Listing 15-3: summing %d entries of aoa15table", NL, 0
fmtSum   db "table sum = %d", NL, 0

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

    lea rcx, [rel fmtHdr]
    mov edx, aoa15tblLen
    xor eax, eax
    call printf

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

    leave
    ret