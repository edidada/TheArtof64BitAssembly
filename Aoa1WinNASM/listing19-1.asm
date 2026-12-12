; Listing 19-1
;
; BT membership tests against a 256-bit (32-byte) character set.
;
; A cset is a bitmap indexed by the character code: bit N belongs to byte
; N/8, bit N%8.  BT with a memory operand and a register bit offset tests
; bit N directly, so the four qwords behave as one 256-bit string.

default rel
bits 64

section .rodata
titleStr db "Listing 19-1", 0
fmtTest  db "'%c' in set {a,e,i,o,u}: %d", 10, 0

section .data
align 16
vowels   times 32 db 0

section .text
extern printf

; addChar: RDI = cset, RCX = character code (0..255).
addChar:
    bts qword [rdi], rcx
    ret

; hasChar: RDI = cset, RCX = character code.  EAX = 1/0.
hasChar:
    bt qword [rdi], rcx
    setc al
    movzx eax, al
    ret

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

; Build the set {a,e,i,o,u} with BTS.

    lea rdi, [rel vowels]
    mov ecx, 'a'
    call addChar
    mov ecx, 'e'
    call addChar
    mov ecx, 'i'
    call addChar
    mov ecx, 'o'
    call addChar
    mov ecx, 'u'
    call addChar

; Test 'e' (member).

    lea rdi, [rel vowels]
    mov ecx, 'e'
    call hasChar
    lea rcx, [rel fmtTest]
    mov edx, 'e'
    mov r8d, eax
    xor eax, eax
    call printf

; Test 'x' (not a member).

    lea rdi, [rel vowels]
    mov ecx, 'x'
    call hasChar
    lea rcx, [rel fmtTest]
    mov edx, 'x'
    mov r8d, eax
    xor eax, eax
    call printf

; Test 'u' (member, high end of the set).

    lea rdi, [rel vowels]
    mov ecx, 'u'
    call hasChar
    lea rcx, [rel fmtTest]
    mov edx, 'u'
    mov r8d, eax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret