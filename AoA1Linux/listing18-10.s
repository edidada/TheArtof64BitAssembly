# Listing 18-10
#
# findChar and findLastChar: locate the first/last occurrence of a
# character in a string.  Each function comes in a byte-at-a-time version
# and an SSE2 version that compares 16 bytes at a time with pcmpeqb and
# reduces the result with pmovmskb.
#
# findCharN / findLastCharN:
#   %rsi = string descriptor, %dl = character to search for.
#   Returns the character's index in RAX, or -1 when it is not present.
#
#   $gcc -o listing18-10 -fno-pie -no-pie c.cpp listing18-10.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-10"
fmtLine:    .asciz      "%-12s('%s','%c') = %lld  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameFC1:    .asciz      "findChar1"
nameFC2:    .asciz      "findChar2"
nameFLC1:   .asciz      "findLastChar1"
nameFLC2:   .asciz      "findLastChar2"

            .data
            .balign 8
src:        .quad       32, 13, srcBuf
srcBuf:     .asciz      "Hello, World!"
            .fill       18, 1, 0

            .text
            .extern     printf

# Print one test line and compare the result with the expected value:
#
#   %rdi = name, %rsi = string, %edx = character
#   %rax = result, %rcx = expected result

reportChar:
            sub         $8, %rsp
            mov         %rax, %r10
            lea         failStr, %r9
            cmpq        %rcx, %r10
            je          1f
            lea         okStr, %r9
1:          mov         %edx, %eax
            mov         %rsi, %rdx
            mov         %eax, %ecx
            mov         %r10, %r8
            mov         %rdi, %rsi
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# findChar1: byte-at-a-time forward scan.

findChar1:
            mov         16(%rsi), %r8       # character buffer
            mov         8(%rsi), %rcx       # string length
            xor         %rax, %rax
1:          cmpq        %rcx, %rax
            jae         2f
            movzbl      (%r8,%rax), %r9d
            cmpb        %dl, %r9b
            je          3f
            inc         %rax
            jmp         1b
2:          mov         $-1, %rax
3:          ret

# findChar2: SSE2 scan, 16 bytes per iteration, then a scalar tail.

findChar2:
            mov         16(%rsi), %r8       # character buffer
            mov         8(%rsi), %rcx       # string length
            movzbl      %dl, %eax
            movd        %eax, %xmm0
            punpcklbw   %xmm0, %xmm0
            punpcklwd   %xmm0, %xmm0
            pshufd      $0, %xmm0, %xmm0   # broadcast the character
            xor         %eax, %eax
1:          lea         16(%rax), %r9
            cmpq        %rcx, %r9
            ja          4f                  # fewer than 16 bytes remain
            movdqu      (%r8,%rax), %xmm1
            pcmpeqb     %xmm0, %xmm1
            pmovmskb    %xmm1, %r9d
            test        %r9d, %r9d
            jnz         2f
            add         $16, %rax
            jmp         1b
2:          bsf         %r9d, %r9d
            add         %r9, %rax
            ret
4:          cmpq        %rcx, %rax
            jae         3f
            movzbl      (%r8,%rax), %r9d
            cmpb        %dl, %r9b
            je          5f
            inc         %rax
            jmp         4b
3:          mov         $-1, %rax
5:          ret

# findLastChar1: byte-at-a-time backward scan.

findLastChar1:
            mov         16(%rsi), %r8
            mov         8(%rsi), %rcx
            test        %rcx, %rcx
            jz          2f
            mov         %rcx, %rax
            dec         %rax
1:          movzbl      (%r8,%rax), %r9d
            cmpb        %dl, %r9b
            je          3f
            test        %rax, %rax
            jz          2f
            dec         %rax
            jmp         1b
2:          mov         $-1, %rax
3:          ret

# findLastChar2: SSE2 forward scan that remembers the last match in each
# block, so it can report the final occurrence.

findLastChar2:
            mov         16(%rsi), %r8
            mov         8(%rsi), %rcx
            movzbl      %dl, %eax
            movd        %eax, %xmm0
            punpcklbw   %xmm0, %xmm0
            punpcklwd   %xmm0, %xmm0
            pshufd      $0, %xmm0, %xmm0
            mov         $-1, %r11           # last match so far
            xor         %eax, %eax
1:          lea         16(%rax), %r9
            cmpq        %rcx, %r9
            ja          4f
            movdqu      (%r8,%rax), %xmm1
            pcmpeqb     %xmm0, %xmm1
            pmovmskb    %xmm1, %r9d
            test        %r9d, %r9d
            jz          2f
            bsr         %r9d, %r9d         # highest match in this block
            lea         (%rax,%r9), %r11
2:          add         $16, %rax
            jmp         1b
4:          cmpq        %rcx, %rax
            jae         3f
            movzbl      (%r8,%rax), %r9d
            cmpb        %dl, %r9b
            jne         5f
            mov         %rax, %r11
5:          inc         %rax
            jmp         4b
3:          mov         %r11, %rax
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

# The first 'o' is at index 4 of "Hello, World!":

            lea         src, %rsi
            mov         $'o', %edx
            call        findChar1
            mov         $4, %rcx
            lea         nameFC1, %rdi
            lea         srcBuf, %rsi
            mov         $'o', %edx
            call        reportChar

            lea         src, %rsi
            mov         $'o', %edx
            call        findChar2
            mov         $4, %rcx
            lea         nameFC2, %rdi
            lea         srcBuf, %rsi
            mov         $'o', %edx
            call        reportChar

# There is no 'z' in the string:

            lea         src, %rsi
            mov         $'z', %edx
            call        findChar1
            mov         $-1, %rcx
            lea         nameFC1, %rdi
            lea         srcBuf, %rsi
            mov         $'z', %edx
            call        reportChar

# The first 'l' is at index 2:

            lea         src, %rsi
            mov         $'l', %edx
            call        findChar2
            mov         $2, %rcx
            lea         nameFC2, %rdi
            lea         srcBuf, %rsi
            mov         $'l', %edx
            call        reportChar

# The last 'o' is at index 8:

            lea         src, %rsi
            mov         $'o', %edx
            call        findLastChar1
            mov         $8, %rcx
            lea         nameFLC1, %rdi
            lea         srcBuf, %rsi
            mov         $'o', %edx
            call        reportChar

            lea         src, %rsi
            mov         $'o', %edx
            call        findLastChar2
            mov         $8, %rcx
            lea         nameFLC2, %rdi
            lea         srcBuf, %rsi
            mov         $'o', %edx
            call        reportChar

# The last 'H' is at index 0:

            lea         src, %rsi
            mov         $'H', %edx
            call        findLastChar2
            mov         $0, %rcx
            lea         nameFLC2, %rdi
            lea         srcBuf, %rsi
            mov         $'H', %edx
            call        reportChar

# The last 'z' does not exist:

            lea         src, %rsi
            mov         $'z', %edx
            call        findLastChar1
            mov         $-1, %rcx
            lea         nameFLC1, %rdi
            lea         srcBuf, %rsi
            mov         $'z', %edx
            call        reportChar

            leave
            ret