# Listing 11-2
#
# Detect AVX2 with CPUID plus XGETBV and print the conclusion.
# XGETBV is only executed when CPUID.1:ECX.OSXSAVE is set.
#
#   $gcc -o listing11-2 -fno-pie -no-pie c.cpp listing11-2.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 11-2"
fmtVendor:  .asciz      "CPUID(0): vendor ID='%s', max leaf=0x%x\n"
fmtBits:    .asciz      "cpuid(1): AVX=%d, OSXSAVE=%d, XCR0[2:1] ok=%d\n"
fmtXcr0:    .asciz      "XGETBV(0) low dword=0x%08x\n"
fmtLeaf7:   .asciz      "cpuid(7): EBX=0x%08x, AVX2=%d\n"
fmtNo7:     .asciz      "cpuid leaf 7 not supported; assuming no AVX2\n"
fmtResult:  .asciz      "Result: AVX2 is %s\n"
yesStr:     .asciz      "supported"
noStr:      .asciz      "not supported"

            .data
            .balign     16
vendorID:   .fill       16, 1, 0
maxLeaf:    .long       0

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
            sub         $48, %rsp

# RBX is callee-saved and CPUID overwrites it, so preserve it first.
# -8(%rbp) is an 8-byte slot so the whole register comes back.

            mov         %rbx, -8(%rbp)

# Leaf 0: vendor string and highest basic leaf.

            xor         %eax, %eax
            cpuid
            mov         %eax, maxLeaf
            mov         %ebx, vendorID
            mov         %edx, vendorID+4
            mov         %ecx, vendorID+8

            lea         fmtVendor, %rdi
            lea         vendorID, %rsi
            mov         maxLeaf, %edx
            mov         $0, %al
            call        printf

# Leaf 1: AVX is ECX bit 28, OSXSAVE is ECX bit 27.

            mov         $1, %eax
            cpuid
            mov         %ecx, %eax
            shr         $28, %eax
            and         $1, %eax
            mov         %eax, -16(%rbp)         # AVX bit
            mov         %ecx, %eax
            shr         $27, %eax
            and         $1, %eax
            mov         %eax, -20(%rbp)         # OSXSAVE bit
            movl        $0, -24(%rbp)           # XCR0 ok flag
            movl        $0, -28(%rbp)           # XCR0 low dword

# Only touch XGETBV when the OS says it is available.

            cmpl        $0, -20(%rbp)
            je          1f
            xor         %ecx, %ecx
            xgetbv
            mov         %eax, -28(%rbp)
            and         $6, %eax                # XMM (bit 1) + YMM (bit 2)
            cmp         $6, %eax
            jne         1f
            movl        $1, -24(%rbp)
1:
            lea         fmtBits, %rdi
            mov         -16(%rbp), %esi
            mov         -20(%rbp), %edx
            mov         -24(%rbp), %ecx
            mov         $0, %al
            call        printf

            cmpl        $0, -20(%rbp)
            je          2f
            lea         fmtXcr0, %rdi
            mov         -28(%rbp), %esi
            mov         $0, %al
            call        printf
2:
            movl        $0, -32(%rbp)           # AVX2 bit (default: no)

            cmpl        $7, maxLeaf
            jb          3f

            mov         $7, %eax
            xor         %ecx, %ecx
            cpuid
            mov         %ebx, -36(%rbp)         # leaf 7 EBX
            mov         %ebx, %eax
            shr         $5, %eax                # AVX2 is EBX bit 5
            and         $1, %eax
            mov         %eax, -32(%rbp)

            lea         fmtLeaf7, %rdi
            mov         -36(%rbp), %esi
            mov         -32(%rbp), %edx
            mov         $0, %al
            call        printf
            jmp         4f
3:
            lea         fmtNo7, %rdi
            mov         $0, %al
            call        printf
4:
            mov         -16(%rbp), %eax
            and         -20(%rbp), %eax
            and         -24(%rbp), %eax
            and         -32(%rbp), %eax
            test        %eax, %eax
            jz          5f

            lea         yesStr, %rsi
            jmp         6f
5:
            lea         noStr, %rsi
6:
            lea         fmtResult, %rdi
            mov         $0, %al
            call        printf

            mov         -8(%rbp), %rbx
            leave
            ret