; Listing 19-9
;
; stringTokenize: split a CSV-style string on a delimiter character set.
; The delimiter set is an ordinary 256-bit cset, built here from ';', ',',
; a space and a tab.  The routine works in place: every delimiter is
; replaced by a zero byte and the address of each token is stored in the
; caller's pointer array, so no heap storage is needed.
;
; l199_stringTokenize:
;   RCX = string to tokenize, RDX = cset, R8 = pointer array,
;   R9D = capacity of the array.  Returns the number of tokens in RAX.

default rel
bits 64

nl equ 10

section .rodata
titleStr  db "Listing 19-9", 0
fmtCount  db "%d components", nl, 0
fmtToken  db "%2d: '%s'", nl, 0

section .data
align 16
csvSet    times 32 db 0

align 8
csvStr    db "1, 2, 3,", 9, "4, 5, 6, 7, 8; 90", 0

align 16
components times 16 dq 0

section .text
extern printf

; l199_addChar: add one character to the delimiter set.
;
;   RCX = cset, EDX = character code.

l199_addChar:
    bts qword [rcx], rdx
    ret

; l199_stringTokenize: split the string in place.
;
;   RCX = string, RDX = delimiter cset, R8 = pointer array,
;   R9D = array capacity.  Returns the token count in RAX.

l199_stringTokenize:
    xor eax, eax                    ; token count
    mov r10, rcx                    ; current position
.scan:
    movzx r11d, byte [r10]
    test r11b, r11b
    jz .tokDone
    bt qword [rdx], r11
    jnc .start
    inc r10                         ; skip a delimiter
    jmp .scan

; The current character starts a token:

.start:
    cmp eax, r9d
    jae .tokDone                    ; no room left in the array
    mov [r8+rax*8], r10
    inc eax
.token:
    movzx r11d, byte [r10]
    test r11b, r11b
    jz .tokDone
    bt qword [rdx], r11
    jc .endToken
    inc r10                         ; still inside the token
    jmp .token

; Terminate the token and move past the delimiter:

.endToken:
    mov byte [r10], 0
    inc r10
    jmp .scan
.tokDone:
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

; Build the delimiter set { ';', ',', ' ', tab }:

    lea rcx, [rel csvSet]
    mov edx, 03bh
    call l199_addChar

    lea rcx, [rel csvSet]
    mov edx, 02ch
    call l199_addChar

    lea rcx, [rel csvSet]
    mov edx, 020h
    call l199_addChar

    lea rcx, [rel csvSet]
    mov edx, 009h
    call l199_addChar

; Tokenize the sample string:

    lea rcx, [rel csvStr]
    lea rdx, [rel csvSet]
    lea r8, [rel components]
    mov r9d, 16
    call l199_stringTokenize
    mov [rbp-8], eax

    lea rcx, [rel fmtCount]
    mov edx, [rbp-8]
    xor eax, eax
    call printf

; Print every token:

    mov dword [rbp-4], 0
.printLoop:
    mov eax, [rbp-4]
    cmp eax, [rbp-8]
    jae .printDone
    movsxd r10, dword [rbp-4]
    lea r11, [rel components]
    mov r8, [r11+r10*8]
    lea rcx, [rel fmtToken]
    mov edx, [rbp-4]
    xor eax, eax
    call printf
    inc dword [rbp-4]
    jmp .printLoop
.printDone:

    leave
    ret