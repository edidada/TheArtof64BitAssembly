; Listing 13-11
;
; Compile-time detection of argument count (%0) and argument spelling
; (%ifidn/%elifidn) selects different code paths.

default rel
bits 64

nl equ 10

%macro SHOW 1-2
  %if %0 == 1
    lea  rcx, [rel fmtSingle]
    mov  edx, %1
    xor  eax, eax
    call printf
  %else
    %ifidn %1, hex
      lea  rcx, [rel fmtHex]
      mov  edx, %2
      xor  eax, eax
      call printf
    %elifidn %1, dec
      lea  rcx, [rel fmtDec]
      mov  edx, %2
      xor  eax, eax
      call printf
    %else
      %error unknown SHOW mode
    %endif
  %endif
%endmacro

section .rodata
titleStr  db "Listing 13-11", 0
fmtSingle db "one-argument path: value=%d", nl, 0
fmtHex    db "two-argument hex path: value=0x%x", nl, 0
fmtDec    db "two-argument dec path: value=%d", nl, 0

section .text
extern printf

global getTitle
getTitle:
    lea rax, [rel titleStr]
    ret

global asmMain
asmMain:
    push rbp
    mov  rbp, rsp
    sub  rsp, 32

    SHOW 42
    SHOW hex, 255
    SHOW dec, 255

    leave
    ret