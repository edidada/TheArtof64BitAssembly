# Listing 18-8
#
# partialCmp compares the leading characters of a string against a second,
# possibly shorter, string, and returns -1/0/1.  Two versions are shown: a
# byte-at-a-time loop and one built on "repe cmpsb".  The listing also
# demonstrates substring (extract a slice of a string) and stringAlloc
# (copy a string into a malloc'd buffer).
#
# partialCmpN: %rdi = partial descriptor, %rsi = source descriptor
#              returns -1 when the source is less, 0 when equal over the
#              partial's length, and 1 when the source is greater.
# substring:   %rsi = source descriptor, %rdi = destination descriptor,
#              %rdx = start offset, %rcx = length.  Returns 1 on success.
# stringAlloc: %rdi = descriptor.  Returns a malloc'd zero-terminated copy
#              of the string, or NULL.
#
#   $gcc -o listing18-8 -fno-pie -no-pie c.cpp listing18-8.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-8"
fmtLine:    .asciz      "%-11s('%s','%s') = %lld  %s\n"
fmtSub:     .asciz      "substring(start=%llu, len=%llu) = '%s'  %s\n"
fmtAlloc:   .asciz      "stringAlloc('%s') = '%s'  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameEq1:    .asciz      "partialCmp1"
nameEq2:    .asciz      "partialCmp2"

            .data
            .balign 8
src:        .quad       32, 13, srcBuf
srcBuf:     .asciz      "Hello, World!"
            .fill       18, 1, 0

pEq:        .quad       16, 5, pEqBuf
pEqBuf:     .asciz      "Hello"
            .fill       10, 1, 0

pLt:        .quad       16, 5, pLtBuf
pLtBuf:     .asciz      "Hellp"
            .fill       10, 1, 0

pGt:        .quad       16, 5, pGtBuf
pGtBuf:     .asciz      "Helln"
            .fill       10, 1, 0

pLong:      .quad       32, 20, pLongBuf
pLongBuf:   .asciz      "Hello, World!abcdef"
            .fill       11, 1, 0

subDst:     .quad       24, 0, subBuf
subBuf:     .fill       24, 1, 0

            .text
            .extern     printf
            .extern     malloc
            .extern     free

# Print one comparison line:
#
#   %rdi = name string, %rsi = first string, %rdx = second string
#   %ecx = actual result, %r8d = expected result

report:
            sub         $8, %rsp
            mov         %ecx, %r10d
            cmpl        %r8d, %r10d
            jne         1f
            lea         okStr, %r9
            jmp         2f
1:          lea         failStr, %r9
2:          mov         %rdx, %rcx
            movslq      %r10d, %r8
            mov         %rsi, %rdx
            mov         %rdi, %rsi
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# partialCmp1: byte-at-a-time comparison over the partial's length.

partialCmp1:
            mov         8(%rdi), %rcx       # partial length
            cmpq        8(%rsi), %rcx
            ja          3f                  # partial longer than the source
            mov         16(%rsi), %r8       # source buffer
            mov         16(%rdi), %r9       # partial buffer
            xor         %rdx, %rdx
1:          cmpq        %rcx, %rdx
            jae         2f
            movzbl      (%r8,%rdx), %eax
            movzbl      (%r9,%rdx), %r10d
            cmpl        %r10d, %eax
            jb          3f
            ja          4f
            inc         %rdx
            jmp         1b
2:          xor         %eax, %eax
            ret
4:          mov         $1, %rax
            ret
3:          mov         $-1, %rax
            ret

# partialCmp2: the same comparison done with "repe cmpsb".

partialCmp2:
            mov         8(%rdi), %rcx       # partial length
            cmpq        8(%rsi), %rcx
            ja          3f
            test        %rcx, %rcx
            jz          5f                  # empty partial always matches
            mov         16(%rdi), %r8
            mov         16(%rsi), %r9
            mov         %r9, %rsi           # source is the first operand
            mov         %r8, %rdi           # partial is the second
            repe cmpsb
            jb          3f                  # source < partial
            ja          4f                  # source > partial
5:          xor         %eax, %eax
            ret
4:          mov         $1, %rax
            ret
3:          mov         $-1, %rax
            ret

# substring: copy a slice of the source into the destination.
#
#   %rsi = source descriptor, %rdi = destination descriptor
#   %rdx = start offset, %rcx = length
# Returns 1 on success, 0 when the range is invalid or will not fit.

substring:
            mov         8(%rsi), %r8       # source length
            mov         %rdx, %r9
            add         %rcx, %r9          # start + length
            cmpq        %r8, %r9
            ja          3f
            cmpq        (%rdi), %rcx
            ja          3f
            mov         16(%rsi), %r8
            add         %rdx, %r8          # first byte of the slice
            mov         16(%rdi), %r9
            mov         %rcx, %r10
            inc         %r10               # copy the zero byte too
            xor         %r11, %r11
1:          cmpq        %r10, %r11
            jae         2f
            movzbl      (%r8,%r11), %eax
            movb        %al, (%r9,%r11)
            inc         %r11
            jmp         1b
2:          mov         %rcx, 8(%rdi)
            mov         $1, %eax
            ret
3:          xor         %eax, %eax
            ret

# stringAlloc: allocate and return a zero-terminated copy of the string.

stringAlloc:
            push        %rbp
            mov         %rsp, %rbp
            sub         $16, %rsp
            mov         %rdi, -8(%rbp)     # descriptor
            mov         8(%rdi), %rax      # string length
            lea         1(%rax), %rdi      # room for the zero byte
            call        malloc
            test        %rax, %rax
            jz          3f
            mov         -8(%rbp), %r8
            mov         16(%r8), %r9       # source buffer
            mov         8(%r8), %rcx
            inc         %rcx
            mov         %rax, %r10
            xor         %r11, %r11
1:          cmpq        %rcx, %r11
            jae         2f
            movzbl      (%r9,%r11), %edx
            movb        %dl, (%r10,%r11)
            inc         %r11
            jmp         1b
2:          mov         %r10, %rax
3:          leave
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

# "Hello" matches the first five characters of "Hello, World!":

            lea         pEq, %rdi
            lea         src, %rsi
            call        partialCmp1
            mov         %eax, %ecx
            lea         nameEq1, %rdi
            lea         pEqBuf, %rsi
            lea         srcBuf, %rdx
            xor         %r8d, %r8d
            call        report

            lea         pEq, %rdi
            lea         src, %rsi
            call        partialCmp2
            mov         %eax, %ecx
            lea         nameEq2, %rdi
            lea         pEqBuf, %rsi
            lea         srcBuf, %rdx
            xor         %r8d, %r8d
            call        report

# "Hellp" sorts after the source's "Hello..." prefix:

            lea         pLt, %rdi
            lea         src, %rsi
            call        partialCmp1
            mov         %eax, %ecx
            lea         nameEq1, %rdi
            lea         pLtBuf, %rsi
            lea         srcBuf, %rdx
            mov         $-1, %r8d
            call        report

            lea         pLt, %rdi
            lea         src, %rsi
            call        partialCmp2
            mov         %eax, %ecx
            lea         nameEq2, %rdi
            lea         pLtBuf, %rsi
            lea         srcBuf, %rdx
            mov         $-1, %r8d
            call        report

# "Helln" sorts before the source's "Hello..." prefix:

            lea         pGt, %rdi
            lea         src, %rsi
            call        partialCmp1
            mov         %eax, %ecx
            lea         nameEq1, %rdi
            lea         pGtBuf, %rsi
            lea         srcBuf, %rdx
            mov         $1, %r8d
            call        report

            lea         pGt, %rdi
            lea         src, %rsi
            call        partialCmp2
            mov         %eax, %ecx
            lea         nameEq2, %rdi
            lea         pGtBuf, %rsi
            lea         srcBuf, %rdx
            mov         $1, %r8d
            call        report

# A partial longer than the source: the source is less.

            lea         pLong, %rdi
            lea         src, %rsi
            call        partialCmp1
            mov         %eax, %ecx
            lea         nameEq1, %rdi
            lea         pLongBuf, %rsi
            lea         srcBuf, %rdx
            mov         $-1, %r8d
            call        report

            lea         pLong, %rdi
            lea         src, %rsi
            call        partialCmp2
            mov         %eax, %ecx
            lea         nameEq2, %rdi
            lea         pLongBuf, %rsi
            lea         srcBuf, %rdx
            mov         $-1, %r8d
            call        report

# substring("Hello, World!", 7, 5) is "World":

            lea         subDst, %rdi
            lea         src, %rsi
            mov         $7, %rdx
            mov         $5, %rcx
            call        substring
            mov         %eax, %r9d
            lea         failStr, %r8
            cmpl        $1, %r9d
            jne         1f
            lea         okStr, %r8
1:          lea         fmtSub, %rdi
            mov         $7, %esi
            mov         $5, %edx
            lea         subBuf, %rcx
            mov         $0, %al
            call        printf

# stringAlloc makes a heap copy of the source string:

            lea         src, %rdi
            call        stringAlloc
            mov         %rax, -8(%rbp)
            lea         fmtAlloc, %rdi
            lea         srcBuf, %rsi
            mov         -8(%rbp), %rdx
            lea         failStr, %rcx
            cmpq        $0, -8(%rbp)
            je          2f
            lea         okStr, %rcx
2:          mov         $0, %al
            call        printf

            mov         -8(%rbp), %rdi
            call        free

            leave
            ret