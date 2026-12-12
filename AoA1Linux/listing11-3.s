# Listing 11-3
#
# Aligned packed-access benchmark: 1,000,000 passes of movaps, movapd
# and movdqa, then the four vectors fold into one checksum.
#
#   $gcc -o listing11-3 -fno-pie -no-pie c.cpp listing11-3.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 11-3"
fmtStart:   .asciz      "Aligned packed-access benchmark: 1,000,000 passes\n"
fmtDone:    .asciz      "passes=%d, checksum=0x%lx\n"

            .data
            .balign     64
alignedData:
            .fill       64, 1, 0x5a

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

# Every load is 16-byte aligned, so the aligned forms are legal.

            mov         $1000000, %ecx
1:          movaps      alignedData, %xmm0
            movapd      alignedData+16, %xmm1
            movdqa      alignedData+32, %xmm2
            movaps      alignedData+48, %xmm3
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