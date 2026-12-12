# Listing 19-7
#
# csetToPCset: convert a 256-bit character set (cset) into the parameterized
# character set (pcset) that the SSE4.2 string instructions understand.
#
# A pcset holds two 16-byte strings:
#
#   anyStr    up to 16 individual characters, one byte each
#   rangeStr  up to 8 ranges, each range a (first, last) byte pair
#
# The layout used here is:
#
#   +0   anyStr[16]
#   +16  rangeStr[16]
#   +32  anyLen   (long)
#   +36  rangeLen (long, in bytes)
#   +40  chars    (long, characters represented by the set)
#
# Every run of set characters becomes one (first, last) pair in rangeStr,
# so a one-character run becomes a degenerate range with first == last,
# exactly as the book's csetToRange emits it.  When rangeStr is already
# full (8 ranges), a one-character run is placed in anyStr instead.  A
# longer run that does not fit is still counted in "chars" but cannot be
# described.
#
#   $gcc -o listing19-7 -fno-pie -no-pie c.cpp listing19-7.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-7"
fmtAny:     .asciz      "%-10s anyStr='%.*s' (%d)\n"
fmtRanges:  .asciz      "%-10s ranges='%s' (%d ranges) chars=%d\n"
nameEvery:  .asciz      "ACEGIKMO"
namePlus:   .asciz      "ACEGIKMOQ"
nameAlnum:  .asciz      "alnum"

            .data
            .balign 16
csetEvery:  .fill       32, 1, 0
csetPlus:   .fill       32, 1, 0
csetAlnum:  .fill       32, 1, 0

            .balign 16
pcEvery:    .fill       48, 1, 0
pcPlus:     .fill       48, 1, 0
pcAlnum:    .fill       48, 1, 0

rangeDesc:  .fill       128, 1, 0

            .text
            .extern     printf

# l197_addRange: mark every character in the inclusive range first..last.
#
#   %rdi = cset, %esi = first character code, %edx = last character code.

l197_addRange:
            mov         %esi, %eax
1:          btsq        %rax, (%rdi)
            inc         %eax
            cmp         %edx, %eax
            jbe         1b
            ret

# l197_addStep: mark first, first+step, ... up to and including last.
#
#   %rdi = cset, %esi = first, %edx = last, %ecx = step.

l197_addStep:
            mov         %esi, %eax
1:          btsq        %rax, (%rdi)
            add         %ecx, %eax
            cmp         %edx, %eax
            jbe         1b
            ret

# l197_csetToPCset: build the parameterized set.
#
#   %rdi = pcset, %rsi = cset.

l197_csetToPCset:
            push        %rbx
            push        %r12
            push        %r13
            push        %r14
            push        %r15
            mov         %rdi, %r12
            mov         %rsi, %r13

# Clear all 48 bytes of the pcset:

            xor         %eax, %eax
            movq        %rax, 0(%r12)
            movq        %rax, 8(%r12)
            movq        %rax, 16(%r12)
            movq        %rax, 24(%r12)
            movq        %rax, 32(%r12)
            movq        %rax, 40(%r12)

            xor         %ebx, %ebx          # current character
1:          cmpq        $256, %rbx
            jae         9f
            btq         %rbx, (%r13)
            jnc         8f

# Found the start of a run.  Advance until the run ends:

            mov         %rbx, %r14          # first character of the run
            mov         %rbx, %r15
2:          inc         %r15
            cmpq        $256, %r15
            jae         3f
            btq         %r15, (%r13)
            jc          2b
3:          dec         %r15               # last character of the run

# Count the characters in the run:

            mov         %r15, %rax
            sub         %r14, %rax
            inc         %rax
            addq        %rax, 40(%r12)

# Prefer a range pair whenever rangeStr still has room:

            movl        36(%r12), %ecx
            cmp         $16, %ecx
            jae         4f
            movb        %r14b, 16(%r12,%rcx)
            inc         %ecx
            movb        %r15b, 16(%r12,%rcx)
            inc         %ecx
            movl        %ecx, 36(%r12)
            jmp         7f

# rangeStr is full.  A one-character run can still go to anyStr:

4:          cmpq        %r14, %r15
            jne         7f
            movl        32(%r12), %ecx
            cmp         $16, %ecx
            jae         7f
            movb        %r14b, (%r12,%rcx)
            inc         %ecx
            movl        %ecx, 32(%r12)

7:          lea         1(%r15), %rbx
            jmp         1b
8:          inc         %rbx
            jmp         1b
9:          pop         %r15
            pop         %r14
            pop         %r13
            pop         %r12
            pop         %rbx
            ret

# l197_expand: write the rangeStr pairs as "X-Y X-Y ..." text.
#
#   %rdi = pcset, %rsi = destination.

l197_expand:
            xor         %eax, %eax          # pair index
            xor         %r8, %r8            # output index
            movl        36(%rdi), %r9d
            shr         $1, %r9d            # number of pairs
1:          cmp         %r9d, %eax
            jae         2f
            mov         %eax, %r10d
            shl         $1, %r10d           # byte offset of the pair
            movzbl      16(%rdi,%r10), %ecx
            movb        %cl, (%rsi,%r8)
            inc         %r8
            movb        $0x2d, (%rsi,%r8)   # '-'
            inc         %r8
            movzbl      17(%rdi,%r10), %ecx
            movb        %cl, (%rsi,%r8)
            inc         %r8
            movb        $0x20, (%rsi,%r8)   # ' '
            inc         %r8
            inc         %eax
            jmp         1b
2:          movb        $0, (%rsi,%r8)
            test        %r8, %r8
            jz          3f
            movb        $0, -1(%rsi,%r8)
3:          ret

# l197_show: print the two pcset strings and the character count.
#
#   %rdi = set name, %rsi = pcset.

l197_show:
            push        %r12
            push        %r13
            sub         $8, %rsp
            mov         %rdi, %r12
            mov         %rsi, %r13
            mov         %r13, %rdi
            lea         rangeDesc, %rsi
            call        l197_expand

            lea         fmtAny, %rdi
            mov         %r12, %rsi
            movl        32(%r13), %edx
            mov         %r13, %rcx
            movl        32(%r13), %r8d
            mov         $0, %al
            call        printf

            lea         fmtRanges, %rdi
            mov         %r12, %rsi
            lea         rangeDesc, %rdx
            movl        36(%r13), %ecx
            shr         $1, %ecx
            movl        40(%r13), %r8d
            mov         $0, %al
            call        printf
            add         $8, %rsp
            pop         %r13
            pop         %r12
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

# "ACEGIKMO" has a character code spacing of two, so each character is a
# one-character run.  Eight degenerate ranges exactly fill rangeStr:

            lea         csetEvery, %rdi
            mov         $0x41, %esi
            mov         $0x4f, %edx
            mov         $2, %ecx
            call        l197_addStep

            lea         pcEvery, %rdi
            lea         csetEvery, %rsi
            call        l197_csetToPCset

            lea         nameEvery, %rdi
            lea         pcEvery, %rsi
            call        l197_show

# A ninth isolated character no longer fits in rangeStr, so it spills into
# anyStr:

            lea         csetPlus, %rdi
            mov         $0x41, %esi
            mov         $0x51, %edx
            mov         $2, %ecx
            call        l197_addStep

            lea         pcPlus, %rdi
            lea         csetPlus, %rsi
            call        l197_csetToPCset

            lea         namePlus, %rdi
            lea         pcPlus, %rsi
            call        l197_show

# The alphanumeric set consists of three real ranges, so rangeStr holds
# them and anyStr stays empty:

            lea         csetAlnum, %rdi
            mov         $0x30, %esi
            mov         $0x39, %edx
            call        l197_addRange
            lea         csetAlnum, %rdi
            mov         $0x41, %esi
            mov         $0x5a, %edx
            call        l197_addRange
            lea         csetAlnum, %rdi
            mov         $0x61, %esi
            mov         $0x7a, %edx
            call        l197_addRange

            lea         pcAlnum, %rdi
            lea         csetAlnum, %rsi
            call        l197_csetToPCset

            lea         nameAlnum, %rdi
            lea         pcAlnum, %rsi
            call        l197_show

            leave
            ret