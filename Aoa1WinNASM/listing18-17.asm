; Listing 18-17
;
; stringCaseCmp: case-insensitive string comparison.
;
; On entry:  RSI = first string, RDI = second string.
; Returns:   RAX = -1/0/1.  Uppercase letters are folded to lowercase
; before each pair of bytes is compared.

default rel
bits 64

section .rodata
titleStr db "Listing 18-17", 0
fmtCC    db "stringCaseCmp('%s','%s') = %lld", 10, 0

section .data
align 8
a1       dq 16, 5, a1Buf
a1Buf    db "Hello", 0
         times 10 db 0
b1       dq 16, 5, b1Buf
b1Buf    db "hello", 0
         times 10 db 0
a2       dq 16, 3, a2Buf
a2Buf    db "abc", 0
         times 12 db 0
b2       dq 16, 3, b2Buf
b2Buf    db "abd", 0
         times 12 db 0
a3       dq 16, 3, a3Buf
a3Buf    db "ABC", 0
         times 12 db 0

section .text
extern printf

stringCaseCmp:
    push rbx
    mov rcx, [rsi+8]
    mov rdx, [rdi+8]
    mov r8, rcx
    cmp r8, rdx
    jbe .min
    mov r8, rdx
.min:
    mov r9, [rsi+16]
    mov r10, [rdi+16]
    xor r11, r11
.lp:
    cmp r11, r8
    jae .lengths
    mov al, [r9+r11]
    cmp al, 'A'
    jb .fold2
    cmp al, 'Z'
    ja .fold2
    add al, 32
.fold2:
    mov bl, [r10+r11]
    cmp bl, 'A'
    jb .cmp
    cmp bl, 'Z'
    ja .cmp
    add bl, 32
.cmp:
    cmp al, bl
    jb .less
    ja .greater
    inc r11
    jmp .lp
.lengths:
    cmp rcx, rdx
    jb .less
    ja .greater
    xor eax, eax
    pop rbx
    ret
.less:
    mov rax, -1
    pop rbx
    ret
.greater:
    mov rax, 1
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

    lea rsi, [rel a1]
    lea rdi, [rel b1]
    call stringCaseCmp
    lea rcx, [rel fmtCC]
    mov rdx, [rel a1+16]
    mov r8, [rel b1+16]
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel a2]
    lea rdi, [rel b2]
    call stringCaseCmp
    lea rcx, [rel fmtCC]
    mov rdx, [rel a2+16]
    mov r8, [rel b2+16]
    mov r9, rax
    xor eax, eax
    call printf

; "ABC" vs "abc": uppercase input folds to lowercase, so they compare equal.

    lea rsi, [rel a3]
    lea rdi, [rel b1]
    call stringCaseCmp
    lea rcx, [rel fmtCC]
    mov rdx, [rel a3+16]
    mov r8, [rel b1+16]
    mov r9, rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret