; Listing 18-3
;
; stringAlloc / stringFree.
;
; The book allocates from the C heap with malloc/free.  This port may only
; call printf, so allocation is simplified to a bump allocator over a fixed
; 4 KB static pool.  stringFree clears the descriptor and counts the
; release; the pool block is not recycled (noted simplification).  The
; allocation and release counters, which are the point of the listing, are
; still maintained and printed.

default rel
bits 64

POOL_SIZE equ 4096

section .rodata
titleStr  db "Listing 18-3", 0
fmtCounts db "allocs=%llu, frees=%llu, text='%s', maxLen=%llu, len=%llu", 10, 0
helloMsg  db "hello", 0

section .data
align 16
pool      times POOL_SIZE db 0
poolEnd:
poolCur   dq pool
allocCnt  dq 0
freeCnt   dq 0
str1      dq 0, 0, 0
str2      dq 0, 0, 0
str3      dq 0, 0, 0

section .text
extern printf

; stringAlloc: RDI = descriptor, RCX = maxLen.  Returns RAX = 1 on success,
; 0 when the static pool is exhausted.

stringAlloc:
    push rbx
    push rsi
    mov rbx, [rel poolCur]
    add rbx, 15
    and rbx, -16                    ; 16-byte aligned character data
    mov rsi, rbx
    add rsi, rcx
    inc rsi                         ; plus the zero-terminating byte
    lea rax, [rel poolEnd]
    cmp rsi, rax
    ja .fail
    mov [rel poolCur], rsi
    mov [rdi], rcx                  ; maxLen
    mov qword [rdi+8], 0            ; len = 0
    mov [rdi+16], rbx               ; dataPtr
    mov byte [rbx], 0
    inc qword [rel allocCnt]
    mov eax, 1
    pop rsi
    pop rbx
    ret
.fail:
    xor eax, eax
    pop rsi
    pop rbx
    ret

; stringFree: RDI = descriptor.  Quietly returns if the descriptor is not
; currently allocated.

stringFree:
    mov rax, [rdi+16]
    test rax, rax
    jz .done
    mov qword [rdi+16], 0
    mov qword [rdi+8], 0
    inc qword [rel freeCnt]
.done:
    ret

; storeHello: RDI = descriptor.  Copies "hello" into the allocated buffer.

storeHello:
    push rsi
    mov rdx, [rdi+16]
    lea rsi, [rel helloMsg]
    xor ecx, ecx
.lp:
    mov al, [rsi+rcx]
    mov [rdx+rcx], al
    test al, al
    jz .done
    inc rcx
    jmp .lp
.done:
    mov [rdi+8], rcx
    pop rsi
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

; Allocate one 64-character string, fill it, and print the counters.

    lea rdi, [rel str1]
    mov ecx, 64
    call stringAlloc
    lea rdi, [rel str1]
    call storeHello

    lea rcx, [rel fmtCounts]
    mov rdx, [rel allocCnt]
    mov r8, [rel freeCnt]
    mov r9, [rel str1+16]
    mov rax, [rel str1]
    mov [rsp+32], rax
    mov rax, [rel str1+8]
    mov [rsp+40], rax
    xor eax, eax
    call printf

; Release it.

    lea rdi, [rel str1]
    call stringFree

    lea rcx, [rel fmtCounts]
    mov rdx, [rel allocCnt]
    mov r8, [rel freeCnt]
    lea r9, [rel noText]
    mov rax, [rel str1]
    mov [rsp+32], rax
    mov rax, [rel str1+8]
    mov [rsp+40], rax
    xor eax, eax
    call printf

; Allocate two more strings, then release both, so the counters reach 3/3.

    lea rdi, [rel str2]
    mov ecx, 32
    call stringAlloc
    lea rdi, [rel str3]
    mov ecx, 32
    call stringAlloc
    lea rdi, [rel str2]
    call stringFree
    lea rdi, [rel str3]
    call stringFree

    lea rcx, [rel fmtCounts]
    mov rdx, [rel allocCnt]
    mov r8, [rel freeCnt]
    lea r9, [rel noText]
    mov rax, [rel str3]
    mov [rsp+32], rax
    mov rax, [rel str3+8]
    mov [rsp+40], rax
    xor eax, eax
    call printf

    add rsp, 48
    pop r12
    pop rbx
    leave
    ret

section .rodata
noText    db "", 0