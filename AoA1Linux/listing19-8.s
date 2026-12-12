# Listing 19-8
#
# Fast character set scanning with SSE4.2 pcmpistri in ranges mode.
#
# l198_skipScalar: %rdi = zero-terminated text, %rsi = cset.
#   Returns the offset of the first character in the set, or -1 when the
#   text contains no such character.
#
# l198_skipFast: %rdi = zero-terminated text (at most 15 characters),
#   %rsi = 16-byte ranges string.  Returns the same value as the scalar
#   version.  Requires SSE4.2.
#
# pcmpistri is written "pcmpistri $imm, %xmm_src2, %xmm_src1" in Gas.
# The middle operand (%xmm0 here) holds the 16-byte text block being
# scanned, the last operand (%xmm1 here) holds the ranges, and %ecx
# receives an index into the text.  imm = 0x04 selects unsigned bytes
# (bits 1:0 = 00), ranges mode (bits 3:2 = 01), positive polarity
# (bits 5:4 = 00) and the least significant index (bit 6 = 0).  CF is
# set when a character inside a range was found; with no match %ecx is
# 16, which this code maps to -1.
#
# The CPU is probed with CPUID leaf 1, ECX bit 20 (SSE4.2).  When the bit
# is clear only the scalar version runs.
#
#   $gcc -o listing19-8 -fno-pie -no-pie c.cpp listing19-8.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-8"
fmtBoth:    .asciz      "%-10s scalar=%2d fast=%2d %s\n"
fmtScalar:  .asciz      "%-10s scalar=%2d (SSE4.2 not available)\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameT1:     .asciz      "digits+M"
nameT2:     .asciz      "digits"
nameT3:     .asciz      "ACE"

            .data
            .balign 16
scanSet:    .fill       32, 1, 0

# Ranges for the set {A,C,E,G,I,K,M,O}.  Every character is isolated, so
# each range is degenerate (first == last), the same form the book's
# csetToRange uses for a one-character run.  Eight pairs fill all 16 bytes
# and the range string needs no terminating zero:

            .balign 16
rangeSet:   .byte       0x41, 0x41, 0x43, 0x43
            .byte       0x45, 0x45, 0x47, 0x47
            .byte       0x49, 0x49, 0x4b, 0x4b
            .byte       0x4d, 0x4d, 0x4f, 0x4f

            .balign 16
text1:      .asciz      "1234567M"
            .fill       7, 1, 0
text2:      .asciz      "123456789"
            .fill       6, 1, 0
text3:      .asciz      "ACE"
            .fill       12, 1, 0

            .balign 8
testNames:  .quad       nameT1, nameT2, nameT3
testTexts:  .quad       text1, text2, text3

            .text
            .extern     printf

# l198_addStep: mark first, first+step, ... up to and including last.
#
#   %rdi = cset, %esi = first, %edx = last, %ecx = step.

l198_addStep:
            mov         %esi, %eax
1:          btsq        %rax, (%rdi)
            add         %ecx, %eax
            cmp         %edx, %eax
            jbe         1b
            ret

# l198_skipScalar: BT-based scan of the set.
#
#   %rdi = text, %rsi = cset, returns the index or -1 in %rax.

l198_skipScalar:
            xor         %eax, %eax
1:          movzbl      (%rdi,%rax), %ecx
            test        %cl, %cl
            jz          3f
            btq         %rcx, (%rsi)
            jc          2f
            inc         %rax
            jmp         1b
2:          ret
3:          mov         $-1, %eax
            ret

# l198_skipFast: pcmpistri ranges-mode scan.
#
#   %rdi = text, %rsi = range string, returns the index or -1 in %rax.

l198_skipFast:
            movdqu      (%rdi), %xmm0       # 16 bytes of text to scan
            movdqa      (%rsi), %xmm1       # the ranges
            pcmpistri   $0x04, %xmm0, %xmm1
            jnc         1f
            mov         %ecx, %eax
            ret
1:          mov         $-1, %eax
            ret

# l198_show: print both results and compare them.
#
#   %rdi = test name, %esi = scalar result, %edx = fast result.

l198_show:
            sub         $8, %rsp
            lea         failStr, %r8
            cmp         %edx, %esi
            jne         1f
            lea         okStr, %r8
1:          mov         %edx, %ecx
            mov         %esi, %edx
            mov         %rdi, %rsi
            lea         fmtBoth, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l198_showScalar: print the scalar result when SSE4.2 is unavailable.
#
#   %rdi = test name, %esi = scalar result.

l198_showScalar:
            sub         $8, %rsp
            mov         %esi, %edx
            mov         %rdi, %rsi
            lea         fmtScalar, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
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

# CPUID leaf 1, ECX bit 20 tells whether SSE4.2 is present:

            push        %rbx
            mov         $1, %eax
            cpuid
            test        $0x100000, %ecx
            setnz       %al
            movzbl      %al, %eax
            mov         %eax, -4(%rbp)
            pop         %rbx

# Build the scalar cset {A,C,E,G,I,K,M,O}:

            lea         scanSet, %rdi
            mov         $0x41, %esi
            mov         $0x4f, %edx
            mov         $2, %ecx
            call        l198_addStep

# Run each test string through both versions.  The loop index lives in
# the frame because printf clobbers every volatile register:

            movl        $0, -8(%rbp)
1:          cmpl        $3, -8(%rbp)
            jae         9f

            movslq      -8(%rbp), %rcx
            lea         testTexts, %rax
            mov         (%rax,%rcx,8), %rdi
            lea         scanSet, %rsi
            call        l198_skipScalar
            mov         %eax, -12(%rbp)

            cmpl        $0, -4(%rbp)
            je          2f

            movslq      -8(%rbp), %rcx
            lea         testTexts, %rax
            mov         (%rax,%rcx,8), %rdi
            lea         rangeSet, %rsi
            call        l198_skipFast
            mov         %eax, -16(%rbp)

            movslq      -8(%rbp), %rcx
            lea         testNames, %rax
            mov         (%rax,%rcx,8), %rdi
            mov         -12(%rbp), %esi
            mov         -16(%rbp), %edx
            call        l198_show
            jmp         8f

2:          movslq      -8(%rbp), %rcx
            lea         testNames, %rax
            mov         (%rax,%rcx,8), %rdi
            mov         -12(%rbp), %esi
            call        l198_showScalar

8:          incl        -8(%rbp)
            jmp         1b

9:          leave
            ret