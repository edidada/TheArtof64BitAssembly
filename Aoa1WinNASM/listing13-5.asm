; Listing 13-5
;
; %rep unrolls a summing loop: the adds are emitted at assembly time,
; the sum itself is computed at run time.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 13-5", 0
fmtSum   db "sum of 1..10 (unrolled with %rep) = %d", nl, 0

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

    xor  edx, edx
%assign i 1
%rep 10
    add  rdx, i
%assign i i+1
%endrep

    lea  rcx, [rel fmtSum]
    xor  eax, eax
    call printf

    leave
    ret