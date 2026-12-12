; Listing 13-10
;
; Pure compile-time program: %rep and %assign compute the result at
; assembly time; the run time only prints the resulting constant.

default rel
bits 64

nl equ 10

%assign total 0
%assign i 1
%rep 10
  %assign total total + i*i
  %assign i i+1
%endrep
%assign terms i

section .rodata
titleStr db "Listing 13-10", 0
fmtSum   db "compile-time sum of squares 1..%d = %d", nl, 0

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

    lea  rcx, [rel fmtSum]
    mov  edx, terms-1
    mov  r8d, total
    xor  eax, eax
    call printf

    leave
    ret