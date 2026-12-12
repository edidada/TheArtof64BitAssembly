# Listing 11-4
#
# Unaligned packed-access benchmark: 1,000,000 passes of movups,
# movupd and movdqu over a buffer offset by one byte.
#
#   $gcc -o listing11-4 -fno-pie -no-pie c.cpp listing11-4.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 11-4"
fmtStart:   .asciz      "Unaligned packed-access benchmark: 1,000,000 passes\n"
fmtDone:    .asciz      "passes=%d, checksum=0x%lx\n"

            .data
            .balign     8
unalignedData:
            .fill       80, 1, 0x5a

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

            lea         fmtStart, %rdi
            mov         $0, %al
            call        printf

# The offsets are odd, so only the unaligned forms may be used.

            mov         $1000000, %ecx
1:          movups      unalignedData+1, %xmm0
            movupd      unalignedData+17, %xmm1
            movdqu      unalignedData+33, %xmm2
            movups      unalignedData+49, %xmm3
            dec         %ecx
            jnz         1b

# Fold the four vectors into one 64-bit checksum.

            paddq       %xmm1, %xmm0
            paddq       %xmm3, %xmm2
            paddq       %xmm2, %xmm0
            movq        %xmm0, %r8

            lea         fmtDone, %rdi
            mov         $1000000, %esi
            mov         %r8, %rdx
            mov         $0, %al
            call        printf

            leave
            ret