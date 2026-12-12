; aoa15proc.inc
;
; NASM replacement for the "print.asm"-style helper used by chapter 15.
; Defines printSum, which adds two integers and prints the result.
; No asmMain here: the including listing owns the program entry points.

%include "aoa15lib.inc"

%ifndef AOA15PROC_INC
%define AOA15PROC_INC

extern printf

section .rodata
psFmt db "printSum: %d + %d = %d", NL, 0

section .text

; printSum
;   ecx = first addend
;   edx = second addend
; Returns the sum in eax.
; Uses a 48-byte frame so the printed value survives the printf call
; (the 32-byte shadow area belongs to the callee and may be clobbered).
global printSum
printSum:
    push rbp
    mov rbp, rsp
    sub rsp, 48
    mov r9d, ecx
    add r9d, edx
    mov [rbp-8], r9d
    mov r8d, edx
    mov edx, ecx
    lea rcx, [rel psFmt]
    xor eax, eax
    call printf
    mov eax, [rbp-8]
    leave
    ret

%endif