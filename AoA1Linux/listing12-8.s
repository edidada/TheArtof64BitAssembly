# Listing 12-8
#
# PEXT (BMI2) gathers the bits of the source that the mask selects and
# packs them together in the low end of the destination.
#
#   $gcc -o listing12-8 -fno-pie -no-pie c.cpp listing12-8.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 12-8"
fmtLine:    .asciz      "src=0x%x, mask=0x%x, pext=0x%x\n"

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
            mov         $0x0f0f000f, %r9d
            mov         %r8d, -4(%rbp)
            mov         %r9d, -8(%rbp)

            pext        %r9d, %r8d, %edx
            mov         %edx, -12(%rbp)

            lea         fmtLine, %rdi
            mov         -4(%rbp), %esi
            mov         -8(%rbp), %edx
            mov         -12(%rbp), %ecx
            mov         $0, %al
            call        printf

            leave
            ret