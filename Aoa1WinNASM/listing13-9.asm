; Listing 13-9
;
; Variadic macro: %macro with 1-* and %rotate simulates an HLL-style
; call with a varying number of string arguments.

default rel
bits 64

nl equ 10

%macro PRINTL 1-*
%rep %0
    lea  rcx, [rel %1]
    xor  eax, eax
    call printf
%rotate 1
%endrep
%endmacro

section .rodata
titleStr  db "Listing 13-9", 0
msgHello  db "print macro: Hello world", nl, 0
msgBlank  db nl, 0
msgEnd    db "print macro: Hello, World!", nl, 0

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
    sub  rsp, 32

    PRINTL msgHello
    PRINTL msgBlank
    PRINTL msgHello, msgEnd

    leave
    ret