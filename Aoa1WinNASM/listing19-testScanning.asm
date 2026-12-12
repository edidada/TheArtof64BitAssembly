; Listing 19-testScanning
;
; skipCset and skipToCset on a 256-bit character set, in two versions:
;
;   scalar  BT against the cset bitmap for every character
;   table   256-byte byte table built from the cset, one lookup per byte
;
; skipCset skips characters that are members of the set and returns the
; offset of the first character that is not a member (like strspn).
; skipToCset skips characters that are not members and returns the offset
; of the first member (like strcspn).  Both return the string length when
; the scan reaches the terminating zero byte.
;
; A third, SSE4.2 pcmpistri version would only speed up the same search;
; it is demonstrated with fixed inputs in listing19-8, so this file keeps
; the two portable versions and reports OK/FAIL against the expected
; offsets.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 19-testScanning", 0
fmtLine   db "%-12s %-6s scalar=%2d table=%2d %s", nl, 0
okStr     db "OK", 0
failStr   db "FAIL", 0
nameCS1   db "skipCset", 0
nameCT1   db "skipToCset", 0
setName1  db "a-o", 0
setName5  db "A-Z", 0

section .data
align 16
cs1       times 32 db 0
align 16
cs5       times 32 db 0

align 16
text1     db "abcdefghijklmnoABC012_.", 0
text2     db "0123456789abcXYZ", 0
text3     db "abcdefghijklmno", 0

align 16
tbl1      times 256 db 0
align 16
tbl5      times 256 db 0

section .text
extern printf

; l19t_addRange: mark every character in the inclusive range first..last.
;
;   RCX = cset, EDX = first character code, R8D = last character code.

l19t_addRange:
    mov eax, edx
.rangeLoop:
    bts qword [rcx], rax
    inc eax
    cmp eax, r8d
    jbe .rangeLoop
    ret

; l19t_buildTable: clear the 256-byte table and set one byte for every
; member of the cset.
;
;   RCX = cset, RDX = table.

l19t_buildTable:
    xor eax, eax
.clearLoop:
    mov byte [rdx+rax], 0
    inc eax
    cmp eax, 256
    jb .clearLoop
    xor eax, eax
.markLoop:
    bt qword [rcx], rax
    jnc .markSkip
    mov byte [rdx+rax], 1
.markSkip:
    inc eax
    cmp eax, 256
    jb .markLoop
    ret

; l19t_skipCsetScalar: skip members of the set.
;
;   RCX = text, RDX = cset, returns the offset in RAX.

l19t_skipCsetScalar:
    xor eax, eax
.csLoop:
    movzx r8d, byte [rcx+rax]
    test r8b, r8b
    jz .csDone
    bt qword [rdx], r8
    jnc .csDone
    inc rax
    jmp .csLoop
.csDone:
    ret

; l19t_skipCsetTable: skip members of the set using the byte table.
;
;   RCX = text, RDX = table, returns the offset in RAX.

l19t_skipCsetTable:
    xor eax, eax
.ctLoop:
    movzx r8d, byte [rcx+rax]
    test r8b, r8b
    jz .ctDone
    cmp byte [rdx+r8], 0
    je .ctDone
    inc rax
    jmp .ctLoop
.ctDone:
    ret

; l19t_skipToCsetScalar: skip characters outside the set.
;
;   RCX = text, RDX = cset, returns the offset in RAX.

l19t_skipToCsetScalar:
    xor eax, eax
.tcLoop:
    movzx r8d, byte [rcx+rax]
    test r8b, r8b
    jz .tcDone
    bt qword [rdx], r8
    jc .tcDone
    inc rax
    jmp .tcLoop
.tcDone:
    ret

; l19t_skipToCsetTable: skip characters outside the set using the table.
;
;   RCX = text, RDX = table, returns the offset in RAX.

l19t_skipToCsetTable:
    xor eax, eax
.ttLoop:
    movzx r8d, byte [rcx+rax]
    test r8b, r8b
    jz .ttDone
    cmp byte [rdx+r8], 0
    jne .ttDone
    inc rax
    jmp .ttLoop
.ttDone:
    ret

; l19t_show: print both offsets and check them against the expected one.
;
;   RCX = test name, RDX = set name, R8D = scalar offset,
;   R9D = table offset, R10D = expected offset

l19t_show:
    sub rsp, 56
    mov r11d, r8d                   ; scalar
    mov eax, r9d                    ; table
    lea r9, [rel failStr]
    cmp r11d, r10d
    jne .show1
    cmp eax, r10d
    jne .show1
    lea r9, [rel okStr]
.show1:
    mov [rsp+40], r9
    mov [rsp+32], rax
    mov r9d, r11d
    mov r8, rdx
    mov rdx, rcx
    lea rcx, [rel fmtLine]
    xor eax, eax
    call printf
    add rsp, 56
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

; cs1 = a-o, cs5 = A-Z, and a byte table for each:

    lea rcx, [rel cs1]
    mov edx, 061h
    mov r8d, 06fh
    call l19t_addRange

    lea rcx, [rel cs5]
    mov edx, 041h
    mov r8d, 05ah
    call l19t_addRange

    lea rcx, [rel cs1]
    lea rdx, [rel tbl1]
    call l19t_buildTable

    lea rcx, [rel cs5]
    lea rdx, [rel tbl5]
    call l19t_buildTable

; "abcdefghijklmnoABC012_.": the a-o prefix ends at offset 15:

    lea rcx, [rel text1]
    lea rdx, [rel cs1]
    call l19t_skipCsetScalar
    mov [rbp-4], eax

    lea rcx, [rel text1]
    lea rdx, [rel tbl1]
    call l19t_skipCsetTable

    mov r9d, eax
    mov r8d, [rbp-4]
    lea rcx, [rel nameCS1]
    lea rdx, [rel setName1]
    mov r10d, 15
    call l19t_show

; "abcdefghijklmno": every character is a member, so the length, 15, is
; returned:

    lea rcx, [rel text3]
    lea rdx, [rel cs1]
    call l19t_skipCsetScalar
    mov [rbp-4], eax

    lea rcx, [rel text3]
    lea rdx, [rel tbl1]
    call l19t_skipCsetTable

    mov r9d, eax
    mov r8d, [rbp-4]
    lea rcx, [rel nameCS1]
    lea rdx, [rel setName1]
    mov r10d, 15
    call l19t_show

; The same string, skipping to the first uppercase character, also 15:

    lea rcx, [rel text1]
    lea rdx, [rel cs5]
    call l19t_skipToCsetScalar
    mov [rbp-4], eax

    lea rcx, [rel text1]
    lea rdx, [rel tbl5]
    call l19t_skipToCsetTable

    mov r9d, eax
    mov r8d, [rbp-4]
    lea rcx, [rel nameCT1]
    lea rdx, [rel setName5]
    mov r10d, 15
    call l19t_show

; "0123456789abcXYZ": the first uppercase character, 'X', is at offset 13:

    lea rcx, [rel text2]
    lea rdx, [rel cs5]
    call l19t_skipToCsetScalar
    mov [rbp-4], eax

    lea rcx, [rel text2]
    lea rdx, [rel tbl5]
    call l19t_skipToCsetTable

    mov r9d, eax
    mov r8d, [rbp-4]
    lea rcx, [rel nameCT1]
    lea rdx, [rel setName5]
    mov r10d, 13
    call l19t_show

; "abcdefghijklmno" has no uppercase character, so the length, 15, is
; returned:

    lea rcx, [rel text3]
    lea rdx, [rel cs5]
    call l19t_skipToCsetScalar
    mov [rbp-4], eax

    lea rcx, [rel text3]
    lea rdx, [rel tbl5]
    call l19t_skipToCsetTable

    mov r9d, eax
    mov r8d, [rbp-4]
    lea rcx, [rel nameCT1]
    lea rdx, [rel setName5]
    mov r10d, 15
    call l19t_show

    leave
    ret