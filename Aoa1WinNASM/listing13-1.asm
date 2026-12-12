; Listing 13-1
;
; Compile-time "Hello World": the %macro generates both the string
; (in .rodata, with a macro-local label) and the printf call.

default rel
bits 64

nl equ 10

%macro SAY 1
section .rodata
%%msg db %1, 0
section .text
    lea  rcx, [rel %%msg]
    xor  eax, eax
    call printf
%endmacro

section .rodata
titleStr db "Listing 13-1", 0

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

    SAY "Hello, World! (string and call emitted by %macro)"

    leave
    ret