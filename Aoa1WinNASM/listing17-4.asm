; Listing 17-4
;
; strcmp: byte-at-a-time comparison returning the signed difference of
; the first differing characters (or zero when both strings end).

default rel
bits 64

NL equ 10

section .rodata
titleStr db "Listing 17-4", 0
fmtCmp   db 'strcmp("%s","%s") = %d (%s)', NL, 0
negStr   db "negative", 0
zeroStr  db "zero", 0
posStr   db "positive", 0

section .data
c1a db "abc", 0
c1b db "abc", 0
c2a db "abc", 0
c2b db "abd", 0
c3a db "abd", 0
c3b db "abc", 0
c4a db "abc", 0
c4b db "ab", 0
c5a db "", 0
c5b db "", 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; strcmp_byte - rcx = left, rdx = right.
; Returns <0, 0 or >0 in rax (sign-extended byte difference).
strcmp_byte:
    xor eax, eax
.loop:
    mov al, [rcx]
    mov r8b, [rdx]
    cmp al, r8b
    jne .diff
    test al, al
    jz .equal
    inc rcx
    inc rdx
    jmp .loop
.diff:
    movzx eax, al
    movzx r8d, r8b
    sub eax, r8d
    movsx rax, al
    ret
.equal:
    xor eax, eax
    ret

; doCmp - rcx = left, rdx = right; compares and prints one line.
doCmp:
    push rbp
    mov rbp, rsp
    sub rsp, 64
    mov [rbp-8], rcx
    mov [rbp-16], rdx
    call strcmp_byte
    mov [rbp-24], eax
    test eax, eax
    jz .zero
    js .neg
    lea r10, [rel posStr]
    jmp .have
.zero:
    lea r10, [rel zeroStr]
    jmp .have
.neg:
    lea r10, [rel negStr]
.have:
    mov [rsp+32], r10
    lea rcx, [rel fmtCmp]
    mov rdx, [rbp-8]
    mov r8, [rbp-16]
    mov r9d, [rbp-24]
    xor eax, eax
    call printf
    leave
    ret

%macro TESTCMP 2
    lea rcx, [rel %1]
    lea rdx, [rel %2]
    call doCmp
%endmacro

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    TESTCMP c1a, c1b
    TESTCMP c2a, c2b
    TESTCMP c3a, c3b
    TESTCMP c4a, c4b
    TESTCMP c5a, c5b
    leave
    ret