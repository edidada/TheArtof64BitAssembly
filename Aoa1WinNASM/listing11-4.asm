; Listing 11-4
;
; Small benchmark of unaligned packed (SSE/SSE2) accesses.
; The buffer is deliberately offset by one byte. 1,000,000 passes
; instead of the book's 4,000,000,000.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 11-4", 0
fmtStart db "Unaligned packed-access benchmark: 1,000,000 passes", nl, 0
fmtDone  db "passes=%d, checksum=0x%I64x", nl, 0

section .bss
unalignedData resb 80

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

    lea  rcx, [rel fmtStart]
    xor  eax, eax
    call printf

    mov  r8d, 1000000
.loop:
    movups xmm0, [rel unalignedData+1]
    movupd xmm1, [rel unalignedData+17]
    movdqu xmm2, [rel unalignedData+33]
    movups xmm3, [rel unalignedData+49]
    dec  r8d
    jnz  .loop

; Fold the four vectors into one 64-bit checksum.
    paddq xmm0, xmm1
    paddq xmm2, xmm3
    paddq xmm0, xmm2
    movq  r8, xmm0

    lea  rcx, [rel fmtDone]
    mov  edx, 1000000
    xor  eax, eax
    call printf

    leave
    ret