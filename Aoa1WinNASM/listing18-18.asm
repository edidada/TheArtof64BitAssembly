; Listing 18-18
;
; Small timing test: stringCmp versus stringCaseCmp.
;
; The book benchmarks the four stringCmp variants over millions of calls.
; This port keeps a single simple implementation of each operation and runs
; 100,000 comparisons over 250-character strings, reporting cycle counts
; from RDTSC (no libc timing function is used).

default rel
bits 64

ITERATIONS equ 100000
STRLEN     equ 250

section .rodata
titleStr db "Listing 18-18", 0
fmtTime  db "%-22s %llu cycles, iterations=%llu, len=%llu", 10, 0
nameCmp  db "stringCmp", 0
nameCCmp db "stringCaseCmp", 0

section .data
align 16
bufA     times 256 db 0
bufB     times 256 db 0
bufC     times 256 db 0

descA    dq 256, STRLEN, bufA
descB    dq 256, STRLEN, bufB
descC    dq 256, STRLEN, bufC

section .text
extern printf

stringCmp:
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
    push r13
    push r14
    sub rsp, 48

; Generate two identical lowercase strings in bufA and bufB, and an
; uppercase copy in bufC.

    lea rdi, [rel bufA]
    lea rsi, [rel bufB]
    lea r12, [rel bufC]
    xor ecx, ecx
.gen:
    mov eax, ecx
    xor edx, edx
    mov r8d, 26
    div r8d                         ; edx = ecx % 26
    lea r9d, [rdx+97]               ; 'a' + remainder
    mov [rdi+rcx], r9b
    mov [rsi+rcx], r9b
    sub r9d, 32
    mov [r12+rcx], r9b
    inc ecx
    cmp ecx, STRLEN
    jb .gen
    mov byte [rdi+STRLEN], 0
    mov byte [rsi+STRLEN], 0
    mov byte [r12+STRLEN], 0

; Time stringCmp on two identical lowercase strings.

    lea rsi, [rel descA]
    lea rdi, [rel descB]
    call stringCmp                  ; warm up

    lfence
    rdtsc
    shl rdx, 32
    or rax, rdx
    mov r13, rax

    mov ebx, ITERATIONS
.l1:
    lea rsi, [rel descA]
    lea rdi, [rel descB]
    call stringCmp
    dec ebx
    jnz .l1

    lfence
    rdtsc
    shl rdx, 32
    or rax, rdx
    sub rax, r13
    mov r14, rax

    lea rcx, [rel fmtTime]
    lea rdx, [rel nameCmp]
    mov r8, r14
    mov r9, ITERATIONS
    mov qword [rsp+32], STRLEN
    xor eax, eax
    call printf

; Time stringCaseCmp on a lowercase string versus an uppercase copy of it.

    lea rsi, [rel descA]
    lea rdi, [rel descC]
    call stringCaseCmp              ; warm up

    lfence
    rdtsc
    shl rdx, 32
    or rax, rdx
    mov r13, rax

    mov ebx, ITERATIONS
.l2:
    lea rsi, [rel descA]
    lea rdi, [rel descC]
    call stringCaseCmp
    dec ebx
    jnz .l2

    lfence
    rdtsc
    shl rdx, 32
    or rax, rdx
    sub rax, r13
    mov r14, rax

    lea rcx, [rel fmtTime]
    lea rdx, [rel nameCCmp]
    mov r8, r14
    mov r9, ITERATIONS
    mov qword [rsp+32], STRLEN
    xor eax, eax
    call printf

    add rsp, 48
    pop r14
    pop r13
    pop r12
    pop rbx
    leave
    ret