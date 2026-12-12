# Listing 18-2
#
# stringCmp: lexicographic comparison of two string descriptors, which is
# the comparison the chapter's string objects need.  A descriptor is three
# quadwords: maxLen, the current length, and a pointer to the buffer.
#
# l182_stringCmp: %rsi = first descriptor, %rdi = second descriptor.
# Returns %rax = -1 when the first string is less, 0 when both strings are
# equal, and +1 when the first string is greater.  The scan stops at the
# first differing byte; when one string is a prefix of the other, the
# shorter string compares less.  Every result is printed with its expected
# value so a wrong answer shows up as FAIL.
#
#   $gcc -o listing18-2 -fno-pie -no-pie c.cpp listing18-2.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-2"
fmtLine:    .asciz      "%-9s('%s','%s') = %lld  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameCmp:    .asciz      "stringCmp"

            .data
            .balign 8
aDesc:      .quad       16, 5, aBuf
aBuf:       .asciz      "apple"
            .fill       10, 1, 0

bDesc:      .quad       16, 5, bBuf
bBuf:       .asciz      "apple"
            .fill       10, 1, 0

cDesc:      .quad       16, 6, cBuf
cBuf:       .asciz      "banana"
            .fill       9, 1, 0

            .text
            .extern     printf

# Print one comparison line: both strings, the result, and OK/FAIL.
#
#   %rdi = name, %rsi = first string, %rdx = second string
#   %ecx = actual result, %r8d = expected result

l182_report:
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

# l182_stringCmp: %rsi = first, %rdi = second.  %rax = -1/0/1.

l182_stringCmp:
            mov         8(%rsi), %rcx       # first length
            mov         8(%rdi), %rdx       # second length
            mov         %rcx, %r8
            cmpq        %rdx, %r8
            jbe         1f
            mov         %rdx, %r8           # r8 = shorter length
1:          mov         16(%rsi), %r9       # first buffer
            mov         16(%rdi), %r10      # second buffer
            xor         %r11, %r11
2:          cmpq        %r8, %r11
            jae         3f
            movzbl      (%r9,%r11), %eax
            movzbl      (%r10,%r11), %esi
            cmpl        %esi, %eax
            jb          4f
            ja          5f
            inc         %r11
            jmp         2b
3:          cmpq        %rdx, %rcx
            jb          4f
            ja          5f
            xor         %eax, %eax
            ret
4:          mov         $-1, %rax
            ret
5:          mov         $1, %rax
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

# Equal strings: "apple" compared with "apple" is 0.

            lea         aDesc, %rsi
            lea         bDesc, %rdi
            call        l182_stringCmp
            mov         %eax, %ecx
            lea         nameCmp, %rdi
            mov         aDesc+16, %rsi
            mov         bDesc+16, %rdx
            mov         $0, %r8d
            call        l182_report

# Less than: "apple" compared with "banana" is -1.

            lea         aDesc, %rsi
            lea         cDesc, %rdi
            call        l182_stringCmp
            mov         %eax, %ecx
            lea         nameCmp, %rdi
            mov         aDesc+16, %rsi
            mov         cDesc+16, %rdx
            mov         $-1, %r8d
            call        l182_report

# Greater than: "banana" compared with "apple" is +1.

            lea         cDesc, %rsi
            lea         aDesc, %rdi
            call        l182_stringCmp
            mov         %eax, %ecx
            lea         nameCmp, %rdi
            mov         cDesc+16, %rsi
            mov         aDesc+16, %rdx
            mov         $1, %r8d
            call        l182_report

            leave
            ret