; Listing 17-1
;
; strlen: a naive byte-at-a-time version and a qword-at-a-time version.
; The book's timing loops over 256 generated strings are replaced by a
; handful of fixed test strings (the harness requires well under a
; second of runtime).

default rel
bits 64

NL equ 10

section .rodata
titleStr db "Listing 17-1", 0
fmtRes   db 'strlen("%s")  naive=%u  qword=%u  %s', NL, 0
okStr    db "OK", 0
badStr   db "FAIL", 0

section .data
s0 db "", 0
s1 db "A", 0
s2 db "Hello, world!", 0
s3 db "The Art of 64-bit Assembly", 0
s4 db "0123456789ABCDEF", 0
   times 16 db 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; strlen_naive - rcx = string, returns length in rax.
strlen_naive:
    xor eax, eax
.loop:
    cmp byte [rcx + rax], 0
    je .done
    inc rax
    jmp .loop
.done:
    ret

; strlen_qword - rcx = string, returns length in rax.
; Reads eight bytes at a time and locates the lowest zero byte with the
; classic (x - 0x0101..) & ~x & 0x8080.. mask.
strlen_qword:
    mov rax, rcx
    mov r9, 0x0101010101010101
    mov r10, 0x8080808080808080
.loop:
    mov rdx, [rax]
    mov r8, rdx
    sub r8, r9
    not rdx
    and r8, rdx
    and r8, r10
    jnz .found
    add rax, 8
    jmp .loop
.found:
    bsf r8, r8
    shr r8, 3
    add rax, r8
    sub rax, rcx
    ret

; checkLen - rcx = string, rdx = expected length.  Runs both variants,
; compares them with the expected length and prints one line.
checkLen:
    push rbp
    mov rbp, rsp
    sub rsp, 64
    mov [rbp-8], rcx
    mov [rbp-16], rdx
    call strlen_naive
    mov [rbp-24], rax
    mov rcx, [rbp-8]
    call strlen_qword
    mov r9, rax
    mov r8, [rbp-24]
    mov rax, [rbp-16]
    cmp r8, rax
    jne .bad
    cmp r9, rax
    jne .bad
    lea rax, [rel okStr]
    jmp .have
.bad:
    lea rax, [rel badStr]
.have:
    mov [rsp+32], rax
    lea rcx, [rel fmtRes]
    mov rdx, [rbp-8]
    xor eax, eax
    call printf
    leave
    ret

%macro TESTLEN 2
    lea rcx, [rel %1]
    mov edx, %2
    call checkLen
%endmacro

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    TESTLEN s0, 0
    TESTLEN s1, 1
    TESTLEN s2, 13
    TESTLEN s3, 26
    TESTLEN s4, 16
    leave
    ret