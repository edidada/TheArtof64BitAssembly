; Listing 16-1
;
; "Hello, World!" written with the Win32 console API.
; WriteFile is used for the message itself; printf then confirms the
; number of bytes reported by WriteFile.  The program keeps the same
; getTitle/asmMain contract as every other listing (c.cpp drives it).

default rel
bits 64

%define STD_OUTPUT_HANDLE -11

section .rodata
titleStr db "Listing 16-1", 0
hwStr    db "Hello, World!"
hwLen    equ $ - hwStr
fmtOk    db 10, "WriteFile reported %u bytes written", 10, 0

section .bss
align 4
bytesWrtn resd 1

section .text
extern printf
extern GetStdHandle
extern WriteFile

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 48

    mov ecx, STD_OUTPUT_HANDLE
    call GetStdHandle
    mov rcx, rax
    lea rdx, [rel hwStr]
    mov r8d, hwLen
    lea r9, [rel bytesWrtn]
    mov qword [rbp-16], 0          ; 5th arg: lpOverlapped = NULL
    call WriteFile

    lea rcx, [rel fmtOk]
    mov edx, [rel bytesWrtn]
    xor eax, eax
    call printf

    leave
    ret