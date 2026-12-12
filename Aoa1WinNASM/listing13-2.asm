; Listing 13-2
;
; %rep generates an unrolled table-printing loop (like the CTL while
; loop in the book). The index is a compile-time constant.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 13-2", 0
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

%assign i 0
%rep 5
    lea  rcx, [rel fmtArr]
    mov  edx, i
    mov  r8d, [rel ary + i*4]
    xor  eax, eax
    call printf
%assign i i+1
%endrep

    leave
    ret