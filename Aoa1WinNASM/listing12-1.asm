; Listing 12-1
;
; Insert bit strings into a register (mergeBits from the book).
; The mask is computed as ((1 << len) - 1) << start instead of using
; the book's 65-entry MaskByLen table.

default rel
bits 64

nl equ 10

section .rodata
titleStr db "Listing 12-1", 0
fmtLine  db "merge(value=%x, into=%x, start=%d, len=%d) = %x", nl, 0

section .data
value2Merge dq 12h, 1eh, 5555h, 1200h, 120h
intoArr     dq 0ffffffffh, 0, 12345678h, 11111111h, 0f0f0f0fh
startPosn   db 7, 4, 4, 12, 18
lenBits     db 5, 9, 16, 16, 12

section .text
extern printf

; merge_bits( RCX=value, RDX=mergeInto, R8=start, R9=len ) -> RAX
; Only volatile registers are touched.
merge_bits:
    mov  r10, rcx              ; value
    mov  r11, rdx              ; merge into
    mov  ecx, r9d
    mov  rax, 1
    shl  rax, cl               ; 1 << len
    dec  rax                   ; len one-bits
    mov  ecx, r8d
    shl  rax, cl               ; move into position
    not  rax                   ; clear mask
    and  r11, rax
    mov  rax, r10
    mov  ecx, r8d
    shl  rax, cl
    or   rax, r11
    ret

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
    sub  rsp, 64

    mov  ebx, 4                ; index i = 4 .. 0
.loop:
    lea  r10, [rel value2Merge]
    mov  rcx, [r10+rbx*8]
    mov  [rbp-8], rcx
    lea  r10, [rel intoArr]
    mov  rdx, [r10+rbx*8]
    mov  [rbp-16], rdx
    lea  r10, [rel startPosn]
    movzx r8d, byte [r10+rbx]
    lea  r10, [rel lenBits]
    movzx r9d, byte [r10+rbx]

    call merge_bits

    mov  [rsp+32], r9          ; len is printf argument #4
    mov  [rsp+40], rax         ; result is printf argument #5
    mov  r9, r8                ; start
    mov  r8, [rbp-16]          ; into
    mov  rdx, [rbp-8]          ; value
    lea  rcx, [rel fmtLine]
    xor  eax, eax
    call printf

    dec  ebx
    jns  .loop

    add  rsp, 64
    pop  rsi
    pop  rbx
    pop  rbp
    ret