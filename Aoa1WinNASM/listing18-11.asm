; Listing 18-11
;
; findStr / findLastStr.
;
; findStr:     RSI = haystack descriptor, RDI = needle descriptor.
; findLastStr: RSI = haystack descriptor, RDI = needle descriptor.
; Both return RAX = index of the first/last match, or -1 when there is no
; match.  An empty needle matches at offset 0 (findStr) or at the end of
; the haystack (findLastStr).

default rel
bits 64

section .rodata
titleStr db "Listing 18-11", 0
fmtFS    db "findStr('%s','%s') = %lld", 10, 0
fmtFLS   db "findLastStr('%s','%s') = %lld", 10, 0

section .data
align 8
hay      dq 64, 43, hayBuf
hayBuf   db "the quick brown fox jumps over the lazy dog", 0
         times 20 db 0

nThe     dq 8, 3, nTheBuf
nTheBuf  db "the", 0
         times 4 db 0

nFox     dq 8, 3, nFoxBuf
nFoxBuf  db "fox", 0
         times 4 db 0

nCat     dq 8, 3, nCatBuf
nCatBuf  db "cat", 0
         times 4 db 0

section .text
extern printf

findStr:
    push rbx
    mov r8, [rsi+8]                 ; haystack length
    mov r9, [rdi+8]                 ; needle length
    test r9, r9
    jz .zero
    cmp r9, r8
    ja .notFound
    mov r10, [rsi+16]
    mov r11, [rdi+16]
    xor rax, rax                    ; candidate start index
.outer:
    mov rcx, r8
    sub rcx, r9                     ; last possible start index
    cmp rax, rcx
    ja .notFound
    xor rdx, rdx
.inner:
    cmp rdx, r9
    jae .found
    lea rcx, [rax+rdx]
    mov bl, [r10+rcx]
    cmp bl, [r11+rdx]
    jne .next
    inc rdx
    jmp .inner
.next:
    inc rax
    jmp .outer
.zero:
    xor eax, eax
    pop rbx
    ret
.notFound:
    mov rax, -1
.found:
    pop rbx
    ret

findLastStr:
    push rbx
    mov r8, [rsi+8]
    mov r9, [rdi+8]
    test r9, r9
    jz .empty
    cmp r9, r8
    ja .notFound
    mov r10, [rsi+16]
    mov r11, [rdi+16]
    mov rax, r8
    sub rax, r9                     ; last possible start index
.outer:
    xor rdx, rdx
.inner:
    cmp rdx, r9
    jae .found
    lea rcx, [rax+rdx]
    mov bl, [r10+rcx]
    cmp bl, [r11+rdx]
    jne .next
    inc rdx
    jmp .inner
.next:
    test rax, rax
    jz .notFound
    dec rax
    jmp .outer
.empty:
    mov rax, r8                     ; empty needle: end of haystack
    pop rbx
    ret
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

    lea rsi, [rel hay]
    lea rdi, [rel nThe]
    call findStr
    lea rcx, [rel fmtFS]
    mov rdx, [rel hay+16]
    mov r8, [rel nThe+16]
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel hay]
    lea rdi, [rel nFox]
    call findStr
    lea rcx, [rel fmtFS]
    mov rdx, [rel hay+16]
    mov r8, [rel nFox+16]
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel hay]
    lea rdi, [rel nCat]
    call findStr
    lea rcx, [rel fmtFS]
    mov rdx, [rel hay+16]
    mov r8, [rel nCat+16]
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel hay]
    lea rdi, [rel nThe]
    call findLastStr
    lea rcx, [rel fmtFLS]
    mov rdx, [rel hay+16]
    mov r8, [rel nThe+16]
    mov r9, rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret