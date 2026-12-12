; Listing 17-3
;
; strcpy: byte-at-a-time copy, including the zero terminator.  A single
; fixed destination buffer is reused for several fixed test strings.

default rel
bits 64

NL equ 10

section .rodata
titleStr db "Listing 17-3", 0
fmtCpy   db 'strcpy(dest,"%s") -> "%s"  %s', NL, 0
okStr    db "OK", 0
badStr   db "FAIL", 0

section .data
src0 db "", 0
src1 db "A", 0
src2 db "Hello", 0
src3 db "The Art of 64-bit Assembly", 0
src4 db "0123456789", 0
align 8
destBuf times 128 db 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; strcpy_byte - rcx = dest, rdx = src; returns dest in rax.
strcpy_byte:
    mov rax, rcx
.loop:
    mov r8b, [rdx]
    mov [rcx], r8b
    inc rcx
    inc rdx
    test r8b, r8b
    jnz .loop
    ret

; streq - rcx = a, rdx = b; returns 1 if equal, 0 otherwise.
streq:
.loop:
    mov r8b, [rcx]
    cmp r8b, [rdx]
    jne .no
    test r8b, r8b
    jz .yes
    inc rcx
    inc rdx
    jmp .loop
.no:
    xor eax, eax
    ret
.yes:
    mov eax, 1
    ret

; doCopy - rcx = source string; copies it and prints the result.
doCopy:
    push rbp
    mov rbp, rsp
    sub rsp, 64
    mov [rbp-8], rcx
    mov rdx, rcx
    lea rcx, [rel destBuf]
    call strcpy_byte
    lea rcx, [rel destBuf]
    mov rdx, [rbp-8]
    call streq
    lea r10, [rel badStr]
    test eax, eax
    jz .have
    lea r10, [rel okStr]
.have:
    lea rcx, [rel fmtCpy]
    mov rdx, [rbp-8]
    lea r8, [rel destBuf]
    mov r9, r10
    xor eax, eax
    call printf
    leave
    ret

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    lea rcx, [rel src0]
    call doCopy
    lea rcx, [rel src1]
    call doCopy
    lea rcx, [rel src2]
    call doCopy
    lea rcx, [rel src3]
    call doCopy
    lea rcx, [rel src4]
    call doCopy
    leave
    ret