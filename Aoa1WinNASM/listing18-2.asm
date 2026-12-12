; Listing 18-2
;
; String information bounded by begin/end pointers (the MASM strBgn/strEnd
; macros).  The character data may be split over several source lines; the
; length is computed by subtracting the end label from the begin label.

default rel
bits 64

section .rodata
titleStr db "Listing 18-2", 0
fmtLen   db "long string: %llu characters", 10, 0
fmtStr   db "%s", 10, 0
fmtSub   db "substring [15,35) via begin/end pointers: '%s'", 10, 0

longStr:
    db "This is a long", 10
    db "string split across", 10
    db "multiple source lines", 10, 0
longStrEnd:

longLen  equ longStrEnd - longStr - 1

section .data
align 8
subBuf   times 64 db 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    sub rsp, 48

    lea rcx, [rel fmtLen]
    mov rdx, longLen
    xor eax, eax
    call printf

    lea rcx, [rel fmtStr]
    lea rdx, [rel longStr]
    xor eax, eax
    call printf

; A begin/end pointer pair into the second line of the text.  The length
; is the difference of the two pointers, which is exactly what strBgn and
; strEnd compute at assembly time.

    lea rsi, [rel longStr+15]       ; begin pointer
    lea rdi, [rel longStr+35]       ; end pointer (one past last char)
    mov rcx, rdi
    sub rcx, rsi                    ; rcx = 20 characters

    lea rbx, [rel subBuf]
    xor rax, rax
copyLp:
    cmp rax, rcx
    jae copyDone
    mov dl, [rsi+rax]
    mov [rbx+rax], dl
    inc rax
    jmp copyLp
copyDone:
    mov byte [rbx+rax], 0

    lea rcx, [rel fmtSub]
    mov rdx, rbx
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret