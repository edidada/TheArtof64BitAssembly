; Listing 19-8
;
; Fast character set scanning with SSE4.2 pcmpistri in ranges mode.
;
; l198_skipScalar: RCX = zero-terminated text, RDX = cset.
;   Returns the offset of the first character in the set, or -1 when the
;   text contains no such character.
;
; l198_skipFast: RCX = zero-terminated text (at most 15 characters),
;   RDX = 16-byte ranges string.  Returns the same value as the scalar
;   version.  Requires SSE4.2.
;
; Intel operand order is "pcmpistri xmm1, xmm2/m128, imm8".  xmm1 holds
; the 16-byte ranges, xmm2 the 16-byte text block being scanned, and ECX
; receives an index into the text.  imm = 0x04 selects unsigned bytes
; (bits 1:0 = 00), ranges mode (bits 3:2 = 01), positive polarity
; (bits 5:4 = 00) and the least significant index (bit 6 = 0).  CF is
; set when a character inside a range was found; with no match ECX is
; 16, which this code maps to -1.
;
; The CPU is probed with CPUID leaf 1, ECX bit 20 (SSE4.2).  When the bit
; is clear only the scalar version runs.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 19-8", 0
fmtBoth   db "%-10s scalar=%2d fast=%2d %s", nl, 0
fmtScalar db "%-10s scalar=%2d (SSE4.2 not available)", nl, 0
okStr     db "OK", 0
failStr   db "FAIL", 0
nameT1    db "digits+M", 0
nameT2    db "digits", 0
nameT3    db "ACE", 0

section .data
align 16
scanSet   times 32 db 0

; Ranges for the set {A,C,E,G,I,K,M,O}.  Every character is isolated, so
; each range is degenerate (first == last), the same form the book's
; csetToRange uses for a one-character run.  Eight pairs fill all 16
; bytes and the range string needs no terminating zero:

align 16
rangeSet:
    db 041h, 041h, 043h, 043h
    db 045h, 045h, 047h, 047h
    db 049h, 049h, 04bh, 04bh
    db 04dh, 04dh, 04fh, 04fh

align 16
text1     db "1234567M", 0
          times 7 db 0
text2     db "123456789", 0
          times 6 db 0
text3     db "ACE", 0
          times 12 db 0

hasSSE42  dd 0

section .text
extern printf

; l198_addStep: mark first, first+step, ... up to and including last.
;
;   RCX = cset, EDX = first, R8D = last, R9D = step.

l198_addStep:
    mov eax, edx
.stepLoop:
    bts qword [rcx], rax
    add eax, r9d
    cmp eax, r8d
    jbe .stepLoop
    ret

; l198_skipScalar: BT-based scan of the set.
;
;   RCX = text, RDX = cset, returns the index or -1 in RAX.

l198_skipScalar:
    xor eax, eax
.scanLoop:
    movzx r8d, byte [rcx+rax]
    test r8b, r8b
    jz .scanMiss
    bt qword [rdx], r8
    jc .scanHit
    inc rax
    jmp .scanLoop
.scanHit:
    ret
.scanMiss:
    mov rax, -1
    ret

; l198_skipFast: pcmpistri ranges-mode scan.
;
;   RCX = text, RDX = 16-byte ranges, returns the index or -1 in RAX.

l198_skipFast:
    movdqu xmm0, [rcx]              ; 16 bytes of text to scan
    movdqu xmm1, [rdx]              ; the ranges
    pcmpistri xmm1, xmm0, 0x04
    jnc .fastMiss
    mov eax, ecx
    ret
.fastMiss:
    mov rax, -1
    ret

; l198_show: print both results and compare them.
;
;   RCX = test name, EDX = scalar result, R8D = fast result.

l198_show:
    sub rsp, 40
    mov r10d, r8d
    lea rax, [rel failStr]
    cmp r8d, edx
    jne .show1
    lea rax, [rel okStr]
.show1:
    mov [rsp+32], rax
    mov r8d, edx
    mov r9d, r10d
    mov rdx, rcx
    lea rcx, [rel fmtBoth]
    xor eax, eax
    call printf
    add rsp, 40
    ret

; l198_showScalar: print the scalar result when SSE4.2 is unavailable.
;
;   RCX = test name, EDX = scalar result.

l198_showScalar:
    sub rsp, 40
    mov r8d, edx
    mov rdx, rcx
    lea rcx, [rel fmtScalar]
    xor eax, eax
    call printf
    add rsp, 40
    ret

; l198_runOne: run the scalar scan on one text, then the fast scan when
; SSE4.2 is present, and print the comparison.
;
;   RCX = test name, RDX = text

l198_runOne:
    push rbx
    push r12
    push r13
    sub rsp, 48

    mov rbx, rcx
    mov r12, rdx

    mov rcx, r12
    lea rdx, [rel scanSet]
    call l198_skipScalar
    mov r13d, eax

    cmp dword [rel hasSSE42], 0
    je .scalarOnly

    mov rcx, r12
    lea rdx, [rel rangeSet]
    call l198_skipFast
    mov r8d, eax
    mov edx, r13d
    mov rcx, rbx
    call l198_show
    jmp .runDone

.scalarOnly:
    mov edx, r13d
    mov rcx, rbx
    call l198_showScalar

.runDone:
    add rsp, 48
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

; CPUID leaf 1, ECX bit 20 tells whether SSE4.2 is present:

    mov eax, 1
    xor ecx, ecx
    cpuid
    mov eax, ecx
    and eax, 00100000h
    mov [rel hasSSE42], eax

; Build the scalar cset {A,C,E,G,I,K,M,O}:

    lea rcx, [rel scanSet]
    mov edx, 041h
    mov r8d, 04fh
    mov r9d, 2
    call l198_addStep

; Run each test string through both versions.

    lea rcx, [rel nameT1]
    lea rdx, [rel text1]
    call l198_runOne

    lea rcx, [rel nameT2]
    lea rdx, [rel text2]
    call l198_runOne

    lea rcx, [rel nameT3]
    lea rdx, [rel text3]
    call l198_runOne

    add rsp, 56
    pop rbx
    leave
    ret