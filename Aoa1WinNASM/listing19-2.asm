; Listing 19-2
;
; Adding characters to a cset: BTS versus a plain OR.
;
; BTS with a register bit offset adds a character in one instruction.  The
; OR form computes the byte index (code/8) and the bit mask (1 << code%8)
; by hand and ORs it into the byte.

default rel
bits 64

section .rodata
titleStr db "Listing 19-2", 0
fmtSet   db "set = '%s', members=%llu", 10, 0

section .data
align 16
cset     times 32 db 0
outStr   times 40 db 0

section .text
extern printf

; addCharBTS: RDI = cset, RCX = character code.
addCharBTS:
    bts qword [rdi], rcx
    ret

; addCharOR: RDI = cset, RCX = character code.
addCharOR:
    mov eax, ecx
    and ecx, 7
    shr eax, 3                      ; byte index = code / 8
    mov edx, 1
    shl edx, cl                     ; mask = 1 << (code % 8)
    or byte [rdi+rax], dl
    ret

; popcnt64: RAX = value -> RAX = number of 1 bits (SWAR, no POPCNT).
popcnt64:
    mov rdx, rax
    shr rdx, 1
    mov rcx, 05555555555555555h
    and rdx, rcx
    sub rax, rdx
    mov rdx, rax
    mov rcx, 03333333333333333h
    and rax, rcx
    shr rdx, 2
    and rdx, rcx
    add rax, rdx
    mov rdx, rax
    shr rdx, 4
    add rax, rdx
    mov rcx, 00f0f0f0f0f0f0f0fh
    and rax, rcx
    mov rdx, 00101010101010101h
    imul rax, rdx
    shr rax, 56
    ret

; countSet: RDI = cset -> RAX = member count.
countSet:
    push rbx
    push r12
    sub rsp, 40
    mov rbx, rdi
    xor r12, r12
    mov rax, [rbx]
    call popcnt64
    add r12, rax
    mov rax, [rbx+8]
    call popcnt64
    add r12, rax
    mov rax, [rbx+16]
    call popcnt64
    add r12, rax
    mov rax, [rbx+24]
    call popcnt64
    add r12, rax
    mov rax, r12
    add rsp, 40
    pop r12
    pop rbx
    ret

; toString: RDI = cset, RSI = destination buffer.  RAX = character count.
toString:
    push rbx
    push r12
    mov rbx, rdi
    mov r12, rsi
    xor rcx, rcx                    ; character code
    xor rdx, rdx                    ; output index
.lp:
    cmp rcx, 256
    jae .done
    bt qword [rbx], rcx
    jnc .skip
    mov [r12+rdx], cl
    inc rdx
.skip:
    inc rcx
    jmp .lp
.done:
    mov byte [r12+rdx], 0
    mov rax, rdx
    pop r12
    pop rbx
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

; a, b, c with BTS.

    lea rdi, [rel cset]
    mov ecx, 'a'
    call addCharBTS
    mov ecx, 'b'
    call addCharBTS
    mov ecx, 'c'
    call addCharBTS

; x, y, z with the OR form.

    lea rdi, [rel cset]
    mov ecx, 'x'
    call addCharOR
    mov ecx, 'y'
    call addCharOR
    mov ecx, 'z'
    call addCharOR

    lea rdi, [rel cset]
    call countSet
    mov r12, rax

    lea rdi, [rel cset]
    lea rsi, [rel outStr]
    call toString

    lea rcx, [rel fmtSet]
    lea rdx, [rel outStr]
    mov r8, r12
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret