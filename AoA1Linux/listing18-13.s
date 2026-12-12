# Listing 18-13
#
# stringInsert: insert one string into another at a given position.  A string
# descriptor is three quadwords: maxLen, the current length, and a pointer to
# the character buffer.
#
# l1813_stringInsert: %rdi = destination descriptor, %rsi = descriptor of the
# text to insert, %rax = insertion position.  Returns %rax = 1 when the
# characters were inserted, or 0 when the position is past the end of the
# destination or the result would not fit the destination maxLen (the
# destination is left unchanged in both failure cases).
#
# The tail of the destination, including the zero-terminating byte, is moved
# up by the length of the inserted text before the new characters are copied
# in, so the string stays a valid zero-terminated descriptor.
#
#   $gcc -o listing18-13 -fno-pie -no-pie c.cpp listing18-13.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-13"
fmtIns:     .asciz      "%-10s('%s' + '%s') -> '%s'  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameMid:    .asciz      "at 3"
nameFront:  .asciz      "at 0"
nameEnd:    .asciz      "at end"
nameSmall:  .asciz      "small dst"
namePast:   .asciz      "past end"
base1:      .asciz      "abcdef"
base2:      .asciz      "abc"

            .data
            .balign 8
insXYZ:     .asciz      "XYZ"
insBang:    .asciz      "!"

insDesc:    .quad       8, 3, insXYZ
insDesc2:   .quad       8, 1, insBang

d1:         .quad       32, 6, d1Buf
d1Buf:      .asciz      "abcdef"
            .fill       26, 1, 0

d2:         .quad       32, 3, d2Buf
d2Buf:      .asciz      "abc"
            .fill       29, 1, 0

d3:         .quad       32, 3, d3Buf
d3Buf:      .asciz      "abc"
            .fill       29, 1, 0

d4:         .quad       5, 3, d4Buf
d4Buf:      .asciz      "abc"
            .fill       2, 1, 0

d5:         .quad       32, 3, d5Buf
d5Buf:      .asciz      "abc"
            .fill       29, 1, 0

            .text
            .extern     printf

# Print one insert result: the two source texts, the resulting text, and
# OK/FAIL against the expected status.
#
#   %rdi = name, %rsi = original text, %rdx = inserted text
#   %rcx = resulting text, %r8d = status, %r9d = expected status

l1813_report:
            sub         $8, %rsp
            cmpl        %r9d, %r8d
            jne         1f
            lea         okStr, %r9
            jmp         2f
1:          lea         failStr, %r9
2:          mov         %rdi, %r10          # name
            mov         %rsi, %r11          # original text
            mov         %rcx, %r8           # result text is the fifth argument
            mov         %rdx, %rcx          # inserted text is the fourth
            mov         %r11, %rdx          # original text is the third
            mov         %r10, %rsi          # name is the second
            lea         fmtIns, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l1813_stringInsert: %rdi = destination, %rsi = text to insert, %rax =
# position.  %rax = 1/0.

l1813_stringInsert:
            push        %rbx
            mov         8(%rdi), %rcx       # current length
            mov         8(%rsi), %rdx       # inserted length
            cmpq        %rcx, %rax          # position beyond the end?
            ja          4f
            mov         %rcx, %r8
            add         %rdx, %r8           # new length
            cmpq        (%rdi), %r8         # does the result fit maxLen?
            ja          4f
            mov         16(%rdi), %r9       # destination buffer

# Move the tail up by the inserted length.  The count includes the
# zero-terminating byte, so the loop is a simple countdown and cannot run
# past the start of the buffer at offset zero.

            mov         %rcx, %r8           # bytes to move, plus the zero
            sub         %rax, %r8
            inc         %r8
            mov         %rcx, %r10          # source index starts at the zero
            lea         (%r10,%rdx), %rbx   # destination index
1:          testq       %r8, %r8
            jz          2f
            movb        (%r9,%r10), %r11b
            movb        %r11b, (%r9,%rbx)
            dec         %r10
            dec         %rbx
            dec         %r8
            jmp         1b
2:          mov         16(%rsi), %r8       # text to insert
            xor         %r10, %r10
3:          cmpq        %rdx, %r10
            jae         5f
            movb        (%r8,%r10), %r11b
            lea         (%rax,%r10), %rcx
            movb        %r11b, (%r9,%rcx)
            inc         %r10
            jmp         3b
5:          mov         8(%rdi), %rcx
            add         %rdx, %rcx
            mov         %rcx, 8(%rdi)       # store the new length
            mov         $1, %eax
            pop         %rbx
            ret
4:          xor         %eax, %eax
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

# "abcdef" with "XYZ" inserted at offset 3:

            lea         d1, %rdi
            lea         insDesc, %rsi
            mov         $3, %eax
            call        l1813_stringInsert
            mov         %eax, %r8d
            mov         $1, %r9d
            lea         nameMid, %rdi
            lea         base1, %rsi
            lea         insXYZ, %rdx
            mov         d1+16, %rcx
            call        l1813_report

# "abc" with "!" inserted at the front:

            lea         d2, %rdi
            lea         insDesc2, %rsi
            xor         %eax, %eax
            call        l1813_stringInsert
            mov         %eax, %r8d
            mov         $1, %r9d
            lea         nameFront, %rdi
            lea         base2, %rsi
            lea         insBang, %rdx
            mov         d2+16, %rcx
            call        l1813_report

# "abc" with "XYZ" appended at offset 3, the end of the string:

            lea         d3, %rdi
            lea         insDesc, %rsi
            mov         $3, %eax
            call        l1813_stringInsert
            mov         %eax, %r8d
            mov         $1, %r9d
            lea         nameEnd, %rdi
            lea         base2, %rsi
            lea         insXYZ, %rdx
            mov         d3+16, %rcx
            call        l1813_report

# A five-character destination cannot hold "abc" plus "XYZ":

            lea         d4, %rdi
            lea         insDesc, %rsi
            mov         $3, %eax
            call        l1813_stringInsert
            mov         %eax, %r8d
            xor         %r9d, %r9d
            lea         nameSmall, %rdi
            lea         base2, %rsi
            lea         insXYZ, %rdx
            mov         d4+16, %rcx
            call        l1813_report

# A position past the end of the string is rejected as well:

            lea         d5, %rdi
            lea         insDesc, %rsi
            mov         $4, %eax
            call        l1813_stringInsert
            mov         %eax, %r8d
            xor         %r9d, %r9d
            lea         namePast, %rdi
            lea         base2, %rsi
            lea         insXYZ, %rdx
            mov         d5+16, %rcx
            call        l1813_report

            leave
            ret
