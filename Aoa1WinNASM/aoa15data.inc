; aoa15data.inc
;
; NASM replacement for the data table part of aoalib.inc used by the
; chapter 15 listings.  Data only; no asmMain.

%ifndef AOA15DATA_INC
%define AOA15DATA_INC

section .rodata
align 8
aoa15table  dq 10, 20, 30, 40, 50
aoa15tblLen equ 5

section .text
%endif