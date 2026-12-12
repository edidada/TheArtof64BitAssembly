# Listing 12-6
#
# BLSMSK builds a mask covering all bits up to and including the
# lowest set bit of the source value.
#
#   $gcc -o listing12-6 -fno-pie -no-pie c.cpp listing12-6.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 12-6"
fmtLine:    .asciz      "input=0x%x, low bit mask=0x%x\n"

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

            mov         $0x12340000, %r8d
            mov         %r8d, -4(%rbp)
            blsmsk      %r8d, %edx
            mov         %edx, -8(%rbp)

            lea         fmtLine, %rdi
            mov         -4(%rbp), %esi
            mov         -8(%rbp), %edx
            mov         $0, %al
            call        printf

            leave
            ret