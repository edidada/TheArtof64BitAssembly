; Listing 18-5
;
; stringCmp: lexicographic comparison of two string descriptors.
;
; On entry:  RSI = first string, RDI = second string.
; Returns:   RAX = -1 (first < second), 0 (equal), 1 (first > second).
;
; The comparison stops at the first differing byte; if one string is a
; prefix of the other, the shorter string compares less.

default rel
bits 64

section .rodata
titleStr db "Listing 18-5", 0
fmtCmp   db "stringCmp('%s','%s') = %lld", 10, 0

section .data
align 8
aDesc    dq 16, 5, aBuf
aBuf     db "apple", 0
         times 10 db 0

bDesc    dq 16, 5, bBuf
bBuf     db "apple", 0
         times 10 db 0

cDesc    dq 16, 6, cBuf
cBuf     db "banana", 0
         times 9 db 0

dDesc    dq 16, 4, dBuf
dBuf     db "appl", 0
         times 11 db 0

section .text
extern printf

stringCmp:
    push rbx
    mov rcx, [rsi+8]                ; first length
    mov rdx, [rdi+8]                ; second length
    mov r8, rcx
    cmp r8, rdx
    jbe .min
    mov r8, rdx
.min:
    mov r9, [rsi+16]
    mov r10, [rdi+16]
    xor rbx, rbx
.lp:
    cmp rbx, r8
    jae .lengths
    movzx eax, byte [r9+rbx]
    movzx r11d, byte [r10+rbx]
    cmp eax, r11d
    jb .less
    ja .greater
    inc rbx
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

; Equal strings.

    lea rsi, [rel aDesc]
    lea rdi, [rel bDesc]
    call stringCmp

    lea rcx, [rel fmtCmp]
    mov rdx, [rel aDesc+16]
    mov r8, [rel bDesc+16]
    mov r9, rax
    xor eax, eax
    call printf

; Less than:'apple' < 'banana'.

    lea rsi, [rel aDesc]
    lea rdi, [rel cDesc]
    call stringCmp

    lea rcx, [rel fmtCmp]
    mov rdx, [rel aDesc+16]
    mov r8, [rel cDesc+16]
    mov r9, rax
    xor eax, eax
    call printf

; Greater than:'banana' > 'apple'.

    lea rsi, [rel cDesc]
    lea rdi, [rel aDesc]
    call stringCmp

    lea rcx, [rel fmtCmp]
    mov rdx, [rel cDesc+16]
    mov r8, [rel aDesc+16]
    mov r9, rax
    xor eax, eax
    call printf

; Prefix case:'apple' > 'appl' because it is longer.

    lea rsi, [rel aDesc]
    lea rdi, [rel dDesc]
    call stringCmp

    lea rcx, [rel fmtCmp]
    mov rdx, [rel aDesc+16]
    mov r8, [rel dDesc+16]
    mov r9, rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret