; Listing 12-10
;
; Second BLSI+DEC example: insert a 3-bit field into a packed object.
; The book rotates a 16-bit mask table across a byte array; this port
; keeps the same 3-bit field idea in a 32-bit word.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 12-10", 0
fmtMask  db "3-bit mask before shift=0x%x", nl, 0
fmtLine  db "object=%d, insert=%d, before=0x%x, after=0x%x", nl, 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

global asmMain
asmMain:
    push rbp
    mov  rbp, rsp
    sub  rsp, 96

    mov  dword [rbp-40], 12345678h   ; before
    mov  dword [rbp-8], 7            ; field value
    mov  dword [rbp-12], 5           ; object index

; Bit position = (index * 3) & 31.
    mov  ecx, [rbp-12]
    lea  r9d, [rcx+rcx*2]
    and  r9d, 31
    mov  [rbp-16], r9d               ; shift count

; mask = (blsi(8) - 1) << shift  ==  7 << shift
    mov  r8d, 8
    blsi edx, r8d
    dec  edx
    mov  [rbp-24], edx               ; 3-bit mask
    mov  ecx, [rbp-16]
    shl  edx, cl

; Clear the field, then OR in the shifted value.
    mov  r11d, [rbp-40]
    mov  r10d, edx
    not  r10d
    and  r11d, r10d
    mov  edx, [rbp-8]
    mov  ecx, [rbp-16]
    shl  edx, cl
    or   r11d, edx
    mov  [rbp-32], r11d              ; after

    lea  rcx, [rel fmtMask]
    mov  edx, [rbp-24]
    xor  eax, eax
    call printf

    mov  edx, [rbp-32]
    mov  [rsp+32], rdx               ; after (5th value)
    lea  rcx, [rel fmtLine]
    mov  edx, [rbp-12]
    mov  r8d, [rbp-8]
    mov  r9d, [rbp-40]
    xor  eax, eax
    call printf

    leave
    ret