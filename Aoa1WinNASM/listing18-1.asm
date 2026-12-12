; Listing 18-1
;
; String declaration and initialization.
;
; The MASM version uses the strDcl/staticStr macros to emit a strObject
; header followed by the character data.  Here the same layout is written
; out explicitly as a three-qword descriptor (maxLen, len, dataPtr) with a
; statically allocated character buffer.

default rel
bits 64

section .rodata
titleStr    db "Listing 18-1", 0
fmtInfo     db "%s: maxLen=%llu, len=%llu, text='%s'", 10, 0
fmtFill     db "%s: maxLen=%llu, len=%llu, text='%s' (after fill)", 10, 0
helloName   db "hello", 0
emptyName   db "empty", 0

section .data
align 16

; descriptor: maxLen = 32, len = 13, dataPtr -> helloBuf
hello       dq 32, 13, helloBuf
helloBuf    db "Hello, World!", 0
            times (32-13) db 0

; descriptor for an empty string with room for 25 characters
empty       dq 25, 0, emptyBuf
emptyBuf    db 0
            times 24 db 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    sub rsp, 48

; Print the initialized string descriptor.

    lea rcx, [rel fmtInfo]
    lea rdx, [rel helloName]
    mov r8, [rel hello]             ; maxLen
    mov r9, [rel hello+8]           ; len
    mov rax, [rel hello+16]         ; dataPtr (5th printf argument)
    mov [rsp+32], rax
    xor eax, eax
    call printf

; Print the (still empty) statically allocated descriptor.

    lea rcx, [rel fmtInfo]
    lea rdx, [rel emptyName]
    mov r8, [rel empty]
    mov r9, [rel empty+8]
    mov rax, [rel empty+16]
    mov [rsp+32], rax
    xor eax, eax
    call printf

; Fill the empty string through its descriptor, which is how all of the
; string functions in this chapter write to a string.

    mov rbx, [rel empty+16]
    mov byte [rbx], 'N'
    mov byte [rbx+1], 'A'
    mov byte [rbx+2], 'S'
    mov byte [rbx+3], 'M'
    mov byte [rbx+4], 0
    mov qword [rel empty+8], 4

    lea rcx, [rel fmtFill]
    lea rdx, [rel emptyName]
    mov r8, [rel empty]
    mov r9, [rel empty+8]
    mov rax, [rel empty+16]
    mov [rsp+32], rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret