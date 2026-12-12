# Listing 11-1
#
# CPUID demonstration: vendor ID string and feature bits.
# Gas port of the MASM listing; the printf calls are the same.
#
# To compile/assemble this program and run it
# ("$" represents Linux command-line prompt):
#
#   $gcc -o listing11-1 -fno-pie -no-pie c.cpp listing11-1.s -lstdc++
#   $listing11-1


            .section    const, "a"
ttlStr:     .asciz      "Listing 11-1"
fmtVendor:  .asciz      "CPUID(0): vendor='%s', max leaf=0x%x\n"
fmtLeaf1:   .asciz      "cpuid(1), ECX=%08x, EDX=%08x\n"
fmtLeaf7:   .asciz      "cpuid(7), EBX=%08x, ECX=%08x\n"
fmtNo7:     .asciz      "cpuid leaf 7 is not supported on this CPU\n"

            .data
            .balign 16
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
            sub         $32, %rsp

# CPUID overwrites EBX, which the SysV ABI requires us to preserve.
# -24(%rbp) is an 8-byte slot so the whole register comes back.

            mov         %rbx, -24(%rbp)

# Leaf 0: vendor string and highest basic leaf.

            xor         %eax, %eax
            cpuid
            mov         %eax, maxLeaf
            mov         %ebx, vendorID
            mov         %edx, vendorID+4
            mov         %ecx, vendorID+8

            mov         $0, %al
            lea         fmtVendor, %rdi
            lea         vendorID, %rsi
            mov         maxLeaf, %edx
            call        printf

# Leaf 1: ECX and EDX feature bits.

            mov         $1, %eax
            cpuid
            mov         %ecx, -4(%rbp)
            mov         %edx, -8(%rbp)

            mov         $0, %al
            lea         fmtLeaf1, %rdi
            mov         -4(%rbp), %esi
            mov         -8(%rbp), %edx
            call        printf

# Leaf 7: extended feature bits, only if the CPU reports it.

            cmpl        $7, maxLeaf
            jb          1f

            mov         $7, %eax
            xor         %ecx, %ecx
            cpuid
            mov         %ebx, -4(%rbp)
            mov         %ecx, -8(%rbp)

            mov         $0, %al
            lea         fmtLeaf7, %rdi
            mov         -4(%rbp), %esi
            mov         -8(%rbp), %edx
            call        printf
            jmp         2f

1:          mov         $0, %al
            lea         fmtNo7, %rdi
            call        printf

2:          mov         -24(%rbp), %rbx
            leave
            ret