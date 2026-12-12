; Listing 18-10
;
; findChar / findLastChar.
;
; findChar:     RSI = string descriptor, DL = character.
; findLastChar: RSI = string descriptor, DL = character.
; Both return RAX = index of the character, or -1 when it is not present.

default rel
bits 64

section .rodata
titleStr db "Listing 18-10", 0
fmtFC    db "findChar('%s','%c') = %lld", 10, 0
fmtFLC   db "findLastChar('%s','%c') = %lld", 10, 0

section .data
align 8
src      dq 32, 13, srcBuf
srcBuf   db "Hello, World!", 0
         times 18 db 0

section .text
extern printf

findChar:
    push rbx
    mov rbx, [rsi+16]
    mov rcx, [rsi+8]
    xor rax, rax
.lp:
    cmp rax, rcx
    jae .notFound
    mov r8b, [rbx+rax]
    cmp r8b, dl
    je .found
    inc rax
    jmp .lp
.notFound:
    mov rax, -1
.found:
    pop rbx
    ret

findLastChar:
    push rbx
    mov rbx, [rsi+16]
    mov rcx, [rsi+8]
    test rcx, rcx
    jz .notFound
    mov rax, rcx
    dec rax
.lp:
    mov r8b, [rbx+rax]
    cmp r8b, dl
    je .found
    test rax, rax
    jz .notFound
    dec rax
    jmp .lp
.notFound:
    mov rax, -1
.found:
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

    lea rsi, [rel src]
    mov dl, 'o'
    call findChar
    lea rcx, [rel fmtFC]
    mov rdx, [rel src+16]
    mov r8d, 'o'
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel src]
    mov dl, 'z'
    call findChar
    lea rcx, [rel fmtFC]
    mov rdx, [rel src+16]
    mov r8d, 'z'
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel src]
    mov dl, 'o'
    call findLastChar
    lea rcx, [rel fmtFLC]
    mov rdx, [rel src+16]
    mov r8d, 'o'
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel src]
    mov dl, 'H'
    call findLastChar
    lea rcx, [rel fmtFLC]
    mov rdx, [rel src+16]
    mov r8d, 'H'
    mov r9, rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret