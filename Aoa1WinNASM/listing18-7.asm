; Listing 18-7
;
; prefix / suffix comparisons.
;
; isPrefix: RDI = candidate prefix, RSI = string.  RAX = 1/0.
; isSuffix: RDI = candidate suffix, RSI = string.  RAX = 1/0.

default rel
bits 64

section .rodata
titleStr db "Listing 18-7", 0
fmtPre   db "isPrefix('%s','%s') = %d", 10, 0
fmtSuf   db "isSuffix('%s','%s') = %d", 10, 0

section .data
align 8
strDesc      dq 32, 13, strBuf
strBuf   db "Hello, World!", 0
         times 18 db 0

pre1     dq 16, 5, pre1Buf
pre1Buf  db "Hello", 0
         times 10 db 0

pre2     dq 16, 5, pre2Buf
pre2Buf  db "World", 0
         times 10 db 0

suf1     dq 16, 6, suf1Buf
suf1Buf  db "World!", 0
         times 9 db 0

suf2     dq 16, 5, suf2Buf
suf2Buf  db "Hello", 0
         times 10 db 0

section .text
extern printf

isPrefix:
    mov rcx, [rdi+8]                ; prefix length
    cmp rcx, [rsi+8]
    ja .no
    mov r8, [rdi+16]
    mov r9, [rsi+16]
    xor rdx, rdx
.lp:
    cmp rdx, rcx
    jae .yes
    mov al, [r8+rdx]
    cmp al, [r9+rdx]
    jne .no
    inc rdx
    jmp .lp
.yes:
    mov eax, 1
    ret
.no:
    xor eax, eax
    ret

isSuffix:
    mov rcx, [rdi+8]                ; suffix length
    mov rdx, [rsi+8]                ; string length
    cmp rcx, rdx
    ja .no
    mov r8, [rdi+16]
    mov r9, [rsi+16]
    add r9, rdx
    sub r9, rcx                     ; start of the string's tail
    xor r10, r10
.lp:
    cmp r10, rcx
    jae .yes
    mov al, [r8+r10]
    cmp al, [r9+r10]
    jne .no
    inc r10
    jmp .lp
.yes:
    mov eax, 1
    ret
.no:
    xor eax, eax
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

    lea rdi, [rel pre1]
    lea rsi, [rel strDesc]
    call isPrefix
    lea rcx, [rel fmtPre]
    mov rdx, [rel pre1+16]
    mov r8, [rel strDesc+16]
    mov r9d, eax
    xor eax, eax
    call printf

    lea rdi, [rel pre2]
    lea rsi, [rel strDesc]
    call isPrefix
    lea rcx, [rel fmtPre]
    mov rdx, [rel pre2+16]
    mov r8, [rel strDesc+16]
    mov r9d, eax
    xor eax, eax
    call printf

    lea rdi, [rel suf1]
    lea rsi, [rel strDesc]
    call isSuffix
    lea rcx, [rel fmtSuf]
    mov rdx, [rel suf1+16]
    mov r8, [rel strDesc+16]
    mov r9d, eax
    xor eax, eax
    call printf

    lea rdi, [rel suf2]
    lea rsi, [rel strDesc]
    call isSuffix
    lea rcx, [rel fmtSuf]
    mov rdx, [rel suf2+16]
    mov r8, [rel strDesc+16]
    mov r9d, eax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret