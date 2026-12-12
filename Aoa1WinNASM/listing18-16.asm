; Listing 18-16
;
; stringUpper / stringLower: convert alphabetic characters in place.

default rel
bits 64

section .rodata
titleStr db "Listing 18-16", 0
fmtCase  db "%-12s('%s') = '%s'", 10, 0
nameUp   db "stringUpper", 0
nameLo   db "stringLower", 0

t1       db "Hello, World! 123", 0

section .data
align 8
u1       dq 32, 0, u1Buf
u1Buf    times 33 db 0
l1       dq 32, 0, l1Buf
l1Buf    times 33 db 0

section .text
extern printf

copyFromCstr:
    push rbx
    mov rbx, [rdi+16]
    xor rcx, rcx
.lp:
    mov al, [rsi+rcx]
    mov [rbx+rcx], al
    test al, al
    jz .done
    inc rcx
    jmp .lp
.done:
    mov [rdi+8], rcx
    pop rbx
    ret

; stringUpper: RDI = descriptor.  'a'..'z' -> 'A'..'Z'.
stringUpper:
    mov r8, [rdi+16]
    mov rcx, [rdi+8]
    xor rdx, rdx
.lp:
    cmp rdx, rcx
    jae .done
    mov al, [r8+rdx]
    cmp al, 'a'
    jb .next
    cmp al, 'z'
    ja .next
    sub al, 32
    mov [r8+rdx], al
.next:
    inc rdx
    jmp .lp
.done:
    ret

; stringLower: RDI = descriptor.  'A'..'Z' -> 'a'..'z'.
stringLower:
    mov r8, [rdi+16]
    mov rcx, [rdi+8]
    xor rdx, rdx
.lp:
    cmp rdx, rcx
    jae .done
    mov al, [r8+rdx]
    cmp al, 'A'
    jb .next
    cmp al, 'Z'
    ja .next
    add al, 32
    mov [r8+rdx], al
.next:
    inc rdx
    jmp .lp
.done:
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

    lea rdi, [rel u1]
    lea rsi, [rel t1]
    call copyFromCstr
    lea rdi, [rel u1]
    call stringUpper
    lea rcx, [rel fmtCase]
    lea rdx, [rel nameUp]
    lea r8, [rel t1]
    mov r9, [rel u1+16]
    xor eax, eax
    call printf

    lea rdi, [rel l1]
    lea rsi, [rel t1]
    call copyFromCstr
    lea rdi, [rel l1]
    call stringLower
    lea rcx, [rel fmtCase]
    lea rdx, [rel nameLo]
    lea r8, [rel t1]
    mov r9, [rel l1+16]
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret