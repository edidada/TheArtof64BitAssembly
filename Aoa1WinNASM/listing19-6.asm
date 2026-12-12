; Listing 19-6
;
; csetToRange: compress a 256-bit character set (cset) into the range
; notation the book uses, for example "0-9A-Za-z".  A cset is a 32-byte
; bitmap: bit N (0..255) belongs to character code N.  The scan walks one
; 16-byte block of the bitmap (128 characters) at a time with BT and
; closes a range whenever a gap appears, so a range may cross a 64-bit
; boundary.  A hyphen is inserted between the two ends for readability;
; listing 19-7 keeps the bare (first,last) byte pairs that pcmpistri
; expects.
;
; l196_csetToRange: RCX = destination string, RDX = cset.
; Returns RAX = number of characters stored in the destination.
;
; The empty set, the numeric set, the alphabetic set and the
; alphanumeric set are each printed on their own line.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 19-6", 0
fmtRange  db "%-14s '%s' (len=%d)", nl, 0
nameEmpty db "empty", 0
nameDigit db "numerics", 0
nameAlpha db "alphabetics", 0
nameAlnum db "alphanumerics", 0

section .data
align 16
emptySet  times 32 db 0
align 16
numerics  times 32 db 0
align 16
alphaSet  times 32 db 0
align 16
alnumSet  times 32 db 0

align 16
result    times 512 db 0

section .text
extern printf

; l196_addRange: mark every character in the inclusive range first..last.
;
;   RCX = cset, EDX = first character code, R8D = last character code.

l196_addRange:
    mov eax, edx
.addLoop:
    bts qword [rcx], rax
    inc eax
    cmp eax, r8d
    jbe .addLoop
    ret

; l196_putRange: append one range ("first-last") or one single character
; when first and last are equal.
;
;   RCX = destination, RDX = current index, R8D = first, R9D = last
; Returns the updated index in RAX.

l196_putRange:
    mov rax, rdx
    mov [rcx+rax], r8b
    inc rax
    cmp r8d, r9d
    je .put1
    mov byte [rcx+rax], 02dh        ; '-'
    inc rax
    mov [rcx+rax], r9b
    inc rax
.put1:
    ret

; l196_csetToRange: convert a cset to range notation.
;
;   RCX = destination string, RDX = cset, returns the length in RAX.

l196_csetToRange:
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 32

    mov r12, rcx                    ; destination
    mov r13, rdx                    ; cset
    xor r14, r14                    ; output index
    mov r15, -1                     ; start of the open range
    xor ebx, ebx                    ; first character of the 16-byte block

.block:
    xor r10d, r10d                  ; character within the block
.char:
    lea r11, [rbx+r10]              ; character code
    bt qword [r13], r11
    jnc .gap
    cmp r15, -1
    jne .next
    mov r15, r11                    ; open a new range
    jmp .next
.gap:
    cmp r15, -1
    je .next
    lea r9, [r11-1]                 ; last character of the run
    mov rcx, r12
    mov rdx, r14
    mov r8d, r15d
    call l196_putRange
    mov r14, rax
    mov r15, -1
.next:
    inc r10
    cmp r10, 128
    jb .char
    add rbx, 128
    cmp rbx, 256
    jb .block

; Close a range that runs through character 255.

    cmp r15, -1
    je .finish
    mov r9d, 255
    mov rcx, r12
    mov rdx, r14
    mov r8d, r15d
    call l196_putRange
    mov r14, rax
.finish:
    mov byte [r12+r14], 0
    mov rax, r14

    add rsp, 32
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    ret

; l196_show: convert one set and print the result.
;
;   RCX = set name, RDX = cset.

l196_show:
    push rbx
    push r12
    sub rsp, 40

    mov rbx, rcx
    mov r12, rdx
    lea rcx, [rel result]
    mov rdx, r12
    call l196_csetToRange
    mov r9d, eax

    lea rcx, [rel fmtRange]
    mov rdx, rbx
    lea r8, [rel result]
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

; Build the numeric set, 0-9:

    lea rcx, [rel numerics]
    mov edx, 030h
    mov r8d, 039h
    call l196_addRange

; Build the alphabetic set, A-Z and a-z:

    lea rcx, [rel alphaSet]
    mov edx, 041h
    mov r8d, 05ah
    call l196_addRange

    lea rcx, [rel alphaSet]
    mov edx, 061h
    mov r8d, 07ah
    call l196_addRange

; Build the alphanumeric set, 0-9, A-Z and a-z:

    lea rcx, [rel alnumSet]
    mov edx, 030h
    mov r8d, 039h
    call l196_addRange

    lea rcx, [rel alnumSet]
    mov edx, 041h
    mov r8d, 05ah
    call l196_addRange

    lea rcx, [rel alnumSet]
    mov edx, 061h
    mov r8d, 07ah
    call l196_addRange

; Print one line per set.  The empty set has no bits set:

    lea rcx, [rel nameEmpty]
    lea rdx, [rel emptySet]
    call l196_show

    lea rcx, [rel nameDigit]
    lea rdx, [rel numerics]
    call l196_show

    lea rcx, [rel nameAlpha]
    lea rdx, [rel alphaSet]
    call l196_show

    lea rcx, [rel nameAlnum]
    lea rdx, [rel alnumSet]
    call l196_show

    leave
    ret