; Listing 11-3
;
; Small benchmark of aligned packed (SSE/SSE2) accesses.
; The book uses 4,000,000,000 passes; here 1,000,000 passes keep
; the run well below one second.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 11-3", 0
fmtStart db "Aligned packed-access benchmark: 1,000,000 passes", nl, 0
fmtDone  db "passes=%d, checksum=0x%I64x", nl, 0

section .data
align 64
alignedData times 64 db 0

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
    movaps xmm0, [rel alignedData]
    movapd xmm1, [rel alignedData+16]
    movdqa xmm2, [rel alignedData+32]
    movaps xmm3, [rel alignedData+48]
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