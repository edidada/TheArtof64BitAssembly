; Listing 17-5
;
; strchr / strrchr: naive byte scans that return a pointer to the match
; (or NULL).  strrchr keeps scanning to the terminator and remembers the
; last match.  Results are printed as offsets into the test string.

default rel
bits 64

NL equ 10

section .rodata
titleStr db "Listing 17-5", 0
chrStr   db "The art of assembly language", 0
fmtChr   db "strchr/strrchr: str=[%s] char=[%c] first=%d last=%d", NL, 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; strchr_byte - rcx = string, edx = character; returns pointer or NULL.
strchr_byte:
.loop:
    mov al, [rcx]
    cmp al, dl
    je .found
    test al, al
    jz .notFound
    inc rcx
    jmp .loop
.found:
    mov rax, rcx
    ret
.notFound:
    xor eax, eax
    ret

; strrchr_byte - rcx = string, edx = character; returns last match or NULL.
strrchr_byte:
    xor eax, eax
.loop:
    mov r9b, [rcx]
    cmp r9b, dl
    jne .next
    mov rax, rcx
.next:
    test r9b, r9b
    jz .done
    inc rcx
    jmp .loop
.done:
    ret

; offsetOf - rcx = base, rax = pointer; returns offset or -1 for NULL.
offsetOf:
    test rax, rax
    jz .none
    sub rax, rcx
    ret
.none:
    mov rax, -1
    ret

; doSearch - ecx = character to search for.
doSearch:
    push rbp
    mov rbp, rsp
    sub rsp, 64
    mov [rbp-8], ecx

    lea rcx, [rel chrStr]
    mov edx, [rbp-8]
    call strchr_byte
    lea rcx, [rel chrStr]
    call offsetOf
    mov [rbp-16], rax

    lea rcx, [rel chrStr]
    mov edx, [rbp-8]
    call strrchr_byte
    lea rcx, [rel chrStr]
    call offsetOf
    mov [rbp-24], rax

    mov rax, [rbp-24]
    mov [rsp+32], rax
    lea rcx, [rel fmtChr]
    lea rdx, [rel chrStr]
    mov r8d, [rbp-8]
    mov r9d, [rbp-16]
    xor eax, eax
    call printf
    leave
    ret

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    mov ecx, 'a'
    call doSearch
    mov ecx, 'z'
    call doSearch
    mov ecx, ' '
    call doSearch
    leave
    ret