# Listing 18-5
#
# Four versions of stringCmp: an indexed byte loop, "repe cmpsb", a pointer
# walk, and an eight-byte comparison on big-endian words.  A descriptor is
# three quadwords: maxLen, the current length, and a pointer to the buffer.
#
# l185_stringCmpN: %rsi = first descriptor, %rdi = second descriptor.
# Returns %rax = -1 (first < second), 0 (equal), or +1 (first > second).
# The scan stops at the first differing byte; when one string is a prefix
# of the other the shorter string compares less.
#
# All four versions run over the same pairs and print -1/0/+1 next to the
# expected value, so a disagreement shows up as FAIL.
#
#   $gcc -o listing18-5 -fno-pie -no-pie c.cpp listing18-5.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-5"
fmtLine:    .asciz      "%-10s('%s','%s') = %lld  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameCmp1:   .asciz      "stringCmp1"
nameCmp2:   .asciz      "stringCmp2"
nameCmp3:   .asciz      "stringCmp3"
nameCmp4:   .asciz      "stringCmp4"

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

l185_report:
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

# stringCmp1: indexed byte loop over the shorter length.

l185_stringCmp1:
            mov         8(%rsi), %rcx       # first length
            mov         8(%rdi), %rdx       # second length
            mov         16(%rsi), %r8
            mov         16(%rdi), %r9
            mov         %rcx, %r10
            cmpq        %rdx, %r10
            jbe         1f
            mov         %rdx, %r10          # r10 = shorter length
1:          xor         %r11, %r11
2:          cmpq        %r10, %r11
            jae         3f
            movzbl      (%r8,%r11), %eax
            movzbl      (%r9,%r11), %edi
            cmpl        %edi, %eax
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

# stringCmp2: "repe cmpsb" over the shorter length.

l185_stringCmp2:
            mov         8(%rsi), %r11       # first length
            mov         8(%rdi), %rdx       # second length
            mov         %r11, %rcx
            cmpq        %rdx, %rcx
            jbe         1f
            mov         %rdx, %rcx          # rcx = shorter length
1:          mov         16(%rsi), %r8
            mov         16(%rdi), %r9
            test        %rcx, %rcx
            jz          2f
            mov         %r8, %rsi
            mov         %r9, %rdi
            cld
            repe cmpsb
            jne         3f
2:          cmpq        %rdx, %r11
            jb          4f
            ja          5f
            xor         %eax, %eax
            ret
3:          ja          5f
            jmp         4f
4:          mov         $-1, %rax
            ret
5:          mov         $1, %rax
            ret

# stringCmp3: pointer walk, one byte per iteration.

l185_stringCmp3:
            mov         8(%rsi), %r11       # first length
            mov         8(%rdi), %rdx       # second length
            mov         16(%rsi), %r8
            mov         16(%rdi), %r9
            mov         %r11, %rcx
            cmpq        %rdx, %rcx
            jbe         1f
            mov         %rdx, %rcx          # rcx = shorter length
1:          test        %rcx, %rcx
            jz          4f
2:          movzbl      (%r8), %eax
            movzbl      (%r9), %r10d
            cmpl        %r10d, %eax
            jb          5f
            ja          6f
            inc         %r8
            inc         %r9
            dec         %rcx
            jnz         2b
4:          cmpq        %rdx, %r11
            jb          5f
            ja          6f
            xor         %eax, %eax
            ret
5:          mov         $-1, %rax
            ret
6:          mov         $1, %rax
            ret

# stringCmp4: eight-byte words compared as big-endian values.

l185_stringCmp4:
            mov         8(%rsi), %r11       # first length
            mov         8(%rdi), %rdx       # second length
            mov         16(%rsi), %r8
            mov         16(%rdi), %r9
            mov         %r11, %rcx
            cmpq        %rdx, %rcx
            jbe         1f
            mov         %rdx, %rcx          # rcx = shorter length
1:          xor         %r10, %r10          # byte index
2:          mov         %rcx, %rax
            sub         %r10, %rax
            cmpq        $8, %rax
            jb          4f                  # fewer than eight bytes left
            mov         (%r8,%r10), %rax
            mov         (%r9,%r10), %rsi
            bswap       %rax                # high byte first, like a string
            bswap       %rsi
            cmpq        %rsi, %rax
            jb          5f
            ja          6f
            add         $8, %r10
            jmp         2b
4:          cmpq        %rcx, %r10
            jae         7f
            movzbl      (%r8,%r10), %eax
            movzbl      (%r9,%r10), %edi
            cmpl        %edi, %eax
            jb          5f
            ja          6f
            inc         %r10
            jmp         4b
7:          cmpq        %rdx, %r11
            jb          5f
            ja          6f
            xor         %eax, %eax
            ret
5:          mov         $-1, %rax
            ret
6:          mov         $1, %rax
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

# "apple" compared with "apple" is equal: all four versions return 0.

            lea         aDesc, %rsi
            lea         bDesc, %rdi
            call        l185_stringCmp1
            mov         %eax, %ecx
            lea         nameCmp1, %rdi
            lea         aBuf, %rsi
            lea         bBuf, %rdx
            mov         $0, %r8d
            call        l185_report

            lea         aDesc, %rsi
            lea         bDesc, %rdi
            call        l185_stringCmp2
            mov         %eax, %ecx
            lea         nameCmp2, %rdi
            lea         aBuf, %rsi
            lea         bBuf, %rdx
            mov         $0, %r8d
            call        l185_report

            lea         aDesc, %rsi
            lea         bDesc, %rdi
            call        l185_stringCmp3
            mov         %eax, %ecx
            lea         nameCmp3, %rdi
            lea         aBuf, %rsi
            lea         bBuf, %rdx
            mov         $0, %r8d
            call        l185_report

            lea         aDesc, %rsi
            lea         bDesc, %rdi
            call        l185_stringCmp4
            mov         %eax, %ecx
            lea         nameCmp4, %rdi
            lea         aBuf, %rsi
            lea         bBuf, %rdx
            mov         $0, %r8d
            call        l185_report

# "apple" compared with "banana" is less: -1.

            lea         aDesc, %rsi
            lea         cDesc, %rdi
            call        l185_stringCmp1
            mov         %eax, %ecx
            lea         nameCmp1, %rdi
            lea         aBuf, %rsi
            lea         cBuf, %rdx
            mov         $-1, %r8d
            call        l185_report

            lea         aDesc, %rsi
            lea         cDesc, %rdi
            call        l185_stringCmp2
            mov         %eax, %ecx
            lea         nameCmp2, %rdi
            lea         aBuf, %rsi
            lea         cBuf, %rdx
            mov         $-1, %r8d
            call        l185_report

            lea         aDesc, %rsi
            lea         cDesc, %rdi
            call        l185_stringCmp3
            mov         %eax, %ecx
            lea         nameCmp3, %rdi
            lea         aBuf, %rsi
            lea         cBuf, %rdx
            mov         $-1, %r8d
            call        l185_report

            lea         aDesc, %rsi
            lea         cDesc, %rdi
            call        l185_stringCmp4
            mov         %eax, %ecx
            lea         nameCmp4, %rdi
            lea         aBuf, %rsi
            lea         cBuf, %rdx
            mov         $-1, %r8d
            call        l185_report

# "banana" compared with "apple" is greater: +1.

            lea         cDesc, %rsi
            lea         aDesc, %rdi
            call        l185_stringCmp1
            mov         %eax, %ecx
            lea         nameCmp1, %rdi
            lea         cBuf, %rsi
            lea         aBuf, %rdx
            mov         $1, %r8d
            call        l185_report

            lea         cDesc, %rsi
            lea         aDesc, %rdi
            call        l185_stringCmp2
            mov         %eax, %ecx
            lea         nameCmp2, %rdi
            lea         cBuf, %rsi
            lea         aBuf, %rdx
            mov         $1, %r8d
            call        l185_report

            lea         cDesc, %rsi
            lea         aDesc, %rdi
            call        l185_stringCmp3
            mov         %eax, %ecx
            lea         nameCmp3, %rdi
            lea         cBuf, %rsi
            lea         aBuf, %rdx
            mov         $1, %r8d
            call        l185_report

            lea         cDesc, %rsi
            lea         aDesc, %rdi
            call        l185_stringCmp4
            mov         %eax, %ecx
            lea         nameCmp4, %rdi
            lea         cBuf, %rsi
            lea         aBuf, %rdx
            mov         $1, %r8d
            call        l185_report

            leave
            ret