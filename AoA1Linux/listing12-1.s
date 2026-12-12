# Listing 12-1
#
# Insert a bit string into a larger value (the book's mergeBits).
# The mask is built at run time as ((1 << len) - 1) << start rather
# than from a 65-entry table, so the routine stays short.
#
#   $gcc -o listing12-1 -fno-pie -no-pie c.cpp listing12-1.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 12-1"
fmtLine:    .asciz      "merge(value=%lx, into=%lx, start=%d, len=%d) = %lx\n"

            .data
            .balign 8
value2Merge: .quad      0x12, 0x1e, 0x5555, 0x1200, 0x120
intoArr:     .quad      0xffffffff, 0, 0x12345678, 0x11111111, 0x0f0f0f0f
startPosn:   .byte      7, 4, 4, 12, 18
lenBits:     .byte      5, 9, 16, 16, 12

            .equ        count, 5

            .text
            .extern     printf

# merge_bits( value, mergeInto, start, len )
#
#   %rdi = value to insert
#   %rsi = value to insert it into
#   %edx = starting bit position
#   %ecx = length of the field in bits
#
# Returns the merged value in RAX. Only volatile registers are used.

merge_bits:
            mov         %rdi, %r10
            mov         %rsi, %r11

# Build the mask ((1 << len) - 1) << start:

            mov         %rcx, %rax
            mov         %eax, %ecx
            mov         $1, %rax
            shl         %cl, %rax
            dec         %rax
            mov         %edx, %ecx
            shl         %cl, %rax
            not         %rax

# Clear the field, then OR in the shifted value:

            and         %rax, %r11
            mov         %r10, %rax
            mov         %edx, %ecx
            shl         %cl, %rax
            or          %rax, %r11
            mov         %r11, %rax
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
            sub         $32, %rsp

# Index of the last element in the arrays:

            movl        $count-1, -4(%rbp)

1:          movslq      -4(%rbp), %r10

            mov         value2Merge(,%r10,8), %rdi
            mov         intoArr(,%r10,8), %rsi

            movzbl      startPosn(%r10), %edx
            movzbl      lenBits(%r10), %ecx

            mov         %rdi, -16(%rbp)
            mov         %rsi, -24(%rbp)
            mov         %edx, -28(%rbp)
            mov         %ecx, -32(%rbp)

            call        merge_bits

            mov         %rax, %r9
            mov         $0, %al
            lea         fmtLine, %rdi
            mov         -16(%rbp), %rsi
            mov         -24(%rbp), %rdx
            mov         -28(%rbp), %ecx
            mov         -32(%rbp), %r8d
            call        printf

            decl        -4(%rbp)
            jns         1b

            leave
            ret