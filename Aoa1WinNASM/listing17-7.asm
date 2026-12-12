; Listing 17-7
;
; strspn / strcspn: byte-at-a-time scans.  strspn counts the leading
; characters contained in a character set; strcspn counts the leading
; characters NOT contained in it.  A few fixed cases are printed with
; their expected values.

default rel
bits 64

NL equ 10

section .rodata
titleStr db "Listing 17-7", 0
fmtSpan  db 'strspn("%s","%s")=%u (want %u)  strcspn=%u (want %u)  %s', NL, 0
okStr    db "OK", 0
badStr   db "FAIL", 0

section .data
s1 db "12345abc", 0
s2 db "hello world", 0
s3 db "abcabcxyz", 0
s4 db "xyz", 0
s5 db "", 0
cs1 db "0123456789", 0
cs2 db " ", 0
cs3 db "abc", 0
cs4 db "abc", 0
cs5 db "abc", 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; strspn_byte - rcx = string, rdx = character set; returns leading count
; of characters found in the set.
strspn_byte:
    xor r8d, r8d
.outer:
    mov al, [rcx + r8]
    test al, al
    jz .done
    mov r9, rdx
.scan:
    mov r10b, [r9]
    test r10b, r10b
    jz .done
    cmp al, r10b
    je .next
    inc r9
    jmp .scan
.next:
    inc r8
    jmp .outer
.done:
    mov rax, r8
    ret

; strcspn_byte - rcx = string, rdx = character set; returns leading count
; of characters NOT found in the set.
strcspn_byte:
    xor r8d, r8d
.outer:
    mov al, [rcx + r8]
    test al, al
    jz .done
    mov r9, rdx
.scan:
    mov r10b, [r9]
    test r10b, r10b
    jz .next
    cmp al, r10b
    je .done
    inc r9
    jmp .scan
.next:
    inc r8
    jmp .outer
.done:
    mov rax, r8
    ret

; doSpan - rcx = string, rdx = cset, r8 = expected strspn, r9 = expected
; strcspn.  Runs both functions and prints the outcome.
doSpan:
    push rbp
    mov rbp, rsp
    sub rsp, 112
    mov [rbp-8], rcx
    mov [rbp-16], rdx
    mov [rbp-24], r8
    mov [rbp-32], r9

    call strspn_byte
    mov [rbp-40], rax
    mov rcx, [rbp-8]
    mov rdx, [rbp-16]
    call strcspn_byte
    mov [rbp-48], rax

    mov rax, [rbp-40]
    cmp rax, [rbp-24]
    jne .bad
    mov rax, [rbp-48]
    cmp rax, [rbp-32]
    jne .bad
    lea r10, [rel okStr]
    jmp .have
.bad:
    lea r10, [rel badStr]
.have:
    mov [rsp+56], r10
    mov rax, [rbp-24]
    mov [rsp+32], rax
    mov rax, [rbp-48]
    mov [rsp+40], rax
    mov rax, [rbp-32]
    mov [rsp+48], rax

    lea rcx, [rel fmtSpan]
    mov rdx, [rbp-8]
    mov r8, [rbp-16]
    mov r9, [rbp-40]
    xor eax, eax
    call printf
    leave
    ret

%macro TESTSPN 4
    lea rcx, [rel %1]
    lea rdx, [rel %2]
    mov r8d, %3
    mov r9d, %4
    call doSpan
%endmacro

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    TESTSPN s1, cs1, 5, 0
    TESTSPN s2, cs2, 0, 5
    TESTSPN s3, cs3, 6, 0
    TESTSPN s4, cs4, 0, 3
    TESTSPN s5, cs5, 0, 0
    leave
    ret