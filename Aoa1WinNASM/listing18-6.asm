; Listing 18-6
;
; substring: extract a piece of a string descriptor into another descriptor.
;
; On entry:  RDI = destination, RSI = source, RAX = start index,
;            RCX = length of the substring.
; Returns:   RAX = 1 on success, 0 if the requested range is out of
;            bounds or does not fit in the destination.

default rel
bits 64

section .rodata
titleStr db "Listing 18-6", 0
fmtSub   db "substring('%s', start=%llu, len=%llu) = '%s' (ok=%d)", 10, 0

section .data
align 8
src      dq 32, 13, srcBuf
srcBuf   db "Hello, World!", 0
         times 18 db 0

dst      dq 32, 0, dstBuf
dstBuf   times 33 db 0

section .text
extern printf

substring:
    push rbx
    mov r8, [rsi+8]                 ; source length
    cmp rax, r8
    ja .fail
    mov r9, rax
    add r9, rcx
    cmp r9, r8
    ja .fail
    cmp rcx, [rdi]                  ; destination maxLen
    ja .fail
    mov rbx, [rsi+16]
    add rbx, rax                    ; start of the substring
    mov rdx, [rdi+16]
    xor r10, r10
.lp:
    cmp r10, rcx
    jae .term
    mov r11b, [rbx+r10]
    mov [rdx+r10], r11b
    inc r10
    jmp .lp
.term:
    mov byte [rdx+rcx], 0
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

; substring("Hello, World!", 7, 5) -> "World"

    lea rdi, [rel dst]
    lea rsi, [rel src]
    mov rax, 7
    mov rcx, 5
    call substring

    lea rcx, [rel fmtSub]
    mov rdx, [rel src+16]
    mov r8, 7
    mov r9, 5
    mov r10, [rel dst+16]
    mov [rsp+32], r10
    mov [rsp+40], rax
    xor eax, eax
    call printf

; substring("Hello, World!", 0, 5) -> "Hello"

    lea rdi, [rel dst]
    lea rsi, [rel src]
    xor eax, eax
    mov rcx, 5
    call substring

    lea rcx, [rel fmtSub]
    mov rdx, [rel src+16]
    xor r8d, r8d
    mov r9, 5
    mov r10, [rel dst+16]
    mov [rsp+32], r10
    mov [rsp+40], rax
    xor eax, eax
    call printf

; Out-of-bounds request: start 10 plus length 10 exceeds the source length.

    lea rdi, [rel dst]
    lea rsi, [rel src]
    mov rax, 10
    mov rcx, 10
    call substring

    lea rcx, [rel fmtSub]
    mov rdx, [rel src+16]
    mov r8, 10
    mov r9, 10
    mov r10, [rel dst+16]
    mov [rsp+32], r10
    mov [rsp+40], rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret