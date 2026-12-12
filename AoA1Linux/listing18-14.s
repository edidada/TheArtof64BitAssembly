# Listing 18-14
#
# stringDelete: remove a range of characters from a string in place.  A
# string descriptor is three quadwords: maxLen, the current length, and a
# pointer to the character buffer.
#
# l1814_stringDelete: %rdi = descriptor, %rax = position, %rcx = character
# count.  Returns %rax = 1 when the deletion was performed, or 0 when the
# position is past the end of the string (nothing is changed then).  A count
# that runs past the end of the string is clamped to the characters that are
# actually available, so the tail copy always stops at the zero byte.
#
#   $gcc -o listing18-14 -fno-pie -no-pie c.cpp listing18-14.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-14"
fmtDel:     .asciz      "%-12s('%s' [%s]) = '%s'  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameDel:    .asciz      "stringDelete"
specMid:    .asciz      "2,2"
specClamp:  .asciz      "6,10"
specPast:   .asciz      "99,1"
specAll:    .asciz      "0,8"
specNone:   .asciz      "3,0"
base1:      .asciz      "abcdefgh"
base2:      .asciz      "abcdef"

            .data
            .balign 8
d1:         .quad       32, 8, d1Buf
d1Buf:      .asciz      "abcdefgh"
            .fill       24, 1, 0

d2:         .quad       32, 8, d2Buf
d2Buf:      .asciz      "abcdefgh"
            .fill       24, 1, 0

d3:         .quad       32, 6, d3Buf
d3Buf:      .asciz      "abcdef"
            .fill       26, 1, 0

d4:         .quad       32, 8, d4Buf
d4Buf:      .asciz      "abcdefgh"
            .fill       24, 1, 0

d5:         .quad       32, 8, d5Buf
d5Buf:      .asciz      "abcdefgh"
            .fill       24, 1, 0

            .text
            .extern     printf

# Print one delete result: the original text, the position/count pair, the
# resulting text, and OK/FAIL against the expected status.
#
#   %rdi = name, %rsi = original text, %rdx = position/count text
#   %rcx = resulting text, %r8d = status, %r9d = expected status

l1814_report:
            sub         $8, %rsp
            cmpl        %r9d, %r8d
            jne         1f
            lea         okStr, %r9
            jmp         2f
1:          lea         failStr, %r9
2:          mov         %rdi, %r10          # name
            mov         %rsi, %r11          # original text
            mov         %rcx, %r8           # result text is the fifth argument
            mov         %rdx, %rcx          # position/count is the fourth
            mov         %r11, %rdx          # original text is the third
            mov         %r10, %rsi          # name is the second
            lea         fmtDel, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l1814_stringDelete: %rdi = descriptor, %rax = position, %rcx = count.
# %rax = 1/0.

l1814_stringDelete:
            mov         8(%rdi), %rdx       # current length
            cmpq        %rdx, %rax          # position beyond the end?
            ja          4f
            mov         %rdx, %r8
            sub         %rax, %r8           # characters available
            cmpq        %r8, %rcx           # count larger than available?
            jbe         1f
            mov         %r8, %rcx           # clamp the count
1:          mov         16(%rdi), %r9       # buffer
            mov         %rax, %r10
            add         %rcx, %r10          # source index
            mov         %rax, %r11          # destination index
2:          cmpq        %rdx, %r10          # copy through the zero byte
            ja          3f
            movb        (%r9,%r10), %r8b
            movb        %r8b, (%r9,%r11)
            inc         %r10
            inc         %r11
            jmp         2b
3:          sub         %rcx, %rdx
            mov         %rdx, 8(%rdi)       # store the new length
            mov         $1, %eax
            ret
4:          xor         %eax, %eax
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

# Delete two characters at offset 2: "abefgh".

            lea         d1, %rdi
            mov         $2, %eax
            mov         $2, %ecx
            call        l1814_stringDelete
            mov         %eax, %r8d
            mov         $1, %r9d
            lea         nameDel, %rdi
            lea         base1, %rsi
            lea         specMid, %rdx
            mov         d1+16, %rcx
            call        l1814_report

# Delete ten characters at offset 6: the count is clamped to two.

            lea         d2, %rdi
            mov         $6, %eax
            mov         $10, %ecx
            call        l1814_stringDelete
            mov         %eax, %r8d
            mov         $1, %r9d
            lea         nameDel, %rdi
            lea         base1, %rsi
            lea         specClamp, %rdx
            mov         d2+16, %rcx
            call        l1814_report

# A position past the end of the string fails and leaves it alone.

            lea         d3, %rdi
            mov         $99, %eax
            mov         $1, %ecx
            call        l1814_stringDelete
            mov         %eax, %r8d
            xor         %r9d, %r9d
            lea         nameDel, %rdi
            lea         base2, %rsi
            lea         specPast, %rdx
            mov         d3+16, %rcx
            call        l1814_report

# Deleting every character leaves an empty string:

            lea         d4, %rdi
            xor         %eax, %eax
            mov         $8, %ecx
            call        l1814_stringDelete
            mov         %eax, %r8d
            mov         $1, %r9d
            lea         nameDel, %rdi
            lea         base1, %rsi
            lea         specAll, %rdx
            mov         d4+16, %rcx
            call        l1814_report

# A zero count still succeeds and copies the string onto itself:

            lea         d5, %rdi
            mov         $3, %eax
            xor         %ecx, %ecx
            call        l1814_stringDelete
            mov         %eax, %r8d
            mov         $1, %r9d
            lea         nameDel, %rdi
            lea         base1, %rsi
            lea         specNone, %rdx
            mov         d5+16, %rcx
            call        l1814_report

            leave
            ret
