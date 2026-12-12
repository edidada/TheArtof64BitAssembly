; Listing 18-4
;
; stringCpy: copy one string descriptor's data into another.
;
; On entry:  RDI = destination descriptor, RSI = source descriptor.
; Returns:   RAX = 1 on success, 0 if the source would overflow the
;            destination (the destination is then left untouched).

default rel
bits 64

section .rodata
titleStr db "Listing 18-4", 0
fmtCpy   db "stringCpy: ok=%d, len=%llu, dst='%s'", 10, 0

section .data
align 8
src      dq 32, 13, srcBuf
srcBuf   db "Hello, World!", 0
         times 18 db 0

dst      dq 32, 0, dstBuf
dstBuf   times 33 db 0

small    dq 5, 0, smallBuf
smallBuf times 6 db 0

section .text
extern printf

; stringCpy: RDI = dst, RSI = src.  RAX = 1/0.
stringCpy:
    push rbx
    mov rcx, [rsi+8]                ; source length
    cmp rcx, [rdi]                  ; destination maxLen
    ja .fail
    mov rbx, [rsi+16]
    mov rdx, [rdi+16]
    mov r8, rcx                     ; copy len+1 bytes (incl. zero)
.lp:
    mov r9b, [rbx+r8]
    mov [rdx+r8], r9b
    test r8, r8
    jz .done
    dec r8
    jmp .lp
.done:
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

; Successful copy into a 32-character destination.

    lea rdi, [rel dst]
    lea rsi, [rel src]
    call stringCpy

    lea rcx, [rel fmtCpy]
    mov edx, eax
    mov r8, [rel dst+8]
    mov r9, [rel dst+16]
    xor eax, eax
    call printf

; Copy that does not fit into the 5-character destination: the operation
; reports failure and the destination keeps its previous (empty) contents.

    lea rdi, [rel small]
    lea rsi, [rel src]
    call stringCpy

    lea rcx, [rel fmtCpy]
    mov edx, eax
    mov r8, [rel small+8]
    mov r9, [rel small+16]
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret