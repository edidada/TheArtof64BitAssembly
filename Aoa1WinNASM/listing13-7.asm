; Listing 13-7
;
; Compile-time conditional assembly (%if) picks one of two code paths
; and the corresponding name string.

default rel
bits 64

nl equ 10

%assign FEATURE_LEVEL 2

section .rodata
titleStr  db "Listing 13-7", 0
nameFast  db "fast path (%if selected it)", 0
nameSlow  db "slow path (%if selected it)", 0
fmtBranch db "compile-time branch: %s (value=%d)", nl, 0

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
    sub  rsp, 64

%if FEATURE_LEVEL >= 2
    lea  rax, [rel nameFast]
    mov  [rbp-16], rax
    mov  dword [rbp-8], FEATURE_LEVEL*10
%else
    lea  rax, [rel nameSlow]
    mov  [rbp-16], rax
    mov  dword [rbp-8], FEATURE_LEVEL
%endif

    lea  rcx, [rel fmtBranch]
    mov  rdx, [rbp-16]
    mov  r8d, [rbp-8]
    xor  eax, eax
    call printf

    leave
    ret