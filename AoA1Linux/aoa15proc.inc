# aoa15proc.inc
#
# printSum: add two integers and print "a + b = sum". This is the Gas
# replacement for the chapter 15 print.asm helper. It contains no
# asmMain; the including listing owns getTitle and asmMain.

            .include    "aoa15lib.inc"

            .ifndef     AOA15PROC_INC
            .set        AOA15PROC_INC, 1

            .section    const, "a"
psFmt:      .asciz      "printSum: %d + %d = %d\n"

            .text
            .extern     printf

# printSum
#
#   %edi = first addend
#   %esi = second addend
#   Returns the sum in %eax.
#
# The addends are spilled into the frame because printf is free to
# destroy every argument register.

printSum:
            push        %rbp
            mov         %rsp, %rbp
            sub         $16, %rsp

            mov         %edi, -4(%rbp)
            mov         %esi, -8(%rbp)
            mov         %edi, %eax
            add         %esi, %eax
            mov         %eax, -12(%rbp)

            mov         $0, %al
            lea         psFmt, %rdi
            mov         -4(%rbp), %esi
            mov         -8(%rbp), %edx
            mov         -12(%rbp), %ecx
            call        printf

            mov         -12(%rbp), %eax
            leave
            ret

            .endif