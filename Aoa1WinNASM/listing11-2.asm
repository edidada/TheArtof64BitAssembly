; Listing 11-2
;
; Detect AVX2 with CPUID plus XGETBV and print the conclusion.
; The XGETBV instruction is only executed when OSXSAVE is set.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 11-2", 0
fmtVendor db "CPUID(0): Vendor ID='%s', max feature=0%xh", nl, 0
fmtBits   db "cpuid(1): AVX=%d, OSXSAVE=%d, XCR0[2:1] ok=%d", nl, 0
fmtXcr0   db "XGETBV(0) low dword = 0x%08x", nl, 0
fmtLeaf7  db "cpuid(7): EBX=0x%08x, AVX2=%d", nl, 0
fmtNo7    db "cpuid leaf 7 not supported; assuming no AVX2", nl, 0
fmtResult db "Result: AVX2 is %s", nl, 0
yesStr    db "SUPPORTED", 0
noStr     db "NOT supported", 0

section .bss
vendorID   resb 16
maxFeature resd 1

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
    sub  rsp, 96

; Vendor string.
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

; Leaf 1: AVX (bit 28) and OSXSAVE (bit 27).
    mov  eax, 1
    cpuid
    mov  eax, ecx
    shr  eax, 28
    and  eax, 1
    mov  [rbp-8], eax          ; AVX bit
    mov  eax, ecx
    shr  eax, 27
    and  eax, 1
    mov  [rbp-16], eax         ; OSXSAVE bit
    mov  dword [rbp-24], 0     ; XCR0 ok flag
    mov  dword [rbp-32], 0     ; XCR0 low dword

; Only touch XGETBV when the OS says it is available.
    cmp  dword [rbp-16], 0
    je   .noXgetbv
    xor  ecx, ecx
    xgetbv
    mov  [rbp-32], eax
    and  eax, 6                ; XMM (bit 1) and YMM (bit 2) state
    cmp  eax, 6
    jne  .noXgetbv
    mov  dword [rbp-24], 1
.noXgetbv:

    lea  rcx, [rel fmtBits]
    mov  edx, [rbp-8]
    mov  r8d, [rbp-16]
    mov  r9d, [rbp-24]
    xor  eax, eax
    call printf

    cmp  dword [rbp-16], 0
    je   .skipXcr0
    lea  rcx, [rel fmtXcr0]
    mov  edx, [rbp-32]
    xor  eax, eax
    call printf
.skipXcr0:

; Leaf 7: AVX2 is EBX bit 5.
    mov  dword [rbp-48], 0     ; AVX2 bit (default: no)
    cmp  dword [rel maxFeature], 7
    jb   .noLeaf7

    mov  eax, 7
    xor  ecx, ecx
    cpuid
    mov  [rbp-40], ebx
    mov  eax, ebx
    shr  eax, 5
    and  eax, 1
    mov  [rbp-48], eax

    lea  rcx, [rel fmtLeaf7]
    mov  edx, [rbp-40]
    mov  r8d, [rbp-48]
    xor  eax, eax
    call printf
    jmp  .decide

.noLeaf7:
    lea  rcx, [rel fmtNo7]
    xor  eax, eax
    call printf

.decide:
    mov  eax, [rbp-8]
    and  eax, [rbp-16]
    and  eax, [rbp-24]
    and  eax, [rbp-48]
    test eax, eax
    jz   .notSupported
    lea  rdx, [rel yesStr]
    jmp  .printResult

.notSupported:
    lea  rdx, [rel noStr]

.printResult:
    lea  rcx, [rel fmtResult]
    xor  eax, eax
    call printf

    add  rsp, 96
    pop  rsi
    pop  rbx
    pop  rbp
    ret