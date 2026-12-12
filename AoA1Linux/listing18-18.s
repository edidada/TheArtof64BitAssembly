# Listing 18-18
#
# stringCmp2 and stringCaseCmp side by side.  A string descriptor is three
# quadwords: maxLen, the current length, and a pointer to the character
# buffer.
#
# l1818_stringCmp2:    %rsi = first descriptor, %rdi = second descriptor.
# l1818_stringCaseCmp: same interface, but uppercase letters are folded to
#                      lowercase before each pair of bytes is compared.
#
# Both return %rax = -1, 0 or +1.  The demo runs the same pairs of strings
# through both routines, so every line shows how the case folding changes the
# answer: "Hello" versus "hello" is -1 for stringCmp2 and 0 for
# stringCaseCmp, and "Zebra" versus "apple" even flips from -1 to +1.
#
#   $gcc -o listing18-18 -fno-pie -no-pie c.cpp listing18-18.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-18"
fmtBoth:    .asciz      "'%s' vs '%s': cmp2=%lld casecmp=%lld  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
sHello:     .asciz      "Hello"
sHelloLow:  .asciz      "hello"
sABC:       .asciz      "ABC"
sABCLow:    .asciz      "abc"
sZebra:     .asciz      "Zebra"
sApple:     .asciz      "apple"

            .data
            .balign 8
p1:         .quad       16, 5, p1Buf
p1Buf:      .asciz      "Hello"
            .fill       11, 1, 0

p2:         .quad       16, 5, p2Buf
p2Buf:      .asciz      "hello"
            .fill       11, 1, 0

p3:         .quad       16, 3, p3Buf
p3Buf:      .asciz      "ABC"
            .fill       13, 1, 0

p4:         .quad       16, 3, p4Buf
p4Buf:      .asciz      "abc"
            .fill       13, 1, 0

p5:         .quad       16, 5, p5Buf
p5Buf:      .asciz      "Zebra"
            .fill       11, 1, 0

p6:         .quad       16, 5, p6Buf
p6Buf:      .asciz      "apple"
            .fill       11, 1, 0

            .text
            .extern     printf

# Print both results for one pair of strings and check them against the two
# expected values.
#
#   %rdi = first text, %rsi = second text, %rax = stringCmp2 result
#   %rcx = stringCaseCmp result, %r8 = expected stringCmp2 result
#   %r9 = expected stringCaseCmp result

l1818_report:
            sub         $24, %rsp
            mov         %rsi, (%rsp)        # second text
            mov         %rdi, 8(%rsp)       # first text
            mov         %rax, %r10
            mov         %rcx, %r11
            cmpq        %r8, %r10
            jne         1f
            cmpq        %r9, %r11
            je          2f
1:          lea         failStr, %r9
            jmp         3f
2:          lea         okStr, %r9
3:          mov         %r11, %r8           # case-insensitive result is the fifth
            mov         %r10, %rcx          # plain result is the fourth
            mov         (%rsp), %rdx        # second text is the third
            mov         8(%rsp), %rsi       # first text is the second
            lea         fmtBoth, %rdi
            mov         $0, %al
            call        printf
            add         $24, %rsp
            ret

# l1818_stringCmp2: %rsi = first, %rdi = second.  %rax = -1/0/+1.

l1818_stringCmp2:
            push        %rbx
            mov         8(%rsi), %rcx       # length of the first string
            mov         8(%rdi), %rdx       # length of the second string
            mov         %rcx, %r8           # common prefix length
            cmpq        %rdx, %r8
            jbe         1f
            mov         %rdx, %r8
1:          mov         16(%rsi), %r9       # first buffer
            mov         16(%rdi), %r10      # second buffer
            xor         %rbx, %rbx
2:          cmpq        %r8, %rbx
            jae         3f
            movzbl      (%r9,%rbx), %eax
            movzbl      (%r10,%rbx), %r11d
            cmpl        %r11d, %eax
            jb          4f
            ja          5f
            inc         %rbx
            jmp         2b
3:          cmpq        %rdx, %rcx          # common prefix matched
            jb          4f
            ja          5f
            xor         %eax, %eax
            pop         %rbx
            ret
4:          mov         $-1, %rax
            pop         %rbx
            ret
5:          mov         $1, %rax
            pop         %rbx
            ret

# l1818_stringCaseCmp: %rsi = first, %rdi = second.  %rax = -1/0/+1.

l1818_stringCaseCmp:
            push        %rbx
            mov         8(%rsi), %rcx
            mov         8(%rdi), %rdx
            mov         %rcx, %r8
            cmpq        %rdx, %r8
            jbe         1f
            mov         %rdx, %r8
1:          mov         16(%rsi), %r9
            mov         16(%rdi), %r10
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
5:          cmpq        %rdx, %rcx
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

# "Hello" versus "hello": the plain compare stops at 'H' < 'h', the folding
# compare finds the strings equal.

            lea         p1, %rsi
            lea         p2, %rdi
            call        l1818_stringCmp2
            mov         %rax, -8(%rbp)
            lea         p1, %rsi
            lea         p2, %rdi
            call        l1818_stringCaseCmp
            mov         %rax, %rcx
            mov         -8(%rbp), %rax
            mov         $-1, %r8
            xor         %r9d, %r9d
            lea         sHello, %rdi
            lea         sHelloLow, %rsi
            call        l1818_report

# "ABC" versus "abc": the same pattern with a three-letter word.

            lea         p3, %rsi
            lea         p4, %rdi
            call        l1818_stringCmp2
            mov         %rax, -8(%rbp)
            lea         p3, %rsi
            lea         p4, %rdi
            call        l1818_stringCaseCmp
            mov         %rax, %rcx
            mov         -8(%rbp), %rax
            mov         $-1, %r8
            xor         %r9d, %r9d
            lea         sABC, %rdi
            lea         sABCLow, %rsi
            call        l1818_report

# "abc" versus "abc": identical, so both routines report equality.

            lea         p4, %rsi
            lea         p4, %rdi
            call        l1818_stringCmp2
            mov         %rax, -8(%rbp)
            lea         p4, %rsi
            lea         p4, %rdi
            call        l1818_stringCaseCmp
            mov         %rax, %rcx
            mov         -8(%rbp), %rax
            xor         %r8d, %r8d
            xor         %r9d, %r9d
            lea         sABCLow, %rdi
            lea         sABCLow, %rsi
            call        l1818_report

# "Zebra" versus "apple": the plain compare says -1 because 'Z' < 'a', the
# folding compare says +1 because 'z' > 'a'.  The sign flips.

            lea         p5, %rsi
            lea         p6, %rdi
            call        l1818_stringCmp2
            mov         %rax, -8(%rbp)
            lea         p5, %rsi
            lea         p6, %rdi
            call        l1818_stringCaseCmp
            mov         %rax, %rcx
            mov         -8(%rbp), %rax
            mov         $-1, %r8
            mov         $1, %r9
            lea         sZebra, %rdi
            lea         sApple, %rsi
            call        l1818_report

# "abc" versus "ABC": the reverse of test two for the plain compare.

            lea         p4, %rsi
            lea         p3, %rdi
            call        l1818_stringCmp2
            mov         %rax, -8(%rbp)
            lea         p4, %rsi
            lea         p3, %rdi
            call        l1818_stringCaseCmp
            mov         %rax, %rcx
            mov         -8(%rbp), %rax
            mov         $1, %r8
            xor         %r9d, %r9d
            lea         sABCLow, %rdi
            lea         sABC, %rsi
            call        l1818_report

            leave
            ret
