; Listing 13-13
;
; Compile-time string table: %rep generates eight fixed-width (8-byte)
; string slots; the run time walks the table and prints each entry.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 13-13", 0
fmtStr   db "%s", nl, 0

; Each slot is exactly 8 bytes: "entry " (6) + digit (1) + NUL (1).
align 8
strTab:
%assign i 0
%rep 8
    db "entry ", 48+i, 0
%assign i i+1
%endrep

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
    push rbx
    push rsi
    sub  rsp, 64

    xor  ebx, ebx
    lea  rsi, [rel strTab]
.loop:
    lea  rcx, [rel fmtStr]
    lea  rdx, [rsi + rbx*8]
    xor  eax, eax
    call printf

    inc  ebx
    cmp  ebx, 8
    jb   .loop

    add  rsp, 64
    pop  rsi
    pop  rbx
    pop  rbp
    ret