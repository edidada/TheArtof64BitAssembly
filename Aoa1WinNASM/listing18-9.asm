; Listing 18-9
;
; stringCat: append one string descriptor to another.
;
; On entry:  RDI = destination, RSI = source to append.
; Returns:   RAX = 1 on success, 0 if the result would exceed the
;            destination's maxLen (destination unchanged).

default rel
bits 64

section .rodata
titleStr db "Listing 18-9", 0
fmtCat   db "stringCat -> '%s' (ok=%d, len=%llu)", 10, 0

section .data
align 8
dst1     dq 32, 7, dst1Buf
dst1Buf  db "Hello, ", 0
         times 24 db 0

cat1     dq 16, 6, cat1Buf
cat1Buf  db "World!", 0
         times 9 db 0

dst2     dq 7, 3, dst2Buf
dst2Buf  db "abc", 0
         times 5 db 0

cat2     dq 16, 5, cat2Buf
cat2Buf  db "defgh", 0
         times 10 db 0

section .text
extern printf

stringCat:
    push rbx
    mov rcx, [rdi+8]                ; destination length
    mov rdx, [rsi+8]                ; source length
    mov r8, rcx
    add r8, rdx                     ; new length
    cmp r8, [rdi]
    ja .fail
    mov r9, [rdi+16]
    add r9, rcx                     ; append point
    mov r10, [rsi+16]
    xor r11, r11
.lp:
    cmp r11, rdx
    ja .done                        ; copy source length + 1 (zero byte)
    mov bl, [r10+r11]
    mov [r9+r11], bl
    inc r11
    jmp .lp
.done:
    mov [rdi+8], r8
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

; "Hello, " + "World!" -> "Hello, World!"

    lea rdi, [rel dst1]
    lea rsi, [rel cat1]
    call stringCat

    lea rcx, [rel fmtCat]
    mov rdx, [rel dst1+16]
    mov r8d, eax
    mov r9, [rel dst1+8]
    xor eax, eax
    call printf

; "abc" (maxLen 7) + "defgh" -> 8 characters, does not fit.

    lea rdi, [rel dst2]
    lea rsi, [rel cat2]
    call stringCat

    lea rcx, [rel fmtCat]
    mov rdx, [rel dst2+16]
    mov r8d, eax
    mov r9, [rel dst2+8]
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret