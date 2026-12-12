; Listing 17-2
;
; memset: a naive byte loop and a rep stosb version.  Instead of the
; book's 1 MB timing arrays this uses a 64-byte buffer bracketed by
; guard bytes, so overwrites before or after the block are detected.

default rel
bits 64

NL equ 10

section .rodata
titleStr db "Listing 17-2", 0
fmtA db "memset_bytes(buf,'A',32)  -> %s", NL, 0
fmtB db "memset_rep(buf,0,64)     -> %s", NL, 0
fmtC db "memset_rep(buf,'x',5)    -> [%s]", NL, 0
fmtD db "memset_bytes(buf,'y',8)  -> [%s]", NL, 0
okStr db "OK", 0
badStr db "FAIL", 0

section .data
align 8
leadGuard db 0x55
buf       times 64 db 0xAA
tailGuard db 0x55

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; memset_bytes - rcx = dest, edx = fill byte, r8 = count; returns dest.
memset_bytes:
    mov r9, rcx
    mov eax, edx
    test r8, r8
    jz .done
.loop:
    mov [rcx], al
    inc rcx
    dec r8
    jnz .loop
.done:
    mov rax, r9
    ret

; memset_rep - rcx = dest, edx = fill byte, r8 = count; returns dest.
; rep stosb clobbers RDI (nonvolatile), so it is saved and restored.
memset_rep:
    push rdi
    cld
    mov r9, rcx
    mov eax, edx
    mov rdi, rcx
    mov rcx, r8
    rep stosb
    mov rax, r9
    pop rdi
    ret

%macro EXPECT 2
    cmp byte %1, %2
    je %%ok
    inc r9d
%%ok:
%endmacro

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 64

; Case A: byte loop fills the first 32 bytes with 'A'.

    lea rcx, [rel buf]
    mov edx, 'A'
    mov r8d, 32
    call memset_bytes

    xor r9d, r9d
    lea r10, [rel buf]
    EXPECT [r10], 'A'
    EXPECT [r10+31], 'A'
    EXPECT [r10+32], 0xAA
    EXPECT [rel leadGuard], 0x55
    EXPECT [rel tailGuard], 0x55
    lea rdx, [rel okStr]
    test r9d, r9d
    jz .pA
    lea rdx, [rel badStr]
.pA:
    lea rcx, [rel fmtA]
    xor eax, eax
    call printf

; Case B: rep stosb zeroes the whole 64-byte block.

    lea rcx, [rel buf]
    xor edx, edx
    mov r8d, 64
    call memset_rep

    xor r9d, r9d
    lea r10, [rel buf]
    EXPECT [r10], 0
    EXPECT [r10+16], 0
    EXPECT [r10+63], 0
    EXPECT [rel leadGuard], 0x55
    EXPECT [rel tailGuard], 0x55
    lea rdx, [rel okStr]
    test r9d, r9d
    jz .pB
    lea rdx, [rel badStr]
.pB:
    lea rcx, [rel fmtB]
    xor eax, eax
    call printf

; Case C: five 'x' bytes on the zeroed buffer gives a printable string.

    lea rcx, [rel buf]
    mov edx, 'x'
    mov r8d, 5
    call memset_rep
    lea rcx, [rel fmtC]
    lea rdx, [rel buf]
    xor eax, eax
    call printf

; Case D: eight 'y' bytes, the buffer is still zero past byte 5.

    lea rcx, [rel buf]
    mov edx, 'y'
    mov r8d, 8
    call memset_bytes
    lea rcx, [rel fmtD]
    lea rdx, [rel buf]
    xor eax, eax
    call printf

    leave
    ret