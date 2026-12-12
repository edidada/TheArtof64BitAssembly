# Listing 12-7
#
# Build a field mask with BLSI followed by DEC: BLSI isolates the
# lowest set bit and DEC turns it into a run of low set bits.
#
#   $gcc -o listing12-7 -fno-pie -no-pie c.cpp listing12-7.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 12-7"
fmtLine:    .asciz      "input=0x%lx, blsi then dec mask=0x%lx\n"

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

            mov         $0x12340000, %r8
            mov         %r8, -8(%rbp)
            blsi        %r8, %rdx
            dec         %rdx
            mov         %rdx, -16(%rbp)

            lea         fmtLine, %rdi
            mov         -8(%rbp), %rsi
            mov         -16(%rbp), %rdx
            mov         $0, %al
            call        printf

            leave
            ret