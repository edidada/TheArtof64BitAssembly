; Listing 13-8
;
; Macro-based fixed-point to string conversion. The book converts
; 80-bit reals; this port uses the integer fixed-point simplification
; (value / 100 with two decimal digits) suggested by the exercise.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 13-8", 0
fmtStr   db "fixed-point %d -> '%s'", nl, 0

section .bss
numBuf resb 32
numTmp resb 32

section .text
extern printf

; u64toa: RAX = unsigned value, RDI = destination.
; Writes decimal digits plus a terminating zero and advances RDI.
u64toa:
    push rbx
    push r12
    mov  rbx, rdi
    mov  r12, 10
    lea  r8, [rel numTmp+31]
    mov  byte [r8], 0
.digit:
    xor  edx, edx
    div  r12
    add  dl, '0'
    dec  r8
    mov  [r8], dl
    test rax, rax
    jnz  .digit
.copy:
    mov  dl, [r8]
    test dl, dl
    jz   .copydone
    mov  [rbx], dl
    inc  rbx
    inc  r8
    jmp  .copy
.copydone:
    mov  byte [rbx], 0
    mov  rdi, rbx
    pop  r12
    pop  rbx
    ret

; fixedToStr: RAX = fixed-point value (x100), RDI = destination.
fixedToStr:
    push rbx
    push r12
    sub  rsp, 8
    mov  rbx, rax
    xor  edx, edx
    mov  rcx, 100
    div  rcx
    mov  r12, rdx              ; fractional part (0..99)
    call u64toa                ; integer part, RDI advanced
    mov  byte [rdi], '.'
    inc  rdi
    mov  rax, r12
    xor  edx, edx
    mov  rcx, 10
    div  rcx
    add  al, '0'               ; tens digit
    mov  [rdi], al
    inc  rdi
    mov  al, dl
    add  al, '0'               ; ones digit
    mov  [rdi], al
    inc  rdi
    mov  byte [rdi], 0
    add  rsp, 8
    pop  r12
    pop  rbx
    ret

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

%macro SHOW_FIXED 1
    lea  rdi, [rel numBuf]
    mov  rax, %1
    call fixedToStr
    lea  rcx, [rel fmtStr]
    mov  edx, %1
    lea  r8, [rel numBuf]
    xor  eax, eax
    call printf
%endmacro

global asmMain
asmMain:
    push rbp
    mov  rbp, rsp
    sub  rsp, 32

    SHOW_FIXED 12345
    SHOW_FIXED 100

    leave
    ret