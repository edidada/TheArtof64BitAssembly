; aoa15lib.inc
;
; NASM replacement for the string/constant part of aoalib.inc used by
; the chapter 15 listings.  This file only defines data and equates;
; it never defines asmMain, so any listing may include it.

%ifndef AOA15LIB_INC
%define AOA15LIB_INC

NL  equ 10
CR  equ 13

section .rodata
aoa15greet  db "Hello from aoa15lib.inc", 0
aoa15name   db "The Art of 64-bit Assembly (NASM edition)", 0
aoa15banner db "aoa15lib.inc: shared string constants loaded", 0

section .text
%endif