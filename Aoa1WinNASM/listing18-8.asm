; Listing 18-8
;
; partialCmp: compare the leading characters of a string against a second,
; possibly shorter, string.  This is the "does the string start with this
; partial value" comparison used by the book's partialCmp functions.
;
; On entry:  RSI = source string, RDI = partial string.
; Returns:   RAX = -1/0/1 comparing the partial's length worth of bytes.

default rel
bits 64

section .rodata
titleStr db "Listing 18-8", 0
fmtPC    db "partialCmp('%s','%s') = %lld", 10, 0

section .data
align 8
src      dq 32, 13, srcBuf
srcBuf   db "Hello, World!", 0
         times 18 db 0

pEq      dq 16, 5, pEqBuf
pEqBuf   db "Hello", 0
         times 10 db 0

pLt      dq 16, 5, pLtBuf
pLtBuf   db "Hellp", 0
         times 10 db 0

pGt      dq 16, 5, pGtBuf
pGtBuf   db "Helln", 0
         times 10 db 0

pLong    dq 24, 20, pLongBuf
pLongBuf db "Hello, World!abcdef", 0
         times 4 db 0

section .text
extern printf

partialCmp:
    mov rcx, [rdi+8]                ; partial length
    cmp rcx, [rsi+8]
    ja .less                        ; partial longer than the source
    mov r8, [rsi+16]
    mov r9, [rdi+16]
    xor rdx, rdx
.lp:
    cmp rdx, rcx
    jae .equal
    mov al, [r8+rdx]
    cmp al, [r9+rdx]
    jb .less
    ja .greater
    inc rdx
    jmp .lp
.equal:
    xor eax, eax
    ret
.less:
    mov rax, -1
    ret
.greater:
    mov rax, 1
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
    lea rdi, [rel pEq]
    call partialCmp
    lea rcx, [rel fmtPC]
    mov rdx, [rel src+16]
    mov r8, [rel pEq+16]
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel src]
    lea rdi, [rel pLt]
    call partialCmp
    lea rcx, [rel fmtPC]
    mov rdx, [rel src+16]
    mov r8, [rel pLt+16]
    mov r9, rax
    xor eax, eax
    call printf

    lea rsi, [rel src]
    lea rdi, [rel pGt]
    call partialCmp
    lea rcx, [rel fmtPC]
    mov rdx, [rel src+16]
    mov r8, [rel pGt+16]
    mov r9, rax
    xor eax, eax
    call printf

; Partial longer than the source: the source is less.

    lea rsi, [rel src]
    lea rdi, [rel pLong]
    call partialCmp
    lea rcx, [rel fmtPC]
    mov rdx, [rel src+16]
    mov r8, [rel pLong+16]
    mov r9, rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret