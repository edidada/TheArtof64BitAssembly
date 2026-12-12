; Listing 18-15
;
; stringTrim / deleteWS / deleteTrailingWS.
;
; All three operate in place on a string descriptor.  Whitespace is space,
; tab (9), line feed (10) and carriage return (13).
;
; stringTrim:          remove leading and trailing whitespace.
; deleteWS:            remove every whitespace character.
; deleteTrailingWS:    remove trailing whitespace only.

default rel
bits 64

section .rodata
titleStr db "Listing 18-15", 0
fmtTrim  db "%-18s('%s') = '%s'", 10, 0
nameTrim db "stringTrim", 0
nameDel  db "deleteWS", 0
nameTrail db "deleteTrailingWS", 0

t1       db "     abcdefg     ", 0
t2       db "abcdefg     ", 0
t3       db "     abcdefg", 0
t4       db "          ", 0
t5       db "  a b", 9, "c  ", 0

section .data
align 8
w1       dq 32, 0, w1Buf
w1Buf    times 33 db 0
w2       dq 32, 0, w2Buf
w2Buf    times 33 db 0
w3       dq 32, 0, w3Buf
w3Buf    times 33 db 0

section .text
extern printf

; copyFromCstr: RDI = descriptor, RSI = zero-terminated source.
copyFromCstr:
    push rbx
    mov rbx, [rdi+16]
    xor rcx, rcx
.lp:
    mov al, [rsi+rcx]
    mov [rbx+rcx], al
    test al, al
    jz .done
    inc rcx
    jmp .lp
.done:
    mov [rdi+8], rcx
    pop rbx
    ret

; stringTrim: RDI = descriptor.
stringTrim:
    push rbx
    push r12
    mov r8, [rdi+16]
    mov rcx, [rdi+8]
    xor rbx, rbx
.lead:
    cmp rbx, rcx
    jae .empty
    movzx eax, byte [r8+rbx]
    cmp al, 32
    je .lskip
    cmp al, 9
    je .lskip
    cmp al, 10
    je .lskip
    cmp al, 13
    je .lskip
    jmp .leadDone
.lskip:
    inc rbx
    jmp .lead
.leadDone:
    mov r12, rcx
.trail:
    cmp r12, rbx
    jbe .empty
    movzx eax, byte [r8+r12-1]
    cmp al, 32
    je .tskip
    cmp al, 9
    je .tskip
    cmp al, 10
    je .tskip
    cmp al, 13
    je .tskip
    jmp .have
.tskip:
    dec r12
    jmp .trail
.have:
    mov rcx, r12
    sub rcx, rbx
    xor rdx, rdx
.mv:
    cmp rdx, rcx
    jae .term
    lea rax, [rbx+rdx]
    mov al, [r8+rax]
    mov [r8+rdx], al
    inc rdx
    jmp .mv
.term:
    mov byte [r8+rcx], 0
    mov [rdi+8], rcx
    pop r12
    pop rbx
    ret
.empty:
    mov byte [r8], 0
    mov qword [rdi+8], 0
    pop r12
    pop rbx
    ret

; deleteWS: RDI = descriptor.
deleteWS:
    push rbx
    push r12
    mov r8, [rdi+16]
    mov rcx, [rdi+8]
    xor rbx, rbx                    ; read index
    xor r12, r12                    ; write index
.lp:
    cmp rbx, rcx
    jae .done
    movzx eax, byte [r8+rbx]
    cmp al, 32
    je .skip
    cmp al, 9
    je .skip
    cmp al, 10
    je .skip
    cmp al, 13
    je .skip
    mov [r8+r12], al
    inc r12
.skip:
    inc rbx
    jmp .lp
.done:
    mov byte [r8+r12], 0
    mov [rdi+8], r12
    pop r12
    pop rbx
    ret

; deleteTrailingWS: RDI = descriptor.
deleteTrailingWS:
    push rbx
    push r12
    mov r8, [rdi+16]
    mov rcx, [rdi+8]
    mov r12, rcx
.trail:
    test r12, r12
    jz .term
    movzx eax, byte [r8+r12-1]
    cmp al, 32
    je .skip
    cmp al, 9
    je .skip
    cmp al, 10
    je .skip
    cmp al, 13
    je .skip
    jmp .term
.skip:
    dec r12
    jmp .trail
.term:
    mov byte [r8+r12], 0
    mov [rdi+8], r12
    pop r12
    pop rbx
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

; stringTrim on both-sides, trailing-only, leading-only and all-space input.

    lea rdi, [rel w1]
    lea rsi, [rel t1]
    call copyFromCstr
    lea rdi, [rel w1]
    call stringTrim
    lea rcx, [rel fmtTrim]
    lea rdx, [rel nameTrim]
    lea r8, [rel t1]
    mov r9, [rel w1+16]
    xor eax, eax
    call printf

    lea rdi, [rel w1]
    lea rsi, [rel t2]
    call copyFromCstr
    lea rdi, [rel w1]
    call stringTrim
    lea rcx, [rel fmtTrim]
    lea rdx, [rel nameTrim]
    lea r8, [rel t2]
    mov r9, [rel w1+16]
    xor eax, eax
    call printf

    lea rdi, [rel w1]
    lea rsi, [rel t3]
    call copyFromCstr
    lea rdi, [rel w1]
    call stringTrim
    lea rcx, [rel fmtTrim]
    lea rdx, [rel nameTrim]
    lea r8, [rel t3]
    mov r9, [rel w1+16]
    xor eax, eax
    call printf

    lea rdi, [rel w1]
    lea rsi, [rel t4]
    call copyFromCstr
    lea rdi, [rel w1]
    call stringTrim
    lea rcx, [rel fmtTrim]
    lea rdx, [rel nameTrim]
    lea r8, [rel t4]
    mov r9, [rel w1+16]
    xor eax, eax
    call printf

; deleteWS removes the spaces and the embedded tab.

    lea rdi, [rel w2]
    lea rsi, [rel t5]
    call copyFromCstr
    lea rdi, [rel w2]
    call deleteWS
    lea rcx, [rel fmtTrim]
    lea rdx, [rel nameDel]
    lea r8, [rel t5]
    mov r9, [rel w2+16]
    xor eax, eax
    call printf

; deleteTrailingWS leaves the leading whitespace alone.

    lea rdi, [rel w3]
    lea rsi, [rel t1]
    call copyFromCstr
    lea rdi, [rel w3]
    call deleteTrailingWS
    lea rcx, [rel fmtTrim]
    lea rdx, [rel nameTrail]
    lea r8, [rel t1]
    mov r9, [rel w3+16]
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret