# Listing 18-11
#
# findStr and findLastStr search a haystack for a needle.  Each function
# comes in a byte-at-a-time version and a version that compares whole
# candidates with "repe cmpsb".
#
# findStrN / findLastStrN:
#   %rsi = haystack descriptor, %rdi = needle descriptor.
#   Returns the index of the first/last match, or -1 when there is no
#   match.  An empty needle matches at offset 0 (findStrN) or at the end
#   of the haystack (findLastStrN).
#
#   $gcc -o listing18-11 -fno-pie -no-pie c.cpp listing18-11.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-11"
fmtLine:    .asciz      "%-12s('%s','%s') = %lld  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameFS1:    .asciz      "findStr1"
nameFS2:    .asciz      "findStr2"
nameFLS1:   .asciz      "findLastStr1"
nameFLS2:   .asciz      "findLastStr2"

            .data
            .balign 8
hay:        .quad       64, 43, hayBuf
hayBuf:     .asciz      "the quick brown fox jumps over the lazy dog"
            .fill       20, 1, 0

nThe:       .quad       8, 3, nTheBuf
nTheBuf:    .asciz      "the"
            .fill       4, 1, 0

nFox:       .quad       8, 3, nFoxBuf
nFoxBuf:    .asciz      "fox"
            .fill       4, 1, 0

nCat:       .quad       8, 3, nCatBuf
nCatBuf:    .asciz      "cat"
            .fill       4, 1, 0

            .text
            .extern     printf

# Print one test line and compare with the expected result:
#
#   %rdi = name, %rsi = haystack, %rdx = needle
#   %rax = result, %rcx = expected result

reportStr:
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

# findStr1: byte-at-a-time comparison at every candidate start.

findStr1:
            mov         8(%rsi), %r8       # haystack length
            mov         8(%rdi), %r9       # needle length
            test        %r9, %r9
            jz          6f                  # empty needle
            cmpq        %r8, %r9
            ja          5f
            mov         16(%rsi), %r10
            mov         16(%rdi), %r11
            xor         %rax, %rax
1:          mov         %r8, %rcx
            sub         %r9, %rcx           # last possible start
            cmpq        %rcx, %rax
            ja          5f
            xor         %rdx, %rdx
2:          cmpq        %r9, %rdx
            jae         3f
            mov         %rax, %rcx
            add         %rdx, %rcx
            movzbl      (%r10,%rcx), %esi
            cmpb        (%r11,%rdx), %sil
            jne         4f
            inc         %rdx
            jmp         2b
3:          ret
4:          inc         %rax
            jmp         1b
5:          mov         $-1, %rax
            ret
6:          xor         %eax, %eax
            ret

# findStr2: each candidate is checked with "repe cmpsb".

findStr2:
            mov         8(%rsi), %r8
            mov         8(%rdi), %r9
            test        %r9, %r9
            jz          6f
            cmpq        %r8, %r9
            ja          5f
            mov         16(%rsi), %r10
            mov         16(%rdi), %r11
            sub         %r9, %r8            # last possible start
            xor         %rax, %rax
1:          cmpq        %r8, %rax
            ja          5f
            lea         (%r10,%rax), %rsi
            mov         %r11, %rdi
            mov         %r9, %rcx
            repe cmpsb
            je          3f
            inc         %rax
            jmp         1b
3:          ret
5:          mov         $-1, %rax
            ret
6:          xor         %eax, %eax
            ret

# findLastStr1: byte-at-a-time comparison, candidates scanned backwards.

findLastStr1:
            mov         8(%rsi), %r8
            mov         8(%rdi), %r9
            test        %r9, %r9
            jz          6f
            cmpq        %r8, %r9
            ja          5f
            mov         16(%rsi), %r10
            mov         16(%rdi), %r11
            mov         %r8, %rax
            sub         %r9, %rax           # last possible start
1:          xor         %rdx, %rdx
2:          cmpq        %r9, %rdx
            jae         3f
            mov         %rax, %rcx
            add         %rdx, %rcx
            movzbl      (%r10,%rcx), %esi
            cmpb        (%r11,%rdx), %sil
            jne         4f
            inc         %rdx
            jmp         2b
3:          ret
4:          test        %rax, %rax
            jz          5f
            dec         %rax
            jmp         1b
5:          mov         $-1, %rax
            ret
6:          mov         %r8, %rax
            ret

# findLastStr2: scan forward with "repe cmpsb" and remember the last match.

findLastStr2:
            mov         8(%rsi), %r8
            mov         8(%rdi), %r9
            test        %r9, %r9
            jz          6f
            cmpq        %r8, %r9
            ja          5f
            mov         16(%rsi), %r10
            mov         16(%rdi), %r11
            sub         %r9, %r8            # last possible start
            mov         $-1, %rdx           # last match so far
            xor         %rax, %rax
1:          cmpq        %r8, %rax
            ja          4f
            lea         (%r10,%rax), %rsi
            mov         %r11, %rdi
            mov         %r9, %rcx
            repe cmpsb
            jne         2f
            mov         %rax, %rdx
2:          inc         %rax
            jmp         1b
4:          mov         %rdx, %rax
            ret
5:          mov         $-1, %rax
            ret
6:          mov         %r8, %rax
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

# "the" is at offset 0:

            lea         hay, %rsi
            lea         nThe, %rdi
            call        findStr1
            mov         $0, %rcx
            lea         nameFS1, %rdi
            lea         hayBuf, %rsi
            lea         nTheBuf, %rdx
            call        reportStr

            lea         hay, %rsi
            lea         nThe, %rdi
            call        findStr2
            mov         $0, %rcx
            lea         nameFS2, %rdi
            lea         hayBuf, %rsi
            lea         nTheBuf, %rdx
            call        reportStr

# "fox" is at offset 16:

            lea         hay, %rsi
            lea         nFox, %rdi
            call        findStr1
            mov         $16, %rcx
            lea         nameFS1, %rdi
            lea         hayBuf, %rsi
            lea         nFoxBuf, %rdx
            call        reportStr

            lea         hay, %rsi
            lea         nFox, %rdi
            call        findStr2
            mov         $16, %rcx
            lea         nameFS2, %rdi
            lea         hayBuf, %rsi
            lea         nFoxBuf, %rdx
            call        reportStr

# "cat" is not present:

            lea         hay, %rsi
            lea         nCat, %rdi
            call        findStr1
            mov         $-1, %rcx
            lea         nameFS1, %rdi
            lea         hayBuf, %rsi
            lea         nCatBuf, %rdx
            call        reportStr

            lea         hay, %rsi
            lea         nCat, %rdi
            call        findStr2
            mov         $-1, %rcx
            lea         nameFS2, %rdi
            lea         hayBuf, %rsi
            lea         nCatBuf, %rdx
            call        reportStr

# The last "the" is at offset 31:

            lea         hay, %rsi
            lea         nThe, %rdi
            call        findLastStr1
            mov         $31, %rcx
            lea         nameFLS1, %rdi
            lea         hayBuf, %rsi
            lea         nTheBuf, %rdx
            call        reportStr

            lea         hay, %rsi
            lea         nThe, %rdi
            call        findLastStr2
            mov         $31, %rcx
            lea         nameFLS2, %rdi
            lea         hayBuf, %rsi
            lea         nTheBuf, %rdx
            call        reportStr

# The last "fox" is also at offset 16:

            lea         hay, %rsi
            lea         nFox, %rdi
            call        findLastStr1
            mov         $16, %rcx
            lea         nameFLS1, %rdi
            lea         hayBuf, %rsi
            lea         nFoxBuf, %rdx
            call        reportStr

            lea         hay, %rsi
            lea         nFox, %rdi
            call        findLastStr2
            mov         $16, %rcx
            lea         nameFLS2, %rdi
            lea         hayBuf, %rsi
            lea         nFoxBuf, %rdx
            call        reportStr

            leave
            ret