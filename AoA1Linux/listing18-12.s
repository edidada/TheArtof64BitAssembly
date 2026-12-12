# Listing 18-12
#
# skipChars and skipToChar scan a string for the first character that is
# outside (skipChars) or inside (skipToChar) a set of characters.  Three
# implementations are shown:
#
#   version 1  byte-at-a-time scan of the set for each character
#   version 2  SSE4.2 pcmpistri over 16-byte blocks, scalar tail
#   version 3  256-byte lookup table built from the set
#
# skipCharsN / skipToCharN:
#   %rsi = string descriptor, %rax = start offset, %rdi = zero-terminated
#   set string (version 3 takes the table in %rdx instead).
#   skipChars returns the first index whose character is not in the set;
#   skipToChar returns the first index whose character is in the set.  Both
#   return the string length when no such character exists, or -1 when the
#   start offset is beyond the end of the string.
#
#   $gcc -o listing18-12 -fno-pie -no-pie c.cpp listing18-12.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-12"
fmtLine:    .asciz      "%s('%s', start=%llu) = %lld  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameSC1:    .asciz      "skipChars1"
nameSC2:    .asciz      "skipChars2"
nameSC3:    .asciz      "skipChars3"
nameST1:    .asciz      "skipToChar1"
nameST2:    .asciz      "skipToChar2"
nameST3:    .asciz      "skipToChar3"
msgNoSSE42: .asciz      "CPU does not support SSE4.2, pcmpistri tests skipped\n"

            .data
            .balign 8
s1:         .quad       16, 9, s1Buf
s1Buf:      .asciz      "   abc123"
            .fill       6, 1, 0

s2:         .quad       16, 6, s2Buf
s2Buf:      .asciz      "a1b2c3"
            .fill       9, 1, 0

s3:         .quad       16, 4, s3Buf
s3Buf:      .asciz      "aaaa"
            .fill       11, 1, 0

s4:         .quad       32, 23, s4Buf
s4Buf:      .fill       20, 1, 32
            .asciz      "xyz"
            .fill       8, 1, 0

s5:         .quad       32, 26, s5Buf
s5Buf:      .asciz      "abc1defghijklmnopqrstuvwxyz"
            .fill       5, 1, 0

# Character sets padded to 16 bytes so a block load is always in bounds:

            .balign 16
setSpace:   .asciz      " "
            .fill       14, 1, 0

setDigit:   .asciz      "0123456789"
            .fill       5, 1, 0

setA:       .asciz      "a"
            .fill       14, 1, 0

            .balign 16
setTable:   .fill       256, 1, 0

            .text
            .extern     printf

# Print one test line and compare with the expected result:
#
#   %rdi = name, %rsi = set string, %rdx = start offset
#   %rax = result, %rcx = expected result

reportSkip:
            sub         $8, %rsp
            mov         %rax, %r10
            lea         failStr, %r9
            cmpq        %rcx, %r10
            je          1f
            lea         okStr, %r9
1:          mov         %rdx, %rcx
            mov         %r10, %r8
            mov         %rsi, %rdx
            mov         %rdi, %rsi
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# buildSetTable: clear the 256-byte table and mark every character that
# appears in the zero-terminated set string.
#
#   %rdi = set string, %rsi = table

buildSetTable:
            push        %rdi
            push        %rsi
            mov         %rsi, %rdi
            mov         $256, %ecx
            xor         %eax, %eax
            rep stosb
            pop         %rsi
            pop         %rdi
1:          movzbl      (%rdi), %eax
            test        %al, %al
            jz          2f
            movb        $1, (%rsi,%rax)
            inc         %rdi
            jmp         1b
2:          ret

# skipChars1: byte-at-a-time, scan the set for every character.

skipChars1:
            mov         8(%rsi), %rcx       # string length
            cmpq        %rcx, %rax
            ja          4f
            mov         16(%rsi), %r8
1:          cmpq        %rcx, %rax
            jae         5f
            movzbl      (%r8,%rax), %r9d
            mov         %rdi, %r10
2:          movzbl      (%r10), %r11d
            test        %r11b, %r11b
            jz          5f                  # not in the set: done
            cmpb        %r11b, %r9b
            je          3f
            inc         %r10
            jmp         2b
3:          inc         %rax
            jmp         1b
4:          mov         $-1, %rax
5:          ret

# skipToChar1: byte-at-a-time, stop at the first character in the set.

skipToChar1:
            mov         8(%rsi), %rcx
            cmpq        %rcx, %rax
            ja          4f
            mov         16(%rsi), %r8
1:          cmpq        %rcx, %rax
            jae         5f
            movzbl      (%r8,%rax), %r9d
            mov         %rdi, %r10
2:          movzbl      (%r10), %r11d
            test        %r11b, %r11b
            jz          3f                  # not in the set: keep looking
            cmpb        %r11b, %r9b
            je          5f
            inc         %r10
            jmp         2b
3:          inc         %rax
            jmp         1b
4:          mov         $-1, %rax
5:          ret

# skipChars2: SSE4.2.  Equal-any with negative polarity finds the first
# byte that is not a member of the set.  Only full blocks with no zero
# byte are handled here; the remainder is finished by a scalar loop.

skipChars2:
            mov         8(%rsi), %rcx
            cmpq        %rcx, %rax
            ja          6f
            mov         16(%rsi), %r8
            movdqu      (%rdi), %xmm1
1:          lea         16(%rax), %r9
            cmpq        %rcx, %r9
            ja          4f
            movdqu      (%r8,%rax), %xmm0
            pcmpistri   $0x10, %xmm0, %xmm1
            cmpq        $16, %rcx
            jne         2f
            add         $16, %rax
            mov         8(%rsi), %rcx
            jmp         1b
2:          add         %rcx, %rax
            ret
4:          cmpq        %rcx, %rax
            jae         5f
            movzbl      (%r8,%rax), %r9d
            mov         %rdi, %r10
7:          movzbl      (%r10), %r11d
            test        %r11b, %r11b
            jz          5f
            cmpb        %r11b, %r9b
            je          8f
            inc         %r10
            jmp         7b
8:          inc         %rax
            jmp         4b
5:          ret
6:          mov         $-1, %rax
            ret

# skipToChar2: SSE4.2.  Equal-any with positive polarity finds the first
# byte that is a member of the set.

skipToChar2:
            mov         8(%rsi), %rcx
            cmpq        %rcx, %rax
            ja          6f
            mov         16(%rsi), %r8
            movdqu      (%rdi), %xmm1
1:          lea         16(%rax), %r9
            cmpq        %rcx, %r9
            ja          4f
            movdqu      (%r8,%rax), %xmm0
            pcmpistri   $0x00, %xmm0, %xmm1
            cmpq        $16, %rcx
            jne         2f
            add         $16, %rax
            mov         8(%rsi), %rcx
            jmp         1b
2:          add         %rcx, %rax
            ret
4:          cmpq        %rcx, %rax
            jae         5f
            movzbl      (%r8,%rax), %r9d
            mov         %rdi, %r10
7:          movzbl      (%r10), %r11d
            test        %r11b, %r11b
            jz          8f
            cmpb        %r11b, %r9b
            je          5f
            inc         %r10
            jmp         7b
8:          inc         %rax
            jmp         4b
5:          ret
6:          mov         $-1, %rax
            ret

# skipChars3: table lookup.  %rdx = table, 1 marks a member of the set.

skipChars3:
            mov         8(%rsi), %rcx
            cmpq        %rcx, %rax
            ja          3f
            mov         16(%rsi), %r8
1:          cmpq        %rcx, %rax
            jae         4f
            movzbl      (%r8,%rax), %r9d
            cmpb        $0, (%rdx,%r9)
            je          4f
            inc         %rax
            jmp         1b
3:          mov         $-1, %rax
4:          ret

# skipToChar3: table lookup, stop at the first member of the set.

skipToChar3:
            mov         8(%rsi), %rcx
            cmpq        %rcx, %rax
            ja          3f
            mov         16(%rsi), %r8
1:          cmpq        %rcx, %rax
            jae         4f
            movzbl      (%r8,%rax), %r9d
            cmpb        $0, (%rdx,%r9)
            jne         4f
            inc         %rax
            jmp         1b
3:          mov         $-1, %rax
4:          ret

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

# Test for SSE4.2 (CPUID leaf 1, ECX bit 20):

            push        %rbx
            mov         $1, %eax
            cpuid
            test        $0x100000, %ecx
            setnz       %al
            movzbl      %al, %eax
            mov         %eax, -4(%rbp)
            pop         %rbx

# Skip the leading spaces of "   abc123":

            lea         s1, %rsi
            xor         %eax, %eax
            lea         setSpace, %rdi
            call        skipChars1
            mov         $3, %rcx
            lea         nameSC1, %rdi
            lea         setSpace, %rsi
            xor         %edx, %edx
            call        reportSkip

            cmpl        $0, -4(%rbp)
            je          1f
            lea         s1, %rsi
            xor         %eax, %eax
            lea         setSpace, %rdi
            call        skipChars2
            mov         $3, %rcx
            lea         nameSC2, %rdi
            lea         setSpace, %rsi
            xor         %edx, %edx
            call        reportSkip
1:
            lea         setSpace, %rdi
            lea         setTable, %rsi
            call        buildSetTable
            lea         s1, %rsi
            xor         %eax, %eax
            lea         setTable, %rdx
            call        skipChars3
            mov         $3, %rcx
            lea         nameSC3, %rdi
            lea         setSpace, %rsi
            xor         %edx, %edx
            call        reportSkip

# Skip to the first digit of "a1b2c3":

            lea         s2, %rsi
            xor         %eax, %eax
            lea         setDigit, %rdi
            call        skipToChar1
            mov         $1, %rcx
            lea         nameST1, %rdi
            lea         setDigit, %rsi
            xor         %edx, %edx
            call        reportSkip

            cmpl        $0, -4(%rbp)
            je          1f
            lea         s5, %rsi
            xor         %eax, %eax
            lea         setDigit, %rdi
            call        skipToChar2
            mov         $3, %rcx
            lea         nameST2, %rdi
            lea         setDigit, %rsi
            xor         %edx, %edx
            call        reportSkip
1:
            lea         setDigit, %rdi
            lea         setTable, %rsi
            call        buildSetTable
            lea         s2, %rsi
            xor         %eax, %eax
            lea         setTable, %rdx
            call        skipToChar3
            mov         $1, %rcx
            lea         nameST3, %rdi
            lea         setDigit, %rsi
            xor         %edx, %edx
            call        reportSkip

# Every character of "aaaa" is in the set, so skipChars returns the length:

            lea         s3, %rsi
            xor         %eax, %eax
            lea         setA, %rdi
            call        skipChars1
            mov         $4, %rcx
            lea         nameSC1, %rdi
            lea         setA, %rsi
            xor         %edx, %edx
            call        reportSkip

# s4 opens with 16 spaces, so pcmpistri walks one whole block and the
# scalar tail finds 'x' at offset 20:

            cmpl        $0, -4(%rbp)
            je          1f
            lea         s4, %rsi
            xor         %eax, %eax
            lea         setSpace, %rdi
            call        skipChars2
            mov         $20, %rcx
            lea         nameSC2, %rdi
            lea         setSpace, %rsi
            xor         %edx, %edx
            call        reportSkip

# s5 starts with 'a', so the very first block already reports offset 1:

            lea         s5, %rsi
            xor         %eax, %eax
            lea         setA, %rdi
            call        skipChars2
            mov         $1, %rcx
            lea         nameSC2, %rdi
            lea         setA, %rsi
            xor         %edx, %edx
            call        reportSkip
1:
# A start offset beyond the end of the string returns -1:

            cmpl        $0, -4(%rbp)
            je          2f
            lea         s2, %rsi
            mov         $99, %eax
            lea         setDigit, %rdi
            call        skipToChar2
            mov         $-1, %rcx
            lea         nameST2, %rdi
            lea         setDigit, %rsi
            mov         $99, %edx
            call        reportSkip
2:
            lea         setDigit, %rdi
            lea         setTable, %rsi
            call        buildSetTable
            lea         s2, %rsi
            mov         $99, %eax
            lea         setTable, %rdx
            call        skipToChar3
            mov         $-1, %rcx
            lea         nameST3, %rdi
            lea         setDigit, %rsi
            mov         $99, %edx
            call        reportSkip

# Tell the user when the SSE4.2 tests were skipped:

            cmpl        $0, -4(%rbp)
            jne         3f
            lea         msgNoSSE42, %rdi
            mov         $0, %al
            call        printf
3:
            leave
            ret