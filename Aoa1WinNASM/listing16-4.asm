; Listing 16-4
;
; File I/O demonstration: instead of prompting for a filename (the
; original read stdin, which this harness must not do), the program
; creates listing16-4.tmp, writes two lines, reads them back and prints
; the contents plus the byte count.

default rel
bits 64

%define GENERIC_READ           0x80000000
%define GENERIC_WRITE          0x40000000
%define CREATE_ALWAYS          2
%define OPEN_EXISTING          3
%define FILE_ATTRIBUTE_NORMAL  0x80

section .rodata
titleStr db "Listing 16-4", 0
fileName db "listing16-4.tmp", 0
fileText db "line 1: The Art of 64-bit Assembly", 13, 10
         db "line 2: NASM port of listing 16-4", 13, 10, 0
fileTextLen equ $ - fileText - 1
fmtWrote db "Wrote %u bytes to %s", 10, 0
fmtRead  db "Read back %u bytes:", 10, "%s", 0
fmtErr   db "CreateFileA failed", 10, 0

section .bss
align 8
hFile     resq 1
bytesWrtn resd 1
bytesRead resd 1
fileBuf   resb 256

section .text
extern printf
extern CreateFileA
extern WriteFile
extern ReadFile
extern CloseHandle

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 64

    lea rcx, [rel fileName]
    mov edx, GENERIC_WRITE
    xor r8d, r8d
    xor r9d, r9d
    mov qword [rbp-32], CREATE_ALWAYS
    mov qword [rbp-24], FILE_ATTRIBUTE_NORMAL
    mov qword [rbp-16], 0
    call CreateFileA
    cmp rax, -1
    je .fail
    mov [rel hFile], rax

    mov rcx, rax
    lea rdx, [rel fileText]
    mov r8d, fileTextLen
    lea r9, [rel bytesWrtn]
    mov qword [rbp-32], 0
    call WriteFile

    lea rcx, [rel fmtWrote]
    mov edx, [rel bytesWrtn]
    lea r8, [rel fileName]
    xor eax, eax
    call printf

    mov rcx, [rel hFile]
    call CloseHandle

    lea rcx, [rel fileName]
    mov edx, GENERIC_READ
    xor r8d, r8d
    xor r9d, r9d
    mov qword [rbp-32], OPEN_EXISTING
    mov qword [rbp-24], FILE_ATTRIBUTE_NORMAL
    mov qword [rbp-16], 0
    call CreateFileA
    cmp rax, -1
    je .fail
    mov [rel hFile], rax

    mov rcx, rax
    lea rdx, [rel fileBuf]
    mov r8d, 255
    lea r9, [rel bytesRead]
    mov qword [rbp-32], 0
    call ReadFile

    mov ecx, [rel bytesRead]
    lea rax, [rel fileBuf]
    mov byte [rax + rcx], 0

    mov rcx, [rel hFile]
    call CloseHandle

    lea rcx, [rel fmtRead]
    mov edx, [rel bytesRead]
    lea r8, [rel fileBuf]
    xor eax, eax
    call printf
    jmp .done

.fail:
    lea rcx, [rel fmtErr]
    xor eax, eax
    call printf

.done:
    leave
    ret