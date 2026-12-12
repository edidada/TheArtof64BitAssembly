; Listing 17-6
;
; strstr / strrstr: naive substring search (no SSE, no libc search).
; strstr returns the first match; strrstr keeps scanning and remembers
; the last match.  Offsets are printed, -1 meaning "not found".

default rel
bits 64

NL equ 10

section .rodata
titleStr db "Listing 17-6", 0
hayStr   db "abracadabra abracadabra", 0
needle1  db "abra", 0
needle2  db "cad", 0
needle3  db "zzz", 0
fmtStr   db 'strstr/strrstr("%s","%s") -> first=%d last=%d', NL, 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; strstr_naive - rcx = haystack, rdx = needle; returns pointer or NULL.
strstr_naive:
    mov r9, rdx
.outer:
    mov r10, rcx
    mov r11, r9
.inner:
    mov al, [r11]
    test al, al
    jz .found
    cmp al, [r10]
    jne .nextHay
    inc r10
    inc r11
    jmp .inner
.nextHay:
    cmp byte [rcx], 0
    jz .notFound
    inc rcx
    jmp .outer
.found:
    mov rax, rcx
    ret
.notFound:
    xor eax, eax
    ret

; strrstr_naive - rcx = haystack, rdx = needle; returns last match or NULL.
strrstr_naive:
    xor eax, eax
.outer:
    mov r10, rcx
    mov r11, rdx
.inner:
    mov r9b, [r11]
    test r9b, r9b
    jz .matched
    cmp r9b, [r10]
    jne .advance
    inc r10
    inc r11
    jmp .inner
.matched:
    mov rax, rcx
.advance:
    cmp byte [rcx], 0
    jz .done
    inc rcx
    jmp .outer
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

; doNeedle - rcx = needle; searches the fixed haystack and prints.
doNeedle:
    push rbp
    mov rbp, rsp
    sub rsp, 64
    mov [rbp-8], rcx

    lea rcx, [rel hayStr]
    mov rdx, [rbp-8]
    call strstr_naive
    lea rcx, [rel hayStr]
    call offsetOf
    mov [rbp-16], rax

    lea rcx, [rel hayStr]
    mov rdx, [rbp-8]
    call strrstr_naive
    lea rcx, [rel hayStr]
    call offsetOf
    mov [rbp-24], rax

    mov rax, [rbp-24]
    mov [rsp+32], rax
    lea rcx, [rel fmtStr]
    lea rdx, [rel hayStr]
    mov r8, [rbp-8]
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
    lea rcx, [rel needle1]
    call doNeedle
    lea rcx, [rel needle2]
    call doNeedle
    lea rcx, [rel needle3]
    call doNeedle
    leave
    ret