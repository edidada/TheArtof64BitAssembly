# Listing 13-4
#
# neg128 macro: two's complement negation of a 128-bit value that lives
# in two 64-bit registers (high part first, low part second). Negating
# the low half produces the borrow that the "sbb" adds to the high half.
#
#   $gcc -o listing13-4 -fno-pie -no-pie c.cpp listing13-4.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-4"
fmtBefore:  .asciz      "before: hi=0x%lx lo=0x%lx\n"
fmtAfter:   .asciz      "after : hi=0x%lx lo=0x%lx\n"

            .text
            .extern     printf

# neg128 ho, lo
#
#   \ho = high 64 bits, \lo = low 64 bits. Both operands are macro
#   parameters, so the macro works on any pair of registers.

            .macro      neg128 ho, lo
            neg         \ho
            neg         \lo
            sbb         $0, \ho
            .endm

# Return program title to C++ program:

            .global     getTitle
getTitle:
            lea         ttlStr, %rax
            ret


# Here is the "asmMain" function.

            .global     asmMain
asmMain:
            push        %rbp
            mov         %rsp, %rbp
            sub         $64, %rsp

# The 128-bit value 0x12345678_90123456 (rdx:rax).

            mov         $0x12345678, %rdx
            mov         $0x90123456, %rax
            mov         %rdx, -8(%rbp)
            mov         %rax, -16(%rbp)

            mov         $0, %al
            lea         fmtBefore, %rdi
            mov         -8(%rbp), %rsi
            mov         -16(%rbp), %rdx
            call        printf

            mov         -8(%rbp), %rdx
            mov         -16(%rbp), %rax
            neg128      %rdx, %rax
            mov         %rdx, -24(%rbp)
            mov         %rax, -32(%rbp)

            mov         $0, %al
            lea         fmtAfter, %rdi
            mov         -24(%rbp), %rsi
            mov         -32(%rbp), %rdx
            call        printf

            leave
            ret