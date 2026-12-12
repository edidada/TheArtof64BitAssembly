; Listing 16-3
;
; "Dialog box" style demonstration without user32: printf prints the
; prompt text (standing in for MessageBox), the program writes a text
; file, reads it back and reports the file length.

default rel
bits 64

%define GENERIC_READ           0x80000000
%define GENERIC_WRITE          0x40000000
%define CREATE_ALWAYS          2
%define OPEN_EXISTING          3
%define FILE_ATTRIBUTE_NORMAL  0x80

section .rodata
titleStr db "Listing 16-3", 0
fileName db "listing16-3.tmp", 0
fileText db "Dialog Box Demonstration", 13, 10
         db "This text was written with kernel32 calls.", 13, 10, 0
fileTextLen equ $ - fileText - 1
fmtPrompt db "----- Dialog Box Demonstration -----", 10
          db "Dialog Box Title: about to write %s", 10, 0
fmtPrompt2 db "Press OK (conceptually) and continue...", 10, 0
fmtWrote  db "Wrote %u bytes", 10, 0
fmtChunk  db "%.*s", 0
fmtLen    db "Listing 16-3: file length = %u bytes", 10, 0
fmtErr    db "CreateFileA failed (error path)", 10, 0

section .bss
align 8
hFile      resq 1
bytesWrtn  resd 1
bytesRead  resd 1
totalBytes resd 1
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

    mov dword [rel totalBytes], 0

; Dialog-style prompt text.

    lea rcx, [rel fmtPrompt]
    lea rdx, [rel fileName]
    xor eax, eax
    call printf
    lea rcx, [rel fmtPrompt2]
    xor eax, eax
    call printf

; Create and write the file.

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
    xor eax, eax
    call printf

    mov rcx, [rel hFile]
    call CloseHandle

; Reopen and stream it back in 256-byte chunks.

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

.readLoop:
    mov rcx, [rel hFile]
    lea rdx, [rel fileBuf]
    mov r8d, 256
    lea r9, [rel bytesRead]
    mov qword [rbp-32], 0
    call ReadFile
    test eax, eax
    jz .readDone
    mov eax, [rel bytesRead]
    test eax, eax
    jz .readDone
    add [rel totalBytes], eax

    mov edx, eax
    lea r8, [rel fileBuf]
    lea rcx, [rel fmtChunk]
    xor eax, eax
    call printf
    jmp .readLoop

.readDone:
    mov rcx, [rel hFile]
    call CloseHandle

    lea rcx, [rel fmtLen]
    mov edx, [rel totalBytes]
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