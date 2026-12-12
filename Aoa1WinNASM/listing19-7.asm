; Listing 19-7
;
; csetToPCset: convert a 256-bit character set (cset) into the
; parameterized character set (pcset) that the SSE4.2 string instructions
; understand.
;
; A pcset holds two 16-byte strings:
;
;   anyStr    up to 16 individual characters, one byte each
;   rangeStr  up to 8 ranges, each range a (first, last) byte pair
;
; The layout used here is:
;
;   +0   anyStr[16]
;   +16  rangeStr[16]
;   +32  anyLen   (dword)
;   +36  rangeLen (dword, in bytes)
;   +40  chars    (dword, characters represented by the set)
;
; Every run of set characters becomes one (first, last) pair in rangeStr,
; so a one-character run becomes a degenerate range with first == last,
; exactly as the book's csetToRange emits it.  When rangeStr is already
; full (8 ranges), a one-character run is placed in anyStr instead.  A
; longer run that does not fit is still counted in "chars" but cannot be
; described.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 19-7", 0
fmtAny    db "%-10s anyStr='%.*s' (%d)", nl, 0
fmtRanges db "%-10s ranges='%s' (%d ranges) chars=%d", nl, 0
nameEvery db "ACEGIKMO", 0
namePlus  db "ACEGIKMOQ", 0
nameAlnum db "alnum", 0

section .data
align 16
csetEvery times 32 db 0
align 16
csetPlus  times 32 db 0
align 16
csetAlnum times 32 db 0

align 16
pcEvery   times 48 db 0
align 16
pcPlus    times 48 db 0
align 16
pcAlnum   times 48 db 0

align 16
rangeDesc times 128 db 0

section .text
extern printf

; l197_addRange: mark every character in the inclusive range first..last.
;
;   RCX = cset, EDX = first character code, R8D = last character code.

l197_addRange:
    mov eax, edx
.rangeLoop:
    bts qword [rcx], rax
    inc eax
    cmp eax, r8d
    jbe .rangeLoop
    ret

; l197_addStep: mark first, first+step, ... up to and including last.
;
;   RCX = cset, EDX = first, R8D = last, R9D = step.

l197_addStep:
    mov eax, edx
.stepLoop:
    bts qword [rcx], rax
    add eax, r9d
    cmp eax, r8d
    jbe .stepLoop
    ret

; l197_csetToPCset: build the parameterized set.
;
;   RCX = pcset, RDX = cset.

l197_csetToPCset:
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov r12, rcx                    ; pcset
    mov r13, rdx                    ; cset

; Clear all 48 bytes of the pcset:

    xor eax, eax
    mov [r12], rax
    mov [r12+8], rax
    mov [r12+16], rax
    mov [r12+24], rax
    mov [r12+32], rax
    mov [r12+40], rax

    xor ebx, ebx                    ; current character
.scan:
    cmp rbx, 256
    jae .scanDone
    bt qword [r13], rbx
    jnc .scanSkip

; Found the start of a run.  Advance until the run ends:

    mov r14, rbx                    ; first character of the run
    mov r15, rbx
.extend:
    inc r15
    cmp r15, 256
    jae .runEnd
    bt qword [r13], r15
    jc .extend
.runEnd:
    dec r15                         ; last character of the run

; Count the characters in the run:

    mov rax, r15
    sub rax, r14
    inc rax
    add [r12+40], eax

; Prefer a range pair whenever rangeStr still has room:

    mov ecx, [r12+36]
    cmp ecx, 16
    jae .rangeFull
    mov byte [r12+16+rcx], r14b
    inc ecx
    mov byte [r12+16+rcx], r15b
    inc ecx
    mov [r12+36], ecx
    jmp .advance

; rangeStr is full.  A one-character run can still go to anyStr:

.rangeFull:
    cmp r15, r14
    jne .advance
    mov ecx, [r12+32]
    cmp ecx, 16
    jae .advance
    mov byte [r12+rcx], r14b
    inc ecx
    mov [r12+32], ecx

.advance:
    lea rbx, [r15+1]
    jmp .scan
.scanSkip:
    inc rbx
    jmp .scan
.scanDone:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; l197_expand: write the rangeStr pairs as "X-Y X-Y ..." text.
;
;   RCX = pcset, RDX = destination.

l197_expand:
    xor eax, eax                    ; pair index
    xor r8d, r8d                    ; output index
    mov r9d, [rcx+36]
    shr r9d, 1                      ; number of pairs
.expandLoop:
    cmp eax, r9d
    jae .expandDone
    mov r10d, eax
    shl r10d, 1                     ; byte offset of the pair
    movzx r11d, byte [rcx+16+r10]
    mov [rdx+r8], r11b
    inc r8
    mov byte [rdx+r8], 02dh         ; '-'
    inc r8
    movzx r11d, byte [rcx+17+r10]
    mov [rdx+r8], r11b
    inc r8
    mov byte [rdx+r8], 020h         ; ' '
    inc r8
    inc eax
    jmp .expandLoop
.expandDone:
    mov byte [rdx+r8], 0
    test r8d, r8d
    jz .expandRet
    mov byte [rdx+r8-1], 0
.expandRet:
    ret

; l197_show: print the two pcset strings and the character count.
;
;   RCX = set name, RDX = pcset.

l197_show:
    push rbx
    push r12
    sub rsp, 40

    mov rbx, rcx
    mov r12, rdx

    mov rcx, r12
    lea rdx, [rel rangeDesc]
    call l197_expand

    lea rcx, [rel fmtAny]
    mov rdx, rbx
    mov r8d, [r12+32]
    mov r9, r12
    mov eax, [r12+32]
    mov [rsp+32], rax
    xor eax, eax
    call printf

    lea rcx, [rel fmtRanges]
    mov rdx, rbx
    lea r8, [rel rangeDesc]
    mov r9d, [r12+36]
    shr r9d, 1
    mov eax, [r12+40]
    mov [rsp+32], rax
    xor eax, eax
    call printf

    add rsp, 40
    pop r12
    pop rbx
    ret

; Return program title to C++ program:

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

; Here is the "asmMain" function.

global asmMain
asmMain:
    push rbp
    mov rbp, rsp
    sub rsp, 48

; "ACEGIKMO" has a character code spacing of two, so each character is a
; one-character run.  Eight degenerate ranges exactly fill rangeStr:

    lea rcx, [rel csetEvery]
    mov edx, 041h
    mov r8d, 04fh
    mov r9d, 2
    call l197_addStep

    lea rcx, [rel pcEvery]
    lea rdx, [rel csetEvery]
    call l197_csetToPCset

    lea rcx, [rel nameEvery]
    lea rdx, [rel pcEvery]
    call l197_show

; A ninth isolated character no longer fits in rangeStr, so it spills into
; anyStr:

    lea rcx, [rel csetPlus]
    mov edx, 041h
    mov r8d, 051h
    mov r9d, 2
    call l197_addStep

    lea rcx, [rel pcPlus]
    lea rdx, [rel csetPlus]
    call l197_csetToPCset

    lea rcx, [rel namePlus]
    lea rdx, [rel pcPlus]
    call l197_show

; The alphanumeric set consists of three real ranges, so rangeStr holds
; them and anyStr stays empty:

    lea rcx, [rel csetAlnum]
    mov edx, 030h
    mov r8d, 039h
    call l197_addRange

    lea rcx, [rel csetAlnum]
    mov edx, 041h
    mov r8d, 05ah
    call l197_addRange

    lea rcx, [rel csetAlnum]
    mov edx, 061h
    mov r8d, 07ah
    call l197_addRange

    lea rcx, [rel pcAlnum]
    lea rdx, [rel csetAlnum]
    call l197_csetToPCset

    lea rcx, [rel nameAlnum]
    lea rdx, [rel pcAlnum]
    call l197_show

    leave
    ret