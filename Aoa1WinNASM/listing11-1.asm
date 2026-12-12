; Listing 11-1
;
; CPUID demonstration: vendor ID string and feature bits.
; NASM/Win64 port of the MASM example (printf only).

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 11-1", 0
fmtVendor db "CPUID(0): Vendor ID='%s', max feature=0%xh", nl, 0
fmtLeaf1  db "cpuid(1), ECX=%08x, EDX=%08x", nl, 0
fmtLeaf7  db "cpuid(7), EBX=%08x, ECX=%08x", nl, 0
fmtNo7    db "cpuid leaf 7 is not supported on this CPU", nl, 0

section .bss
vendorID   resb 16
maxFeature resd 1

section .text
extern printf

; Return program title to the C++ driver:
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

; Leaf 0: vendor string and highest basic leaf.
    xor  eax, eax
    cpuid
    mov  [rel maxFeature], eax
    mov  [rel vendorID], ebx
    mov  [rel vendorID+4], edx
    mov  [rel vendorID+8], ecx
    mov  byte [rel vendorID+12], 0

    lea  rcx, [rel fmtVendor]
    lea  rdx, [rel vendorID]
    mov  r8d, [rel maxFeature]
    xor  eax, eax
    call printf

; Leaf 1: ECX and EDX feature bits.
    mov  eax, 1
    cpuid
    mov  [rbp-8], ecx
    mov  [rbp-16], edx
    lea  rcx, [rel fmtLeaf1]
    mov  edx, [rbp-8]
    mov  r8d, [rbp-16]
    xor  eax, eax
    call printf

; Leaf 7: extended feature bits, only if the CPU reports it.
    cmp  dword [rel maxFeature], 7
    jb   .noLeaf7

    mov  eax, 7
    xor  ecx, ecx
    cpuid
    mov  [rbp-8], ebx
    mov  [rbp-16], ecx
    lea  rcx, [rel fmtLeaf7]
    mov  edx, [rbp-8]
    mov  r8d, [rbp-16]
    xor  eax, eax
    call printf
    jmp  .done

.noLeaf7:
    lea  rcx, [rel fmtNo7]
    xor  eax, eax
    call printf

.done:
    add  rsp, 64
    pop  rsi
    pop  rbx
    pop  rbp
    ret