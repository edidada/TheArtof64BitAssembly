; Listing 15-7
;
; Procedure-call demonstration: proc1 conditionally chains into proc2.
; proc1 prints its entry (and exit when it does not chain), proc2 prints
; its entry, so the printed lines show the call path for each case.
; The MASM version linked aoalib.lib; here everything is local text and
; only printf is used.

default rel
bits 64

section .rodata
titleStr db "Listing 15-7", 0
p1Enter  db "  entered proc1", 10, 0
p1Leave  db "  leaving proc1", 10, 0
p2Enter  db "  entered proc2", 10, 0
fmtCall0 db "asmMain -> proc1(flag=0) -> proc2", 10, 0
fmtCall1 db "asmMain -> proc1(flag=1)", 10, 0
fmtDone  db "Listing 15-7: call chain complete", 10, 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; proc2 - leaf procedure, just reports that it was reached.
proc2:
    push rbp
    mov rbp, rsp
    sub rsp, 32
    lea rcx, [rel p2Enter]
    xor eax, eax
    call printf
    leave
    ret

; proc1 - ecx = flag.  A zero flag chains to proc2; otherwise proc1
; reports its exit and returns to its caller.
proc1:
    push rbp
    mov rbp, rsp
    sub rsp, 48
    mov [rbp-8], ecx
    lea rcx, [rel p1Enter]
    xor eax, eax
    call printf
    cmp dword [rbp-8], 0
    je .toProc2
    lea rcx, [rel p1Leave]
    xor eax, eax
    call printf
    leave
    ret
.toProc2:
    call proc2
    leave
    ret

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 32

    lea rcx, [rel fmtCall0]
    xor eax, eax
    call printf
    mov ecx, 0
    call proc1

    lea rcx, [rel fmtCall1]
    xor eax, eax
    call printf
    mov ecx, 1
    call proc1

    lea rcx, [rel fmtDone]
    xor eax, eax
    call printf

    leave
    ret