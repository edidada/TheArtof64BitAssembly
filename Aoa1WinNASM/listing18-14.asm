; Listing 18-14
;
; stringDelete: remove characters from a string in place.
;
; On entry:  RDI = destination, RAX = position, RCX = character count.
; Returns:   RAX = 1 on success, -0 if position is beyond the string
;            (in which case nothing is changed).

default rel
bits 64

section .rodata
titleStr db "Listing 18-14", 0
fmtDel   db "stringDelete('%s', pos=%llu, count=%llu) -> '%s' (ok=%d)", 10, 0
base1    db "abcdefgh", 0
base2    db "abcdef", 0

section .data
align 8
d1       dq 32, 8, d1Buf
d1Buf    db "abcdefgh", 0
         times 23 db 0

d2       dq 32, 8, d2Buf
d2Buf    db "abcdefgh", 0
         times 23 db 0

d3       dq 32, 6, d3Buf
d3Buf    db "abcdef", 0
         times 25 db 0

section .text
extern printf

; RDI = dst, RAX = position, RCX = count.  RAX = 1/0.
stringDelete:
    push rbx
    mov rdx, [rdi+8]                ; length
    cmp rax, rdx
    ja .fail
    mov r8, rdx
    sub r8, rax                     ; characters available from position
    cmp rcx, r8
    jbe .ok
    mov rcx, r8                     ; clamp the count
.ok:
    mov r9, [rdi+16]
    mov r10, rax
    add r10, rcx                    ; source index
    mov r11, rax                    ; destination index
    mov r8, rdx                     ; copy through the zero byte at [len]
.mv:
    cmp r10, r8
    ja .fin
    mov bl, [r9+r10]
    mov [r9+r11], bl
    inc r10
    inc r11
    jmp .mv
.fin:
    sub rdx, rcx
    mov [rdi+8], rdx
    mov eax, 1
    pop rbx
    ret
.fail:
    xor eax, eax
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

; Delete 2 characters at offset 2: "abefgh".

    lea rdi, [rel d1]
    mov rax, 2
    mov rcx, 2
    call stringDelete

    lea rcx, [rel fmtDel]
    lea rdx, [rel base1]
    mov r8, 2
    mov r9, 2
    mov r10, [rel d1+16]
    mov [rsp+32], r10
    mov [rsp+40], rax
    xor eax, eax
    call printf

; Delete 10 characters at offset 6: the count is clamped to 2.

    lea rdi, [rel d2]
    mov rax, 6
    mov rcx, 10
    call stringDelete

    lea rcx, [rel fmtDel]
    lea rdx, [rel base1]
    mov r8, 6
    mov r9, 10
    mov r10, [rel d2+16]
    mov [rsp+32], r10
    mov [rsp+40], rax
    xor eax, eax
    call printf

; Position beyond the end of the string: fail, string unchanged.

    lea rdi, [rel d3]
    mov rax, 99
    mov rcx, 1
    call stringDelete

    lea rcx, [rel fmtDel]
    lea rdx, [rel base2]
    mov r8, 99
    mov r9, 1
    mov r10, [rel d3+16]
    mov [rsp+32], r10
    mov [rsp+40], rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret