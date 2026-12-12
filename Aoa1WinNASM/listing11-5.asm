; Listing 11-5
;
; Select an implementation at run time from the CPU's AVX feature
; bit and print which path was chosen. The AVX path only executes
; VEX-encoded instructions after CPUID + XGETBV confirm OS support.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 11-5", 0
nameAVX   db "AVX path (vpaddd)", 0
nameSSE   db "baseline path (scalar add)", 0
fmtSel    db "Selected implementation: %s", nl, 0
fmtRes    db "Sum of 1..16 = %I64d", nl, 0
align 16
vals      dd 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16

section .data
align 8
implPtr   dq 0

section .text
extern printf

; Vector implementation (requires AVX).
implVec:
    vmovdqu xmm0, [rel vals]
    vmovdqu xmm1, [rel vals+16]
    vmovdqu xmm2, [rel vals+32]
    vmovdqu xmm3, [rel vals+48]
    vpaddd  xmm0, xmm0, xmm1
    vpaddd  xmm2, xmm2, xmm3
    vpaddd  xmm0, xmm0, xmm2
    vpsrldq xmm2, xmm0, 8
    vpaddd  xmm0, xmm0, xmm2
    vpsrldq xmm2, xmm0, 4
    vpaddd  xmm0, xmm0, xmm2
    vmovd   eax, xmm0
    vzeroupper
    ret

; Scalar implementation (baseline x86-64).
implScalar:
    xor  eax, eax
    mov  ecx, 1
.loop:
    add  eax, ecx
    inc  ecx
    cmp  ecx, 16
    jbe  .loop
    ret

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
    sub  rsp, 96

; AVX requires CPUID.1:ECX.AVX, CPUID.1:ECX.OSXSAVE and XCR0[2:1]=11b.
    mov  eax, 1
    cpuid
    test ecx, 10000000h        ; bit 28: AVX
    jz   .useSSE
    test ecx, 08000000h        ; bit 27: OSXSAVE
    jz   .useSSE
    xor  ecx, ecx
    xgetbv
    and  eax, 6
    cmp  eax, 6
    jne  .useSSE

    lea  rax, [rel implVec]
    mov  [rel implPtr], rax
    lea  rbx, [rel nameAVX]
    jmp  .run

.useSSE:
    lea  rax, [rel implScalar]
    mov  [rel implPtr], rax
    lea  rbx, [rel nameSSE]

.run:
    lea  rcx, [rel fmtSel]
    mov  rdx, rbx
    xor  eax, eax
    call printf

    mov  rax, [rel implPtr]
    call rax

    lea  rcx, [rel fmtRes]
    mov  rdx, rax
    xor  eax, eax
    call printf

    add  rsp, 96
    pop  rsi
    pop  rbx
    pop  rbp
    ret