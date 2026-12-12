# Listing 12-4
#
# BLSI plus ANDN: extract the lowest set bit, then remove it from the
# original value. ANDN computes "not first source AND second source".
#
#   $gcc -o listing12-4 -fno-pie -no-pie c.cpp listing12-4.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 12-4"
fmtLine:    .asciz      "input=0x%x, extracted bit=0x%x, bit deleted=0x%x\n"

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
            blsi        %r8d, %edx              # isolated bit
            andn        %r8d, %edx, %r8d        # ~isolated AND original
            mov         %edx, -8(%rbp)
            mov         %r8d, -12(%rbp)

            lea         fmtLine, %rdi
            mov         -4(%rbp), %esi
            mov         -8(%rbp), %edx
            mov         -12(%rbp), %ecx
            mov         $0, %al
            call        printf

            leave
            ret