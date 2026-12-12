; Listing 19-3
;
; Removing characters from a cset: BTR versus AND with an inverted mask.
;
; Two identical sets are built at run time with BTS.  The same four
; characters are then removed from each set, one set with BTR and the
; other with the hand-written "shift, NOT, AND" sequence.  The program
; prints the member counts before and after the deletions, compares the
; resulting bitmaps, and checks that the deleted characters are gone
; while the remaining characters are still members.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 19-3", 0
fmtBefore db "before delete: btr=%llu and=%llu (expected %llu)  %s", nl, 0
fmtAfter  db "after delete:  btr=%llu and=%llu (expected %llu), bitmaps same=%d  %s", nl, 0
fmtCheck  db "deleted still present=%d (want 0), kept present=%d (want %llu)  %s", nl, 0
okStr     db "OK", 0
failStr   db "FAIL", 0

; Sixteen members, then four of them removed; twelve remain.

keepChar  db "abcdefghijklmnop", 0
delChar   db "cflp", 0

keepCnt  equ 16
delCnt   equ 4
finalCnt equ 12

section .data
align 16
csetBTR   times 32 db 0
align 16
csetAND   times 32 db 0

section .text
extern printf

; l193_add: RCX = cset, EDX = character code.

l193_add:
    bts qword [rcx], rdx
    ret

; l193_delBTR: remove a character with BTR.
;
;   RCX = cset, EDX = character code

l193_delBTR:
    btr qword [rcx], rdx
    ret

; l193_delAND: remove the same character with AND and an inverted mask.

l193_delAND:
    mov r9, rcx
    mov eax, edx
    shr eax, 3                      ; byte index = code / 8
    mov ecx, edx
    and ecx, 7
    mov edx, 1
    shl edx, cl                     ; mask = 1 << (code % 8)
    not edx
    and byte [r9+rax], dl
    ret

; l193_has: RCX = cset, EDX = character code.  EAX = 1/0.

l193_has:
    bt qword [rcx], rdx
    setc al
    movzx eax, al
    ret

; l193_count: RCX = cset.  RAX = number of members.

l193_count:
    xor eax, eax
    xor edx, edx
.cntLoop:
    bt qword [rcx], rdx
    jnc .cntSkip
    inc rax
.cntSkip:
    inc rdx
    cmp rdx, 256
    jb .cntLoop
    ret

; l193_same: compare two 32-byte sets.
;
;   RCX = first set, RDX = second set.  EAX = 1 when all bytes match.

l193_same:
    mov rax, [rcx]
    cmp rax, [rdx]
    jne .diff
    mov rax, [rcx+8]
    cmp rax, [rdx+8]
    jne .diff
    mov rax, [rcx+16]
    cmp rax, [rdx+16]
    jne .diff
    mov rax, [rcx+24]
    cmp rax, [rdx+24]
    jne .diff
    mov eax, 1
    ret
.diff:
    xor eax, eax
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
    sub rsp, 96                    ; locals and the outgoing argument area

; Build the same sixteen-character set twice.

    mov dword [rbp-8], 0
.build:
    movsxd rax, dword [rbp-8]
    lea r10, [rel keepChar]
    movzx edx, byte [r10+rax]
    mov [rbp-12], edx

    lea rcx, [rel csetBTR]
    call l193_add

    lea rcx, [rel csetAND]
    mov edx, [rbp-12]
    call l193_add

    inc dword [rbp-8]
    cmp dword [rbp-8], keepCnt
    jl .build

; Count the members before deleting anything.

    lea rcx, [rel csetBTR]
    call l193_count
    mov [rbp-16], rax

    lea rcx, [rel csetAND]
    call l193_count
    mov [rbp-24], rax

    lea rax, [rel failStr]
    cmp qword [rbp-16], keepCnt
    jne .before1
    cmp qword [rbp-24], keepCnt
    jne .before1
    lea rax, [rel okStr]
.before1:
    mov [rsp+32], rax
    lea rcx, [rel fmtBefore]
    mov rdx, [rbp-16]
    mov r8, [rbp-24]
    mov r9d, keepCnt
    xor eax, eax
    call printf

; Delete c, f, l and p from both sets, one method per set.

    mov dword [rbp-8], 0
.delete:
    movsxd rax, dword [rbp-8]
    lea r10, [rel delChar]
    movzx edx, byte [r10+rax]
    mov [rbp-12], edx

    lea rcx, [rel csetBTR]
    call l193_delBTR

    lea rcx, [rel csetAND]
    mov edx, [rbp-12]
    call l193_delAND

    inc dword [rbp-8]
    cmp dword [rbp-8], delCnt
    jl .delete

; Count again and compare the two bitmaps.

    lea rcx, [rel csetBTR]
    call l193_count
    mov [rbp-16], rax

    lea rcx, [rel csetAND]
    call l193_count
    mov [rbp-24], rax

    lea rcx, [rel csetBTR]
    lea rdx, [rel csetAND]
    call l193_same
    mov [rbp-32], eax

    lea rax, [rel failStr]
    cmp qword [rbp-16], finalCnt
    jne .after1
    cmp qword [rbp-24], finalCnt
    jne .after1
    cmp dword [rbp-32], 0
    je .after1
    lea rax, [rel okStr]
.after1:
    mov edx, [rbp-32]
    mov [rsp+32], rdx
    mov [rsp+40], rax
    lea rcx, [rel fmtAfter]
    mov rdx, [rbp-16]
    mov r8, [rbp-24]
    mov r9d, finalCnt
    xor eax, eax
    call printf

; Verify membership directly: the four deleted characters must be gone
; from both sets, and the twelve remaining characters must still be
; present.

    mov dword [rbp-40], 0           ; deleted characters found
    mov dword [rbp-8], 0
.dChk:
    movsxd rax, dword [rbp-8]
    lea r10, [rel delChar]
    movzx edx, byte [r10+rax]
    mov [rbp-12], edx

    lea rcx, [rel csetBTR]
    call l193_has
    add dword [rbp-40], eax

    lea rcx, [rel csetAND]
    mov edx, [rbp-12]
    call l193_has
    add dword [rbp-40], eax

    inc dword [rbp-8]
    cmp dword [rbp-8], delCnt
    jl .dChk

    mov dword [rbp-48], 0           ; kept characters found
    mov dword [rbp-8], 0
.kChk:
    movsxd rax, dword [rbp-8]
    lea r10, [rel keepChar]
    movzx edx, byte [r10+rax]
    mov [rbp-12], edx

    lea rcx, [rel csetBTR]
    call l193_has
    add dword [rbp-48], eax

    lea rcx, [rel csetAND]
    mov edx, [rbp-12]
    call l193_has
    add dword [rbp-48], eax

    inc dword [rbp-8]
    cmp dword [rbp-8], keepCnt
    jl .kChk

; Each kept character is tested against both sets, so a correct run
; reports 24 hits; the deleted characters must report none.

    lea rax, [rel failStr]
    cmp dword [rbp-40], 0
    jne .check1
    cmp dword [rbp-48], keepCnt*2
    jne .check1
    lea rax, [rel okStr]
.check1:
    mov [rsp+32], rax
    lea rcx, [rel fmtCheck]
    mov edx, [rbp-40]
    mov r8d, [rbp-48]
    mov r9d, keepCnt*2
    xor eax, eax
    call printf

    leave
    ret