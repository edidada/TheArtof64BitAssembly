# Listing 18-9
#
# stringCat appends one string to another.  Two versions are shown: a byte
# loop that trusts the descriptor's length fields, and a version that finds
# the destination's terminator and uses "rep movsb" to copy.
#
# stringCatN: %rdi = destination descriptor, %rsi = source descriptor.
#             Returns 1 on success, 0 when the result would exceed the
#             destination's maxLen (the destination is left unchanged).
#
#   $gcc -o listing18-9 -fno-pie -no-pie c.cpp listing18-9.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-9"
fmtLine:    .asciz      "%-10s('%s') -> '%s' (ok=%d)  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameCat1:   .asciz      "stringCat1"
nameCat2:   .asciz      "stringCat2"

            .data
            .balign 8
dst1:       .quad       32, 7, dst1Buf
dst1Buf:    .asciz      "Hello, "
            .fill       24, 1, 0

dst1b:      .quad       32, 7, dst1bBuf
dst1bBuf:   .asciz      "Hello, "
            .fill       24, 1, 0

cat1:       .quad       16, 6, cat1Buf
cat1Buf:    .asciz      "World!"
            .fill       9, 1, 0

dst2:       .quad       7, 3, dst2Buf
dst2Buf:    .asciz      "abc"
            .fill       5, 1, 0

dst2b:      .quad       7, 3, dst2bBuf
dst2bBuf:   .asciz      "abc"
            .fill       5, 1, 0

cat2:       .quad       16, 5, cat2Buf
cat2Buf:    .asciz      "defgh"
            .fill       10, 1, 0

dst3:       .quad       16, 2, dst3Buf
dst3Buf:    .asciz      "Hi"
            .fill       13, 1, 0

dst3b:      .quad       16, 2, dst3bBuf
dst3bBuf:   .asciz      "Hi"
            .fill       13, 1, 0

cat3:       .quad       8, 0, cat3Buf
cat3Buf:    .asciz      ""
            .fill       7, 1, 0

            .text
            .extern     printf

# stringCat1: byte-at-a-time append using the descriptor length fields.
# Copies the source's zero byte as well, then stores the new length.

stringCat1:
            push        %rbx
            mov         8(%rdi), %rcx       # destination length
            mov         8(%rsi), %rdx       # source length
            mov         %rcx, %r8
            add         %rdx, %r8           # new length
            cmpq        (%rdi), %r8
            ja          3f                  # does not fit
            mov         16(%rdi), %r9
            add         %rcx, %r9           # append point
            mov         16(%rsi), %r10
            xor         %r11, %r11
1:          cmpq        %rdx, %r11
            ja          2f                  # copy length + 1 bytes
            movzbl      (%r10,%r11), %ebx
            movb        %bl, (%r9,%r11)
            inc         %r11
            jmp         1b
2:          mov         %r8, 8(%rdi)
            mov         $1, %eax
            pop         %rbx
            ret
3:          xor         %eax, %eax
            pop         %rbx
            ret

# stringCat2: locate the destination's zero byte, then copy the source
# (including its zero byte) with "rep movsb".

stringCat2:
            mov         %rdi, %r8           # destination descriptor
            mov         16(%rdi), %r9       # destination buffer
            xor         %rcx, %rcx
1:          cmpb        $0, (%r9,%rcx)
            je          2f
            inc         %rcx
            jmp         1b
2:          mov         8(%rsi), %rdx       # source length
            mov         %rcx, %r10
            add         %rdx, %r10          # new length
            cmpq        (%r8), %r10
            ja          3f
            mov         16(%rsi), %r11
            add         %rcx, %r9           # append point
            mov         %r11, %rsi
            mov         %r9, %rdi
            mov         %rdx, %rcx
            inc         %rcx                # copy the zero byte
            rep movsb
            mov         %r10, 8(%r8)
            mov         $1, %eax
            ret
3:          xor         %eax, %eax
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

# "Hello, " + "World!" -> "Hello, World!":

            lea         dst1, %rdi
            lea         cat1, %rsi
            call        stringCat1
            mov         %eax, %r10d
            lea         failStr, %r9
            cmpl        $1, %r10d
            jne         1f
            lea         okStr, %r9
1:          lea         fmtLine, %rdi
            lea         nameCat1, %rsi
            lea         cat1Buf, %rdx
            lea         dst1Buf, %rcx
            mov         %r10d, %r8d
            mov         $0, %al
            call        printf

            lea         dst1b, %rdi
            lea         cat1, %rsi
            call        stringCat2
            mov         %eax, %r10d
            lea         failStr, %r9
            cmpl        $1, %r10d
            jne         2f
            lea         okStr, %r9
2:          lea         fmtLine, %rdi
            lea         nameCat2, %rsi
            lea         cat1Buf, %rdx
            lea         dst1bBuf, %rcx
            mov         %r10d, %r8d
            mov         $0, %al
            call        printf

# "abc" (maxLen 7) + "defgh" would be 8 characters, so both fail:

            lea         dst2, %rdi
            lea         cat2, %rsi
            call        stringCat1
            mov         %eax, %r10d
            lea         failStr, %r9
            cmpl        $1, %r10d
            jne         3f
            lea         okStr, %r9
3:          lea         fmtLine, %rdi
            lea         nameCat1, %rsi
            lea         cat2Buf, %rdx
            lea         dst2Buf, %rcx
            mov         %r10d, %r8d
            mov         $0, %al
            call        printf

            lea         dst2b, %rdi
            lea         cat2, %rsi
            call        stringCat2
            mov         %eax, %r10d
            lea         failStr, %r9
            cmpl        $1, %r10d
            jne         4f
            lea         okStr, %r9
4:          lea         fmtLine, %rdi
            lea         nameCat2, %rsi
            lea         cat2Buf, %rdx
            lea         dst2bBuf, %rcx
            mov         %r10d, %r8d
            mov         $0, %al
            call        printf

# Appending the empty string leaves the destination alone:

            lea         dst3, %rdi
            lea         cat3, %rsi
            call        stringCat1
            mov         %eax, %r10d
            lea         failStr, %r9
            cmpl        $1, %r10d
            jne         5f
            lea         okStr, %r9
5:          lea         fmtLine, %rdi
            lea         nameCat1, %rsi
            lea         cat3Buf, %rdx
            lea         dst3Buf, %rcx
            mov         %r10d, %r8d
            mov         $0, %al
            call        printf

            lea         dst3b, %rdi
            lea         cat3, %rsi
            call        stringCat2
            mov         %eax, %r10d
            lea         failStr, %r9
            cmpl        $1, %r10d
            jne         6f
            lea         okStr, %r9
6:          lea         fmtLine, %rdi
            lea         nameCat2, %rsi
            lea         cat3Buf, %rdx
            lea         dst3bBuf, %rcx
            mov         %r10d, %r8d
            mov         $0, %al
            call        printf

            leave
            ret