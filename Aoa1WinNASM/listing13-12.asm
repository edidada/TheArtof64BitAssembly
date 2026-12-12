; Listing 13-12
;
; putInt macro: sign-extends an 8/16/32-bit register into EDX and
; prints it in decimal. Register names are classified at assembly
; time with %ifidn instead of the book's OPATTR/regSize machinery.

default rel
bits 64

nl equ 10

%macro putInt 1
  %ifidn %1, al
    movsx edx, al
  %elifidn %1, cx
    movsx edx, cx
  %elifidn %1, ebx
    mov  edx, ebx
  %elifidn %1, edx
    ; value is already in EDX
  %else
    %error putInt expects al, cx, ebx or edx
  %endif
    lea  rcx, [rel fmtInt]
    xor  eax, eax
    call printf
%endmacro

section .rodata
titleStr db "Listing 13-12", 0
fmtInt   db "%d", nl, 0
lbl1     db "Value 1:", 0
lbl2     db "Value 2:", 0
lbl3     db "Value 3:", 0
lbl4     db "Value 4:", 0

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
    push rbx
    push rsi
    sub  rsp, 32

    lea  rcx, [rel lbl1]
    xor  eax, eax
    call printf
    mov  al, 55
    putInt al

    lea  rcx, [rel lbl2]
    xor  eax, eax
    call printf
    mov  cx, 1234
    putInt cx

    lea  rcx, [rel lbl3]
    xor  eax, eax
    call printf
    mov  ebx, 12345678
    putInt ebx

    lea  rcx, [rel lbl4]
    xor  eax, eax
    call printf
    mov  edx, 1
    putInt edx

    add  rsp, 32
    pop  rsi
    pop  rbx
    pop  rbp
    ret