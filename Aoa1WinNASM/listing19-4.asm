; Listing 19-4
;
; Population count of a cset (the number of members in the set), done
; three ways:
;
;   bit-loop   one BT per bit of the 256-bit set
;   swar-64    the classic shift/mask/add sequence on each of the four
;              qwords, with a multiply that sums the four byte counts
;   popcnt     the POPCNT instruction, used only when CPUID leaf 1
;              reports it (ECX bit 23)
;
; The sets are empty, alphanumeric (62 characters) and full (256 bits).
; Every version is compared against the expected count; the program
; prints one line per version and set with OK or FAIL.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 19-4", 0
fmtLine   db "%-6s %-10s count=%llu (expected %llu)  %s", nl, 0
noPopStr  db "CPU does not support POPCNT; skipping that version", nl, 0
okStr     db "OK", 0
failStr   db "FAIL", 0
emptyName db "empty", 0
alnumName db "alnum", 0
fullName  db "full", 0
bitName   db "bit-loop", 0
swarName  db "swar-64", 0
instrName db "popcnt", 0

; SWAR constants, read as memory operands so the assembler does not
; have to encode 64-bit immediates.

m5555 dq 05555555555555555h
m3333 dq 03333333333333333h
m0f0f dq 00f0f0f0f0f0f0f0fh
m0101 dq 00101010101010101h

section .data
align 16
emptyCset times 32 db 0
align 16
alnumCset times 32 db 0
align 16
fullCset  times 32 db 0

section .text
extern printf

; l194_add: RCX = cset, EDX = character code.

l194_add:
    bts qword [rcx], rdx
    ret

; l194_popBit: RCX = cset.  RAX = member count, one BT per bit.

l194_popBit:
    xor eax, eax
    xor edx, edx
.bitLoop:
    bt qword [rcx], rdx
    jnc .bitSkip
    inc rax
.bitSkip:
    inc rdx
    cmp rdx, 256
    jb .bitLoop
    ret

; l194_swar64: RAX = value.  RAX = number of set bits.

l194_swar64:
    mov rdx, rax
    shr rdx, 1
    mov rcx, [rel m5555]
    and rdx, rcx
    sub rax, rdx                    ; pairs: 2-bit sums
    mov rdx, rax
    mov rcx, [rel m3333]
    and rax, rcx
    shr rdx, 2
    and rdx, rcx
    add rax, rdx                    ; nibbles: 4-bit sums
    mov rdx, rax
    shr rdx, 4
    add rax, rdx
    mov rcx, [rel m0f0f]
    and rax, rcx                    ; bytes: 8-bit sums
    mov rdx, [rel m0101]
    imul rax, rdx                   ; total into the top byte
    shr rax, 56
    ret

; l194_popSWAR: RCX = cset.  RAX = member count using the SWAR routine
; on each of the four qwords.

l194_popSWAR:
    push rbx
    sub rsp, 48
    mov rbx, rcx

    mov rax, [rbx]
    call l194_swar64
    mov [rsp+32], rax

    mov rax, [rbx+8]
    call l194_swar64
    add [rsp+32], rax

    mov rax, [rbx+16]
    call l194_swar64
    add [rsp+32], rax

    mov rax, [rbx+24]
    call l194_swar64
    add rax, [rsp+32]

    add rsp, 48
    pop rbx
    ret

; l194_popInstr: RCX = cset.  RAX = member count using POPCNT.

l194_popInstr:
    popcnt rax, qword [rcx]
    popcnt rdx, qword [rcx+8]
    add rax, rdx
    popcnt rdx, qword [rcx+16]
    add rax, rdx
    popcnt rdx, qword [rcx+24]
    add rax, rdx
    ret

; l194_show: print one result line.
;
;   RCX = set name, RDX = method name, R8D = count, R9D = expected

l194_show:
    sub rsp, 56
    mov r10, rcx
    mov r11, rdx
    mov edx, r8d
    mov r8d, r9d
    lea rax, [rel failStr]
    cmp edx, r8d
    jne .show1
    lea rax, [rel okStr]
.show1:
    mov [rsp+32], r8
    mov [rsp+40], rax
    mov r9d, edx
    mov r8, r11
    mov rdx, r10
    lea rcx, [rel fmtLine]
    xor eax, eax
    call printf
    add rsp, 56
    ret

; l194_runSet: run every counting version on one set.
;
;   RCX = set, RDX = set name, R8D = expected count,
;   R9D = nonzero when POPCNT is available

l194_runSet:
    push rbx
    push r12
    push r13
    push r14
    sub rsp, 40

    mov rbx, rcx                    ; set
    mov r12, rdx                    ; set name
    mov r13d, r8d                   ; expected count
    mov r14d, r9d                   ; POPCNT available

    mov rcx, rbx
    call l194_popBit
    mov rcx, r12
    lea rdx, [rel bitName]
    mov r8d, eax
    mov r9d, r13d
    call l194_show

    mov rcx, rbx
    call l194_popSWAR
    mov rcx, r12
    lea rdx, [rel swarName]
    mov r8d, eax
    mov r9d, r13d
    call l194_show

    test r14d, r14d
    jz .run1
    mov rcx, rbx
    call l194_popInstr
    mov rcx, r12
    lea rdx, [rel instrName]
    mov r8d, eax
    mov r9d, r13d
    call l194_show
.run1:
    add rsp, 40
    pop r14
    pop r13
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
    push rbx                        ; CPUID clobbers RBX
    sub rsp, 56

; Does this CPU have POPCNT?  Leaf 1, ECX bit 23.

    mov eax, 1
    xor ecx, ecx
    cpuid
    mov eax, ecx
    and eax, 000800000h
    mov [rbp-16], eax

    cmp dword [rbp-16], 0
    jne .havePop
    lea rcx, [rel noPopStr]
    xor eax, eax
    call printf
.havePop:

; Build the alphanumeric set: '0'-'9', 'A'-'Z', 'a'-'z' (62 members).

    mov dword [rbp-24], 030h        ; '0'
.digitLoop:
    cmp dword [rbp-24], 03ah        ; one past '9'
    jge .digitDone
    lea rcx, [rel alnumCset]
    mov edx, [rbp-24]
    call l194_add
    inc dword [rbp-24]
    jmp .digitLoop
.digitDone:

    mov dword [rbp-24], 041h        ; 'A'
.upperLoop:
    cmp dword [rbp-24], 05bh        ; one past 'Z'
    jge .upperDone
    lea rcx, [rel alnumCset]
    mov edx, [rbp-24]
    call l194_add
    inc dword [rbp-24]
    jmp .upperLoop
.upperDone:

    mov dword [rbp-24], 061h        ; 'a'
.lowerLoop:
    cmp dword [rbp-24], 07bh        ; one past 'z'
    jge .lowerDone
    lea rcx, [rel alnumCset]
    mov edx, [rbp-24]
    call l194_add
    inc dword [rbp-24]
    jmp .lowerLoop
.lowerDone:

; Build the full set: all 256 bit positions.

    mov dword [rbp-24], 0
.fullLoop:
    cmp dword [rbp-24], 256
    jge .fullDone
    lea rcx, [rel fullCset]
    mov edx, [rbp-24]
    call l194_add
    inc dword [rbp-24]
    jmp .fullLoop
.fullDone:

; Run all the counting versions on each set.

    lea rcx, [rel emptyCset]
    lea rdx, [rel emptyName]
    mov r8d, 0
    mov r9d, [rbp-16]
    call l194_runSet

    lea rcx, [rel alnumCset]
    lea rdx, [rel alnumName]
    mov r8d, 62
    mov r9d, [rbp-16]
    call l194_runSet

    lea rcx, [rel fullCset]
    lea rdx, [rel fullName]
    mov r8d, 256
    mov r9d, [rbp-16]
    call l194_runSet

    add rsp, 56
    pop rbx
    leave
    ret