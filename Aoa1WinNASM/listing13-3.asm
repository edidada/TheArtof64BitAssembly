; Listing 13-3
;
; Same output as Listing 13-2, but the expansion uses a %assign
; counter driving a one-argument macro.

default rel
bits 64

nl equ 10

%macro PRINT_ONE 1
    lea  rcx, [rel fmtArr]
    mov  edx, %1
    mov  r8d, [rel ary + %1*4]
    xor  eax, eax
    call printf
%endmacro

section .rodata
titleStr db "Listing 13-3", 0
fmtArr   db "array[ %d ] = %d", nl, 0

section .data
ary dd 2, 3, 5, 8, 13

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

%assign n 0
%rep 5
    PRINT_ONE n
%assign n n+1
%endrep

    leave
    ret