# Listing 18-17
#
# stringCaseCmp: case-insensitive string comparison.  A string descriptor is
# three quadwords: maxLen, the current length, and a pointer to the character
# buffer.
#
# l1817_stringCaseCmp: %rsi = first descriptor, %rdi = second descriptor.
# Returns %rax = -1, 0 or +1.  Uppercase letters are folded to lowercase in
# both strings before each pair of bytes is compared, so "Hello" and "hello"
# compare equal.  When the common prefix matches, the lengths decide.
#
#   $gcc -o listing18-17 -fno-pie -no-pie c.cpp listing18-17.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-17"
fmtCC:      .asciz      "caseCmp('%s','%s') = %lld  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"

            .data
            .balign 8
a1:         .quad       16, 5, a1Buf
a1Buf:      .asciz      "Hello"
            .fill       11, 1, 0

b1:         .quad       16, 5, b1Buf
b1Buf:      .asciz      "hello"
            .fill       11, 1, 0

a2:         .quad       16, 3, a2Buf
a2Buf:      .asciz      "abc"
            .fill       13, 1, 0

b2:         .quad       16, 3, b2Buf
b2Buf:      .asciz      "abd"
            .fill       13, 1, 0

a3:         .quad       16, 3, a3Buf
a3Buf:      .asciz      "ABC"
            .fill       13, 1, 0

b3:         .quad       16, 3, b3Buf
b3Buf:      .asciz      "abc"
            .fill       13, 1, 0

a4:         .quad       16, 3, a4Buf
a4Buf:      .asciz      "abc"
            .fill       13, 1, 0

b4:         .quad       16, 4, b4Buf
b4Buf:      .asciz      "abcd"
            .fill       12, 1, 0

a5:         .quad       16, 5, a5Buf
a5Buf:      .asciz      "Zebra"
            .fill       11, 1, 0

b5:         .quad       16, 5, b5Buf
b5Buf:      .asciz      "apple"
            .fill       11, 1, 0

            .text
            .extern     printf

# Print one comparison result and compare it with the expected value.
#
#   %rdi = first text, %rsi = second text, %rax = result, %rcx = expected

l1817_report:
            sub         $8, %rsp
            mov         %rax, %r10
            cmpq        %rcx, %r10
            jne         1f
            lea         okStr, %r8
            jmp         2f
1:          lea         failStr, %r8
2:          mov         %r10, %rcx          # result is the fourth argument
            mov         %rsi, %rdx          # second text is the third
            mov         %rdi, %rsi          # first text is the second
            lea         fmtCC, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l1817_stringCaseCmp: %rsi = first, %rdi = second.  %rax = -1/0/+1.

l1817_stringCaseCmp:
            push        %rbx
            mov         8(%rsi), %rcx       # length of the first string
            mov         8(%rdi), %rdx       # length of the second string
            mov         %rcx, %r8           # common prefix length
            cmpq        %rdx, %r8
            jbe         1f
            mov         %rdx, %r8
1:          mov         16(%rsi), %r9       # first buffer
            mov         16(%rdi), %r10      # second buffer
            xor         %r11, %r11
2:          cmpq        %r8, %r11
            jae         5f
            movzbl      (%r9,%r11), %eax
            cmpb        $65, %al            # 'A'
            jb          3f
            cmpb        $90, %al            # 'Z'
            ja          3f
            addb        $32, %al            # fold to lowercase
3:          movzbl      (%r10,%r11), %ebx
            cmpb        $65, %bl
            jb          4f
            cmpb        $90, %bl
            ja          4f
            addb        $32, %bl
4:          cmpb        %bl, %al
            jb          6f
            ja          7f
            inc         %r11
            jmp         2b
5:          cmpq        %rdx, %rcx          # common prefix matched
            jb          6f
            ja          7f
            xor         %eax, %eax
            pop         %rbx
            ret
6:          mov         $-1, %rax
            pop         %rbx
            ret
7:          mov         $1, %rax
            pop         %rbx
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

# Upper and lower case spellings of the same word are equal:

            lea         a1, %rsi
            lea         b1, %rdi
            call        l1817_stringCaseCmp
            xor         %ecx, %ecx
            lea         a1Buf, %rdi
            lea         b1Buf, %rsi
            call        l1817_report

# A difference in the middle of the string still decides:

            lea         a2, %rsi
            lea         b2, %rdi
            call        l1817_stringCaseCmp
            mov         $-1, %rcx
            lea         a2Buf, %rdi
            lea         b2Buf, %rsi
            call        l1817_report

# "ABC" and "abc" differ only in case:

            lea         a3, %rsi
            lea         b3, %rdi
            call        l1817_stringCaseCmp
            xor         %ecx, %ecx
            lea         a3Buf, %rdi
            lea         b3Buf, %rsi
            call        l1817_report

# A shorter string that is a prefix of the longer one compares less:

            lea         a4, %rsi
            lea         b4, %rdi
            call        l1817_stringCaseCmp
            mov         $-1, %rcx
            lea         a4Buf, %rdi
            lea         b4Buf, %rsi
            call        l1817_report

# Folding happens before the compare, so 'Z' sorts after 'a' here:

            lea         a5, %rsi
            lea         b5, %rdi
            call        l1817_stringCaseCmp
            mov         $1, %rcx
            lea         a5Buf, %rdi
            lea         b5Buf, %rsi
            call        l1817_report

# The comparison is symmetric:

            lea         b1, %rsi
            lea         a1, %rdi
            call        l1817_stringCaseCmp
            xor         %ecx, %ecx
            lea         b1Buf, %rdi
            lea         a1Buf, %rsi
            call        l1817_report

            leave
            ret
