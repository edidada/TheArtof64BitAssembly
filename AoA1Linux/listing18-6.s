# Listing 18-6
#
# Two versions of substring: a byte loop and "rep movsb".  A descriptor is
# three quadwords: maxLen, the current length, and a pointer to the buffer.
#
# l186_substringN: %rdi = destination, %rsi = source, %rdx = start index,
# %rcx = length of the piece to extract.  Returns %rax = 1 on success, or 0
# when the range is outside the source or does not fit the destination (the
# destination then keeps its previous contents).
#
# Each result is printed with the extracted text and OK/FAIL against the
# expected status.
#
#   $gcc -o listing18-6 -fno-pie -no-pie c.cpp listing18-6.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-6"
fmtLine:    .asciz      "%-10s(start=%llu, len=%llu) = '%s'  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameSub1:   .asciz      "substring1"
nameSub2:   .asciz      "substring2"

            .data
            .balign 8
src:        .quad       32, 13, srcBuf
srcBuf:     .asciz      "Hello, World!"
            .fill       18, 1, 0

d1:         .quad       32, 0, d1Buf
d1Buf:      .fill       33, 1, 0

d2:         .quad       32, 0, d2Buf
d2Buf:      .fill       33, 1, 0

            .text
            .extern     printf

# Print one substring result: start, length, extracted text, OK/FAIL.
#
#   %rdi = name, %rsi = start, %rdx = length, %rcx = text
#   %r8d = actual result, %r9d = expected result

l186_report:
            sub         $8, %rsp
            cmpl        %r9d, %r8d
            jne         1f
            lea         okStr, %r10
            jmp         2f
1:          lea         failStr, %r10
2:          mov         %rcx, %r8          # text is the fifth argument
            mov         %rdx, %rcx         # length is the fourth argument
            mov         %rsi, %rdx         # start is the third argument
            mov         %rdi, %rsi         # name
            mov         %r10, %r9          # OK/FAIL is the sixth argument
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l186_substring1: byte-at-a-time extraction.

l186_substring1:
            mov         8(%rsi), %r8        # source length
            cmpq        %r8, %rdx           # start beyond the string?
            ja          4f
            mov         %rdx, %r10
            add         %rcx, %r10          # end of the requested range
            cmpq        %r8, %r10
            ja          4f
            cmpq        (%rdi), %rcx        # fits the destination?
            ja          4f
            mov         16(%rsi), %r8
            add         %rdx, %r8           # first byte of the piece
            mov         16(%rdi), %r9
            xor         %r10, %r10
1:          cmpq        %rcx, %r10
            jae         2f
            movb        (%r8,%r10), %al
            movb        %al, (%r9,%r10)
            inc         %r10
            jmp         1b
2:          movb        $0, (%r9,%rcx)       # zero-terminate the copy
            mov         %rcx, 8(%rdi)
            mov         $1, %eax
            ret
4:          xor         %eax, %eax
            ret

# l186_substring2: the same range copied with "rep movsb".

l186_substring2:
            mov         8(%rsi), %r8
            cmpq        %r8, %rdx
            ja          4f
            mov         %rdx, %r10
            add         %rcx, %r10
            cmpq        %r8, %r10
            ja          4f
            cmpq        (%rdi), %rcx
            ja          4f
            mov         %rdi, %r11          # keep the destination descriptor
            mov         16(%rsi), %r8
            add         %rdx, %r8
            mov         %r8, %rsi
            mov         16(%r11), %rdi
            mov         %rcx, %r10          # "rep movsb" consumes rcx
            cld
            rep movsb
            movb        $0, (%rdi)          # rdi points past the copy
            mov         %r10, 8(%r11)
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

# substring("Hello, World!", 7, 5) is "World".

            lea         d1, %rdi
            lea         src, %rsi
            mov         $7, %rdx
            mov         $5, %rcx
            call        l186_substring1
            mov         %eax, %r8d
            lea         nameSub1, %rdi
            mov         $7, %rsi
            mov         $5, %rdx
            mov         d1+16, %rcx
            mov         $1, %r9d
            call        l186_report

            lea         d2, %rdi
            lea         src, %rsi
            mov         $7, %rdx
            mov         $5, %rcx
            call        l186_substring2
            mov         %eax, %r8d
            lea         nameSub2, %rdi
            mov         $7, %rsi
            mov         $5, %rdx
            mov         d2+16, %rcx
            mov         $1, %r9d
            call        l186_report

# substring("Hello, World!", 0, 5) is "Hello".

            lea         d1, %rdi
            lea         src, %rsi
            xor         %edx, %edx
            mov         $5, %rcx
            call        l186_substring1
            mov         %eax, %r8d
            lea         nameSub1, %rdi
            xor         %esi, %esi
            mov         $5, %rdx
            mov         d1+16, %rcx
            mov         $1, %r9d
            call        l186_report

            lea         d2, %rdi
            lea         src, %rsi
            xor         %edx, %edx
            mov         $5, %rcx
            call        l186_substring2
            mov         %eax, %r8d
            lea         nameSub2, %rdi
            xor         %esi, %esi
            mov         $5, %rdx
            mov         d2+16, %rcx
            mov         $1, %r9d
            call        l186_report

# An empty piece at the very end of the string is legal and yields "".

            lea         d1, %rdi
            lea         src, %rsi
            mov         $13, %rdx
            xor         %ecx, %ecx
            call        l186_substring1
            mov         %eax, %r8d
            lea         nameSub1, %rdi
            mov         $13, %rsi
            xor         %edx, %edx
            mov         d1+16, %rcx
            mov         $1, %r9d
            call        l186_report

            lea         d2, %rdi
            lea         src, %rsi
            mov         $13, %rdx
            xor         %ecx, %ecx
            call        l186_substring2
            mov         %eax, %r8d
            lea         nameSub2, %rdi
            mov         $13, %rsi
            xor         %edx, %edx
            mov         d2+16, %rcx
            mov         $1, %r9d
            call        l186_report

# start 10 plus length 10 runs past the end of the source, so both versions
# report failure and leave the previous contents alone.

            lea         d1, %rdi
            lea         src, %rsi
            mov         $10, %rdx
            mov         $10, %rcx
            call        l186_substring1
            mov         %eax, %r8d
            lea         nameSub1, %rdi
            mov         $10, %rsi
            mov         $10, %rdx
            mov         d1+16, %rcx
            xor         %r9d, %r9d
            call        l186_report

            lea         d2, %rdi
            lea         src, %rsi
            mov         $10, %rdx
            mov         $10, %rcx
            call        l186_substring2
            mov         %eax, %r8d
            lea         nameSub2, %rdi
            mov         $10, %rsi
            mov         $10, %rdx
            mov         d2+16, %rcx
            xor         %r9d, %r9d
            call        l186_report

            leave
            ret