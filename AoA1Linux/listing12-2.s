# Listing 12-2
#
# Extract a bit string with BEXTR (BMI1). The control register holds
# the start position in bits 7:0 and the length in bits 15:8.
#
#   $gcc -o listing12-2 -fno-pie -no-pie c.cpp listing12-2.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 12-2"
fmtIn:      .asciz      "value=0x%lx, start=%d, len=%d\n"
fmtOut:     .asciz      "Extracted bits: %lx\n"

            .text
            .extern     printf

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
            sub         $32, %rsp

# RBX holds the BEXTR control word, so preserve the caller's value.

            mov         %rbx, -8(%rbp)

            movabs      $0x123456788abcdef, %rax
            mov         %rax, -16(%rbp)

            mov         $0x1004, %ebx           # BL = 4, BH = 16
            bextr       %rbx, %rax, %rdx
            mov         %rdx, -24(%rbp)

            lea         fmtIn, %rdi
            mov         -16(%rbp), %rsi
            mov         $4, %edx
            mov         $16, %ecx
            mov         $0, %al
            call        printf

            lea         fmtOut, %rdi
            mov         -24(%rbp), %rsi
            mov         $0, %al
            call        printf

            mov         -8(%rbp), %rbx
            leave
            ret