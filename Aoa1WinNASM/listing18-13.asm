; Listing 18-13
;
; stringInsert: insert one string into another at a given position.
;
; On entry:  RDI = destination, RSI = string to insert, RAX = position.
; Returns:   RAX = 1 on success, 0 if the position is out of range or the
;            result would exceed the destination's maxLen.

default rel
bits 64

section .rodata
titleStr db "Listing 18-13", 0
fmtIns   db "stringInsert('%s', '%s', pos=%llu) -> '%s' (ok=%d)", 10, 0
insXYZ   db "XYZ", 0
insBang  db "!", 0

section .data
align 8
d1       dq 32, 6, d1Buf
d1Buf    db "abcdef", 0
         times 25 db 0

d2       dq 32, 3, d2Buf
d2Buf    db "abc", 0
         times 28 db 0

d3       dq 32, 3, d3Buf
d3Buf    db "abc", 0
         times 28 db 0

insDesc  dq 8, 3, insXYZ
insDesc2 dq 8, 1, insBang

section .text
extern printf

; RDI = dst, RSI = string to insert, RAX = position.  RAX = 1/0.
stringInsert:
    push rbx
    mov rcx, [rdi+8]                ; current length
    mov rdx, [rsi+8]                ; inserted length
    cmp rax, rcx
    ja .fail
    mov r8, rcx
    add r8, rdx
    cmp r8, [rdi]
    ja .fail
    mov r9, [rdi+16]
    mov r10, rcx                    ; shift from the zero byte down
.shift:
    cmp r10, rax
    jb .shiftDone
    mov r11b, [r9+r10]
    lea r8, [r10+rdx]
    mov [r9+r8], r11b
    dec r10
    jmp .shift
.shiftDone:
    mov r8, [rsi+16]
    xor r10, r10
.copy:
    cmp r10, rdx
    jae .fin
    mov r11b, [r8+r10]
    lea rcx, [rax+r10]
    mov [r9+rcx], r11b
    inc r10
    jmp .copy
.fin:
    mov rcx, [rdi+8]
    add rcx, rdx
    mov [rdi+8], rcx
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

; "abcdef" with "XYZ" inserted at offset 3.

    lea rdi, [rel d1]
    lea rsi, [rel insDesc]
    mov rax, 3
    call stringInsert

    lea rcx, [rel fmtIns]
    lea rdx, [rel base1]
    lea r8, [rel insXYZ]
    mov r9, 3
    mov r10, [rel d1+16]
    mov [rsp+32], r10
    mov [rsp+40], rax
    xor eax, eax
    call printf

; "abc" with "!" inserted at the front.

    lea rdi, [rel d2]
    lea rsi, [rel insDesc2]
    xor eax, eax
    call stringInsert

    lea rcx, [rel fmtIns]
    lea rdx, [rel base2]
    lea r8, [rel insBang]
    xor r9d, r9d
    mov r10, [rel d2+16]
    mov [rsp+32], r10
    mov [rsp+40], rax
    xor eax, eax
    call printf

; "abc" with "XYZ" inserted at the end.

    lea rdi, [rel d3]
    lea rsi, [rel insDesc]
    mov rax, 3
    call stringInsert

    lea rcx, [rel fmtIns]
    lea rdx, [rel base2]
    lea r8, [rel insXYZ]
    mov r9, 3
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

section .rodata
base1 db "abcdef", 0
base2 db "abc", 0