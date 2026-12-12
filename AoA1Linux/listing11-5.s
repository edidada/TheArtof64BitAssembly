# Listing 11-5
#
# Select an implementation at run time from the CPU's AVX feature bits
# and print which path was chosen. The AVX path is only reached after
# CPUID plus XGETBV confirm that the OS saves the YMM state.
#
#   $gcc -o listing11-5 -fno-pie -no-pie c.cpp listing11-5.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 11-5"
nameAVX:    .asciz      "AVX path (vpaddd)"
namePlain:  .asciz      "baseline path (scalar add)"
fmtSel:     .asciz      "Selected implementation: %s\n"
fmtRes:     .asciz      "Sum of 1..16 = %ld\n"
            .balign     16
vals:       .long       1, 2, 3, 4, 5, 6, 7, 8
            .long       9, 10, 11, 12, 13, 14, 15, 16

            .data
            .balign     8
implPtr:    .quad       0

            .text
            .extern     printf

# Vector implementation (requires AVX). Returns the sum of vals in RAX.

implVec:
            push        %rbp
            mov         %rsp, %rbp

            vmovdqu     vals, %xmm0
            vmovdqu     vals+16, %xmm1
            vmovdqu     vals+32, %xmm2
            vmovdqu     vals+48, %xmm3
            vpaddd      %xmm1, %xmm0, %xmm0
            vpaddd      %xmm3, %xmm2, %xmm2
            vpaddd      %xmm2, %xmm0, %xmm0

# Fold the four dwords of XMM0 into the low dword:

            vpsrldq     $8, %xmm0, %xmm2
            vpaddd      %xmm2, %xmm0, %xmm0
            vpsrldq     $4, %xmm0, %xmm2
            vpaddd      %xmm2, %xmm0, %xmm0
            vmovd       %xmm0, %eax
            vzeroupper

            leave
            ret


# Scalar implementation (baseline x86-64). Same result in RAX.

implPlain:
            push        %rbp
            mov         %rsp, %rbp

            xor         %eax, %eax
            mov         $1, %ecx
1:          add         %ecx, %eax
            inc         %ecx
            cmp         $16, %ecx
            jbe         1b

            leave
            ret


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
            sub         $48, %rsp

# CPUID overwrites RBX, which is callee-saved.

            mov         %rbx, -8(%rbp)

# AVX needs CPUID.1:ECX.AVX, CPUID.1:ECX.OSXSAVE and XCR0[2:1] = 11b.

            mov         $1, %eax
            cpuid
            test        $0x10000000, %ecx       # bit 28: AVX
            jz          2f
            test        $0x08000000, %ecx       # bit 27: OSXSAVE
            jz          2f
            xor         %ecx, %ecx
            xgetbv
            and         $6, %eax
            cmp         $6, %eax
            jne         2f

            lea         implVec, %rax
            mov         %rax, implPtr
            lea         nameAVX, %rbx
            jmp         3f
2:
            lea         implPlain, %rax
            mov         %rax, implPtr
            lea         namePlain, %rbx
3:
            lea         fmtSel, %rdi
            mov         %rbx, %rsi
            mov         $0, %al
            call        printf

            mov         implPtr, %rax
            call        *%rax

            lea         fmtRes, %rdi
            mov         %rax, %rsi
            mov         $0, %al
            call        printf

            mov         -8(%rbp), %rbx
            leave
            ret