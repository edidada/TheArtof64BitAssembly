; Listing 19-5
;
; csetToString: expand a character set into a string of its members.
;
; The set is scanned from character code 0 to 255; every set bit emits
; its character code, so the result is in ascending order.  At most 256
; characters plus the zero terminator are produced.  The program builds
; four sets at run time and prints each string with its length.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 19-5", 0
fmtLine   db "%-8s '%s' length=%llu  %s", nl, 0
okStr     db "OK", 0
failStr   db "FAIL", 0
emptyName db "empty", 0
vowelName db "vowels", 0
digitName db "digits", 0
upperName db "A-Z", 0

; Characters used to build the vowel set.

vowelChar db "aeiou", 0

vowelCnt equ 5
capacity equ 256

section .data
align 16
emptyCset times 32 db 0
align 16
vowelCset times 32 db 0
align 16
digitCset times 32 db 0
align 16
upperCset times 32 db 0

; Room for all 256 characters plus the zero terminator:

align 16
result    times 300 db 0

section .text
extern printf

; l195_add: RCX = cset, EDX = character code.

l195_add:
    bts qword [rcx], rdx
    ret

; l195_toString: expand a set into a zero-terminated string.
;
;   RCX = cset, RDX = destination buffer, R8D = capacity
;
; Returns RAX = number of characters stored.  When the set does not fit,
; the destination is set to the empty string and -1 is returned.

l195_toString:
    mov r9, rcx                     ; cset
    xor eax, eax                    ; output length
    xor ecx, ecx                    ; character code
.strLoop:
    cmp ecx, 256
    jae .strDone
    bt qword [r9], rcx
    jnc .strNext
    cmp eax, r8d                    ; room for one more?
    jae .strFull
    mov byte [rdx+rax], cl
    inc eax
.strNext:
    inc ecx
    jmp .strLoop
.strDone:
    mov byte [rdx+rax], 0
    ret
.strFull:
    mov byte [rdx], 0
    mov rax, -1
    ret

; l195_show: expand one set and print the string and its length.
;
;   RCX = cset, RDX = set name, R8D = expected length

l195_show:
    push rbx
    push r12
    push r13
    sub rsp, 48

    mov rbx, rdx                    ; set name
    mov r12d, r8d                   ; expected length
    lea rdx, [rel result]
    mov r8d, capacity
    call l195_toString
    mov r13, rax                    ; length (or -1)

    lea rax, [rel failStr]
    cmp r13d, r12d
    jne .show1
    lea rax, [rel okStr]
.show1:
    mov [rsp+32], rax
    lea rcx, [rel fmtLine]
    mov rdx, rbx
    lea r8, [rel result]
    mov r9, r13
    xor eax, eax
    call printf

    add rsp, 48
    pop r13
    pop r12
    pop rbx
    ret

; Return program title to C++ program:

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; Here is the "asmMain" function.

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 48

; Vowel set {a,e,i,o,u}.

    mov dword [rbp-4], 0
.vowelLoop:
    movsxd rax, dword [rbp-4]
    lea r10, [rel vowelChar]
    movzx edx, byte [r10+rax]
    lea rcx, [rel vowelCset]
    call l195_add
    inc dword [rbp-4]
    cmp dword [rbp-4], vowelCnt
    jl .vowelLoop

; Numeric set: '0'-'9'.

    mov dword [rbp-4], 030h
.digitLoop:
    cmp dword [rbp-4], 03ah
    jge .digitDone
    lea rcx, [rel digitCset]
    mov edx, [rbp-4]
    call l195_add
    inc dword [rbp-4]
    jmp .digitLoop
.digitDone:

; Upper case set: 'A'-'Z'.

    mov dword [rbp-4], 041h
.upperLoop:
    cmp dword [rbp-4], 05bh
    jge .upperDone
    lea rcx, [rel upperCset]
    mov edx, [rbp-4]
    call l195_add
    inc dword [rbp-4]
    jmp .upperLoop
.upperDone:

; Expand and print each set.  The empty set still produces "".

    lea rcx, [rel emptyCset]
    lea rdx, [rel emptyName]
    mov r8d, 0
    call l195_show

    lea rcx, [rel vowelCset]
    lea rdx, [rel vowelName]
    mov r8d, vowelCnt
    call l195_show

    lea rcx, [rel digitCset]
    lea rdx, [rel digitName]
    mov r8d, 10
    call l195_show

    lea rcx, [rel upperCset]
    lea rdx, [rel upperName]
    mov r8d, 26
    call l195_show

    leave
    ret