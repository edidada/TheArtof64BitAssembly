# Listing 18-7
#
# Prefix and suffix comparison: a byte-at-a-time version and a "rep cmpsb"
# version of each test.  A string descriptor is three quadwords: maxLen,
# the current length, and a pointer to the character buffer.
#
# isPrefixN:  %rdi = candidate prefix descriptor, %rsi = string descriptor
# isSuffixN:  %rdi = candidate suffix descriptor, %rsi = string descriptor
# Both return 1 when the prefix/suffix matches, 0 otherwise.  Every result
# is printed next to its expected value so a wrong answer shows up as FAIL.
#
#   $gcc -o listing18-7 -fno-pie -no-pie c.cpp listing18-7.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-7"
fmtLine:    .asciz      "%-11s('%s','%s') = %lld  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
namePre1:   .asciz      "isPrefix1"
namePre2:   .asciz      "isPrefix2"
nameSuf1:   .asciz      "isSuffix1"
nameSuf2:   .asciz      "isSuffix2"

            .data
            .balign 8
str:        .quad       32, 13, strBuf
strBuf:     .asciz      "Hello, World!"
            .fill       18, 1, 0

pre1:       .quad       16, 5, pre1Buf
pre1Buf:    .asciz      "Hello"
            .fill       10, 1, 0

pre2:       .quad       16, 5, pre2Buf
pre2Buf:    .asciz      "World"
            .fill       10, 1, 0

suf1:       .quad       16, 6, suf1Buf
suf1Buf:    .asciz      "World!"
            .fill       9, 1, 0

suf2:       .quad       16, 5, suf2Buf
suf2Buf:    .asciz      "Hello"
            .fill       10, 1, 0

            .text
            .extern     printf

# Print one test line: name, both strings, the actual result, and OK/FAIL.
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

# isPrefix1: byte-at-a-time comparison of the prefix length.
#   %rdi = prefix descriptor, %rsi = string descriptor.  RAX = 1/0.

isPrefix1:
            mov         16(%rdi), %r8       # prefix buffer
            mov         16(%rsi), %r9       # string buffer
            mov         8(%rdi), %rcx       # prefix length
            cmpq        8(%rsi), %rcx
            ja          3f                  # longer than the string
            xor         %rdx, %rdx
1:          cmpq        %rcx, %rdx
            jae         2f
            movzbl      (%r8,%rdx), %eax
            cmpb        (%r9,%rdx), %al
            jne         3f
            inc         %rdx
            jmp         1b
2:          mov         $1, %eax
            ret
3:          xor         %eax, %eax
            ret

# isPrefix2: same test with "repe cmpsb".

isPrefix2:
            mov         16(%rdi), %r8       # prefix buffer
            mov         16(%rsi), %r9       # string buffer
            mov         8(%rdi), %rcx       # prefix length
            cmpq        8(%rsi), %rcx
            ja          2f
            test        %rcx, %rcx
            jz          1f                  # empty prefix always matches
            mov         %r8, %rsi
            mov         %r9, %rdi
            repe cmpsb
            jne         2f
1:          mov         $1, %eax
            ret
2:          xor         %eax, %eax
            ret

# isSuffix1: byte-at-a-time comparison starting at the string's tail.
#   %rdi = suffix descriptor, %rsi = string descriptor.  RAX = 1/0.

isSuffix1:
            mov         16(%rdi), %r8       # suffix buffer
            mov         16(%rsi), %r9       # string buffer
            mov         8(%rdi), %rcx       # suffix length
            mov         8(%rsi), %rdx       # string length
            cmpq        %rdx, %rcx
            ja          3f                  # longer than the string
            add         %rdx, %r9
            sub         %rcx, %r9           # tail of the string
            xor         %rdx, %rdx
1:          cmpq        %rcx, %rdx
            jae         2f
            movzbl      (%r8,%rdx), %eax
            cmpb        (%r9,%rdx), %al
            jne         3f
            inc         %rdx
            jmp         1b
2:          mov         $1, %eax
            ret
3:          xor         %eax, %eax
            ret

# isSuffix2: same test with "repe cmpsb" over the string's tail.

isSuffix2:
            mov         16(%rdi), %r8       # suffix buffer
            mov         16(%rsi), %r9       # string buffer
            mov         8(%rdi), %rcx       # suffix length
            mov         8(%rsi), %rdx       # string length
            cmpq        %rdx, %rcx
            ja          2f
            test        %rcx, %rcx
            jz          1f                  # empty suffix always matches
            add         %rdx, %r9
            sub         %rcx, %r9           # tail of the string
            mov         %r8, %rsi
            mov         %r9, %rdi
            repe cmpsb
            jne         2f
1:          mov         $1, %eax
            ret
2:          xor         %eax, %eax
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

# "Hello" is a prefix of "Hello, World!":

            lea         pre1, %rdi
            lea         str, %rsi
            call        isPrefix1
            mov         %eax, %ecx
            lea         namePre1, %rdi
            lea         pre1Buf, %rsi
            lea         strBuf, %rdx
            mov         $1, %r8d
            call        report

            lea         pre1, %rdi
            lea         str, %rsi
            call        isPrefix2
            mov         %eax, %ecx
            lea         namePre2, %rdi
            lea         pre1Buf, %rsi
            lea         strBuf, %rdx
            mov         $1, %r8d
            call        report

# "World" is not a prefix of "Hello, World!":

            lea         pre2, %rdi
            lea         str, %rsi
            call        isPrefix1
            mov         %eax, %ecx
            lea         namePre1, %rdi
            lea         pre2Buf, %rsi
            lea         strBuf, %rdx
            mov         $0, %r8d
            call        report

            lea         pre2, %rdi
            lea         str, %rsi
            call        isPrefix2
            mov         %eax, %ecx
            lea         namePre2, %rdi
            lea         pre2Buf, %rsi
            lea         strBuf, %rdx
            mov         $0, %r8d
            call        report

# "World!" is a suffix of "Hello, World!":

            lea         suf1, %rdi
            lea         str, %rsi
            call        isSuffix1
            mov         %eax, %ecx
            lea         nameSuf1, %rdi
            lea         suf1Buf, %rsi
            lea         strBuf, %rdx
            mov         $1, %r8d
            call        report

            lea         suf1, %rdi
            lea         str, %rsi
            call        isSuffix2
            mov         %eax, %ecx
            lea         nameSuf2, %rdi
            lea         suf1Buf, %rsi
            lea         strBuf, %rdx
            mov         $1, %r8d
            call        report

# "Hello" is not a suffix of "Hello, World!":

            lea         suf2, %rdi
            lea         str, %rsi
            call        isSuffix1
            mov         %eax, %ecx
            lea         nameSuf1, %rdi
            lea         suf2Buf, %rsi
            lea         strBuf, %rdx
            mov         $0, %r8d
            call        report

            lea         suf2, %rdi
            lea         str, %rsi
            call        isSuffix2
            mov         %eax, %ecx
            lea         nameSuf2, %rdi
            lea         suf2Buf, %rsi
            lea         strBuf, %rdx
            mov         $0, %r8d
            call        report

            leave
            ret