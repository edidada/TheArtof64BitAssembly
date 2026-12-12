# Listing 18-15
#
# stringTrim / deleteWS / deleteTrailingWS all edit a string descriptor in
# place.  A descriptor is three quadwords: maxLen, the current length, and a
# pointer to the character buffer.  Whitespace is space, tab (9), line feed
# (10) and carriage return (13).
#
# l1815_stringTrim:        remove leading and trailing whitespace.
# l1815_deleteWS:          remove every whitespace character.
# l1815_deleteTrailingWS:  remove trailing whitespace only.
#
# Every edited string is compared against a constant expected result, so a
# wrong trim shows up as FAIL on its line.
#
#   $gcc -o listing18-15 -fno-pie -no-pie c.cpp listing18-15.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-15"
fmtTrim:    .asciz      "%-18s[%s] = [%s]  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameTrim:   .asciz      "stringTrim"
nameDel:    .asciz      "deleteWS"
nameTrail:  .asciz      "deleteTrailingWS"

t1:         .asciz      "     abcdefg     "
t2:         .asciz      "abcdefg     "
t3:         .asciz      "     abcdefg"
t4:         .asciz      "          "
t5:         .ascii      "  a b"
            .byte       9
            .asciz      "c  "

expTrim:    .asciz      "abcdefg"
expEmpty:   .asciz      ""
expWS:      .asciz      "abc"
expLead:    .asciz      "     abcdefg"

            .data
            .balign 8
w1:         .quad       32, 0, w1Buf
w1Buf:      .fill       33, 1, 0

w2:         .quad       32, 0, w2Buf
w2Buf:      .fill       33, 1, 0

w3:         .quad       32, 0, w3Buf
w3Buf:      .fill       33, 1, 0

            .text
            .extern     printf

# Print one trim result: the original text in brackets, the edited text in
# brackets, and OK/FAIL.
#
#   %rdi = name, %rsi = original text, %rdx = edited text, %eax = 1 when the
#   edited text equals the expected text

l1815_report:
            sub         $8, %rsp
            mov         %rdx, %rcx          # edited text is the fourth argument
            mov         %rsi, %rdx          # original text is the third
            mov         %rdi, %rsi          # name is the second
            lea         okStr, %r8
            testl       %eax, %eax
            jnz         1f
            lea         failStr, %r8
1:          lea         fmtTrim, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l1815_cstrEq: %rdi = first string, %rsi = second string.  %eax = 1 when
# both are the same zero-terminated string.

l1815_cstrEq:
            xor         %rcx, %rcx
1:          movb        (%rdi,%rcx), %al
            cmpb        (%rsi,%rcx), %al
            jne         2f
            testb       %al, %al
            jz          3f
            inc         %rcx
            jmp         1b
2:          xor         %eax, %eax
            ret
3:          mov         $1, %eax
            ret

# l1815_copyFromCstr: %rdi = descriptor, %rsi = zero-terminated source.

l1815_copyFromCstr:
            mov         16(%rdi), %r8       # buffer
            xor         %rcx, %rcx
1:          movb        (%rsi,%rcx), %al
            movb        %al, (%r8,%rcx)
            testb       %al, %al
            jz          2f
            inc         %rcx
            jmp         1b
2:          mov         %rcx, 8(%rdi)       # store the length
            ret

# l1815_stringTrim: %rdi = descriptor.  Skip the leading whitespace, walk the
# trailing whitespace back, then move the kept characters down and re-terminate.

l1815_stringTrim:
            mov         16(%rdi), %r8       # buffer
            mov         8(%rdi), %rcx       # length
            xor         %r9, %r9            # first kept index
1:          cmpq        %rcx, %r9
            jae         6f                  # the whole string is whitespace
            movzbl      (%r8,%r9), %eax
            cmpb        $32, %al
            je          2f
            cmpb        $9, %al
            je          2f
            cmpb        $10, %al
            je          2f
            cmpb        $13, %al
            je          2f
            jmp         3f
2:          inc         %r9
            jmp         1b
3:          mov         %rcx, %r10          # one past the last kept character
4:          cmpq        %r9, %r10
            jbe         6f
            movzbl      -1(%r8,%r10), %eax
            cmpb        $32, %al
            je          5f
            cmpb        $9, %al
            je          5f
            cmpb        $10, %al
            je          5f
            cmpb        $13, %al
            je          5f
            jmp         7f
5:          dec         %r10
            jmp         4b
7:          mov         %r10, %rcx
            sub         %r9, %rcx          # new length
            xor         %rdx, %rdx
8:          cmpq        %rcx, %rdx
            jae         9f
            lea         (%r9,%rdx), %r11
            movb        (%r8,%r11), %al
            movb        %al, (%r8,%rdx)
            inc         %rdx
            jmp         8b
9:          movb        $0, (%r8,%rcx)
            mov         %rcx, 8(%rdi)
            ret
6:          movb        $0, (%r8)
            movq        $0, 8(%rdi)
            ret

# l1815_deleteWS: %rdi = descriptor.  Copy every non-whitespace character
# down over the whitespace that was skipped.

l1815_deleteWS:
            mov         16(%rdi), %r8       # buffer
            mov         8(%rdi), %rcx       # length
            xor         %r9, %r9            # read index
            xor         %r10, %r10          # write index
1:          cmpq        %rcx, %r9
            jae         4f
            movzbl      (%r8,%r9), %eax
            cmpb        $32, %al
            je          2f
            cmpb        $9, %al
            je          2f
            cmpb        $10, %al
            je          2f
            cmpb        $13, %al
            je          2f
            movb        %al, (%r8,%r10)
            inc         %r10
2:          inc         %r9
            jmp         1b
4:          movb        $0, (%r8,%r10)
            mov         %r10, 8(%rdi)
            ret

# l1815_deleteTrailingWS: %rdi = descriptor.  Only the end of the string is
# trimmed, so leading whitespace survives.

l1815_deleteTrailingWS:
            mov         16(%rdi), %r8       # buffer
            mov         8(%rdi), %rcx       # length
            mov         %rcx, %r9
1:          testq       %r9, %r9
            jz          4f
            movzbl      -1(%r8,%r9), %eax
            cmpb        $32, %al
            je          2f
            cmpb        $9, %al
            je          2f
            cmpb        $10, %al
            je          2f
            cmpb        $13, %al
            je          2f
            jmp         4f
2:          dec         %r9
            jmp         1b
4:          movb        $0, (%r8,%r9)
            mov         %r9, 8(%rdi)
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

# stringTrim on text with whitespace on both ends:

            lea         w1, %rdi
            lea         t1, %rsi
            call        l1815_copyFromCstr
            lea         w1, %rdi
            call        l1815_stringTrim
            lea         w1Buf, %rdi
            lea         expTrim, %rsi
            call        l1815_cstrEq
            lea         nameTrim, %rdi
            lea         t1, %rsi
            mov         w1+16, %rdx
            call        l1815_report

# stringTrim on text with trailing whitespace only:

            lea         w1, %rdi
            lea         t2, %rsi
            call        l1815_copyFromCstr
            lea         w1, %rdi
            call        l1815_stringTrim
            lea         w1Buf, %rdi
            lea         expTrim, %rsi
            call        l1815_cstrEq
            lea         nameTrim, %rdi
            lea         t2, %rsi
            mov         w1+16, %rdx
            call        l1815_report

# stringTrim on text with leading whitespace only:

            lea         w1, %rdi
            lea         t3, %rsi
            call        l1815_copyFromCstr
            lea         w1, %rdi
            call        l1815_stringTrim
            lea         w1Buf, %rdi
            lea         expTrim, %rsi
            call        l1815_cstrEq
            lea         nameTrim, %rdi
            lea         t3, %rsi
            mov         w1+16, %rdx
            call        l1815_report

# stringTrim on a string of nothing but spaces:

            lea         w1, %rdi
            lea         t4, %rsi
            call        l1815_copyFromCstr
            lea         w1, %rdi
            call        l1815_stringTrim
            lea         w1Buf, %rdi
            lea         expEmpty, %rsi
            call        l1815_cstrEq
            lea         nameTrim, %rdi
            lea         t4, %rsi
            mov         w1+16, %rdx
            call        l1815_report

# deleteWS removes the spaces and the embedded tab:

            lea         w2, %rdi
            lea         t5, %rsi
            call        l1815_copyFromCstr
            lea         w2, %rdi
            call        l1815_deleteWS
            lea         w2Buf, %rdi
            lea         expWS, %rsi
            call        l1815_cstrEq
            lea         nameDel, %rdi
            lea         t5, %rsi
            mov         w2+16, %rdx
            call        l1815_report

# deleteTrailingWS leaves the leading whitespace alone:

            lea         w3, %rdi
            lea         t1, %rsi
            call        l1815_copyFromCstr
            lea         w3, %rdi
            call        l1815_deleteTrailingWS
            lea         w3Buf, %rdi
            lea         expLead, %rsi
            call        l1815_cstrEq
            lea         nameTrail, %rdi
            lea         t1, %rsi
            mov         w3+16, %rdx
            call        l1815_report

            leave
            ret
