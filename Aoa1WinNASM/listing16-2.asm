; Listing 16-2
;
; File I/O demonstration with kernel32: create listing16-2.tmp, write a
; short text block, close it, reopen it for reading, read it back and
; print the contents.  Uses only CreateFileA/WriteFile/ReadFile/
; CloseHandle/GetStdHandle plus printf.

default rel
bits 64

%define GENERIC_READ           0x80000000
%define GENERIC_WRITE          0x40000000
%define CREATE_ALWAYS          2
%define OPEN_EXISTING          3
%define FILE_ATTRIBUTE_NORMAL  0x80

section .rodata
titleStr  db "Listing 16-2", 0
fileName  db "listing16-2.tmp", 0
fileText  db "Listing 16-2", 13, 10, "Written by kernel32 WriteFile.", 13, 10, 0
fileTextLen equ $ - fileText - 1
fmtWrote  db "Wrote %u bytes to %s", 10, 0
fmtRead   db "Read back %u bytes:", 10, "%s", 0
fmtCErr   db "CreateFileA(write) failed for %s", 10, 0
fmtRErr   db "CreateFileA(read) failed for %s", 10, 0

section .bss
align 8
hFile      resq 1
bytesWrtn  resd 1
bytesRead  resd 1
fileBuf    resb 256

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

; CreateFileA(name, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS,
;             FILE_ATTRIBUTE_NORMAL, NULL)

    lea rcx, [rel fileName]
    mov edx, GENERIC_WRITE
    xor r8d, r8d
    xor r9d, r9d
    mov qword [rbp-32], CREATE_ALWAYS
    mov qword [rbp-24], FILE_ATTRIBUTE_NORMAL
    mov qword [rbp-16], 0
    call CreateFileA
    cmp rax, -1
    je .createFail
    mov [rel hFile], rax

; WriteFile(handle, fileText, fileTextLen, &bytesWrtn, NULL)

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

; Reopen the file for reading.

    lea rcx, [rel fileName]
    mov edx, GENERIC_READ
    xor r8d, r8d
    xor r9d, r9d
    mov qword [rbp-32], OPEN_EXISTING
    mov qword [rbp-24], FILE_ATTRIBUTE_NORMAL
    mov qword [rbp-16], 0
    call CreateFileA
    cmp rax, -1
    je .openFail
    mov [rel hFile], rax

; ReadFile(handle, buffer, 255, &bytesRead, NULL)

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

.createFail:
    lea rcx, [rel fmtCErr]
    lea rdx, [rel fileName]
    xor eax, eax
    call printf
    jmp .done

.openFail:
    lea rcx, [rel fmtRErr]
    lea rdx, [rel fileName]
    xor eax, eax
    call printf

.done:
    leave
    ret