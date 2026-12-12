; Listing 18-12
;
; skipChars / skipToChar (character-set scanning over a plain string).
;
; skipChars:  RSI = string descriptor, RAX = start offset, RDI = set
;             (a zero-terminated string of characters).  Returns the index
;             of the first character that is NOT in the set.
; skipToChar: same arguments, returns the index of the first character
;             that IS in the set.
; Both return the string length when no such character exists, and -1 if
; the start offset is out of range.

default rel
bits 64

section .rodata
titleStr db "Listing 18-12", 0
fmtSkip  db "%s('%s', start=%llu) = %lld", 10, 0
nameSkip db "skipChars", 0
nameTo   db "skipToChar", 0
setSpace db " ", 0
setDigit db "0123456789", 0
charA     db "a", 0

section .data
align 8
s1       dq 16, 9, s1Buf
s1Buf    db "   abc123", 0
         times 7 db 0

s2       dq 16, 6, s2Buf
s2Buf    db "a1b2c3", 0
         times 10 db 0

s3       dq 16, 4, s3Buf
s3Buf    db "aaaa", 0
         times 12 db 0

section .text
extern printf

; RSI = descriptor, RAX = start, RDI = set string.  RAX = index.
skipChars:
    mov rcx, [rsi+8]                ; string length
    cmp rax, rcx
    ja .bad
    mov r8, [rsi+16]
.lp:
    cmp rax, rcx
    jae .done
    movzx r9d, byte [r8+rax]
    mov r10, rdi
.chk:
    mov r11b, [r10]
    test r11b, r11b
    jz .done                        ; not in set: this is the answer
    cmp r9b, r11b
    je .next
    inc r10
    jmp .chk
.next:
    inc rax
    jmp .lp
.bad:
    mov rax, -1
.done:
    ret

skipToChar:
    mov rcx, [rsi+8]
    cmp rax, rcx
    ja .bad
    mov r8, [rsi+16]
.lp:
    cmp rax, rcx
    jae .done
    movzx r9d, byte [r8+rax]
    mov r10, rdi
.chk:
    mov r11b, [r10]
    test r11b, r11b
    jz .next                        ; not in set: keep looking
    cmp r9b, r11b
    je .done                        ; found a member
    inc r10
    jmp .chk
.next:
    inc rax
    jmp .lp
.bad:
    mov rax, -1
.done:
    ret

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

; Skip the leading spaces in "   abc123".

    lea rsi, [rel s1]
    xor eax, eax
    lea rdi, [rel setSpace]
    call skipChars
    lea rcx, [rel fmtSkip]
    lea rdx, [rel nameSkip]
    mov r8, [rel s1+16]
    xor r9d, r9d
    mov r10, rax
    mov [rsp+32], r10
    xor eax, eax
    call printf

; Skip to the first digit in "a1b2c3".

    lea rsi, [rel s2]
    xor eax, eax
    lea rdi, [rel setDigit]
    call skipToChar
    lea rcx, [rel fmtSkip]
    lea rdx, [rel nameTo]
    mov r8, [rel s2+16]
    xor r9d, r9d
    mov r10, rax
    mov [rsp+32], r10
    xor eax, eax
    call printf

; Every character of "aaaa" is in the set: skipChars returns the length.

    lea rsi, [rel s3]
    xor eax, eax
    lea rdi, [rel charA]
    call skipChars
    lea rcx, [rel fmtSkip]
    lea rdx, [rel nameSkip]
    mov r8, [rel s3+16]
    xor r9d, r9d
    mov r10, rax
    mov [rsp+32], r10
    xor eax, eax
    call printf

; Start offset beyond the end of the string: -1.

    lea rsi, [rel s2]
    mov eax, 99
    lea rdi, [rel setDigit]
    call skipToChar
    lea rcx, [rel fmtSkip]
    lea rdx, [rel nameTo]
    mov r8, [rel s2+16]
    mov r9, 99
    mov r10, rax
    mov [rsp+32], r10
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret