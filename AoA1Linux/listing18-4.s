# Listing 18-4
#
# Two versions of stringCpy, both checked against stringInit.  A string
# descriptor is three quadwords: maxLen, the current length, and a pointer
# to the character buffer.
#
# l184_stringInit: %rdi = descriptor, %rsi = length, %edx = fill character.
# l184_stringCpy1: byte-at-a-time copy, %rdi = dst, %rsi = src, %rax = 1/0.
# l184_stringCpy2: eight bytes at a time, same interface and result.
#
# Each destination is filled with '#' by stringInit first, so a copy that
# misses bytes leaves visible garbage behind.  Every result is printed next
# to its expected value so a wrong answer shows up as FAIL.
#
#   $gcc -o listing18-4 -fno-pie -no-pie c.cpp listing18-4.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-4"
fmtLine:    .asciz      "%-10s('%s' -> '%s') = %d  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameCpy1:   .asciz      "stringCpy1"
nameCpy2:   .asciz      "stringCpy2"

            .data
            .balign 8
src:        .quad       32, 13, srcBuf
srcBuf:     .asciz      "Hello, World!"
            .fill       18, 1, 0

d1:         .quad       32, 0, d1Buf
d1Buf:      .fill       33, 1, 0

d2:         .quad       32, 0, d2Buf
d2Buf:      .fill       33, 1, 0

sm1:        .quad       5, 0, sm1Buf
sm1Buf:     .fill       6, 1, 0

sm2:        .quad       5, 0, sm2Buf
sm2Buf:     .fill       6, 1, 0

            .text
            .extern     printf

# Print one copy result: source text, destination text, result, OK/FAIL.
#
#   %rdi = name, %rsi = source text, %rdx = destination text
#   %ecx = actual result, %r8d = expected result

l184_report:
            sub         $8, %rsp
            mov         %ecx, %r10d
            cmpl        %r8d, %r10d
            jne         1f
            lea         okStr, %r9
            jmp         2f
1:          lea         failStr, %r9
2:          mov         %rdx, %rcx
            movslq      %r10d, %r8
            mov         %rsi, %rdx
            mov         %rdi, %rsi
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l184_stringInit: %rdi = descriptor, %rsi = length, %edx = fill character.

l184_stringInit:
            cmpq        (%rdi), %rsi        # length must fit maxLen
            ja          3f
            mov         16(%rdi), %r8
            xor         %ecx, %ecx
1:          cmpq        %rsi, %rcx
            jae         2f
            movb        %dl, (%r8,%rcx)
            inc         %rcx
            jmp         1b
2:          movb        $0, (%r8,%rsi)
            mov         %rsi, 8(%rdi)
            mov         $1, %eax
            ret
3:          xor         %eax, %eax
            ret

# l184_stringCpy1: byte-at-a-time copy.  %rdi = dst, %rsi = src.

l184_stringCpy1:
            mov         8(%rsi), %rcx       # source length
            cmpq        (%rdi), %rcx        # does it fit the destination?
            ja          3f
            mov         16(%rsi), %r8
            mov         16(%rdi), %r9
            xor         %rdx, %rdx
1:          movb        (%r8,%rdx), %al
            movb        %al, (%r9,%rdx)
            testb       %al, %al            # copy the zero byte as well
            jz          2f
            inc         %rdx
            jmp         1b
2:          mov         %rcx, 8(%rdi)
            mov         $1, %eax
            ret
3:          xor         %eax, %eax
            ret

# l184_stringCpy2: copy eight bytes per iteration, then the tail bytes.
# %rdi = dst, %rsi = src.

l184_stringCpy2:
            mov         8(%rsi), %rcx       # source length
            cmpq        (%rdi), %rcx
            ja          4f
            mov         16(%rsi), %r8
            mov         16(%rdi), %r9
            mov         %rcx, %r10
            inc         %r10                # bytes to move, plus the zero
            xor         %rdx, %rdx
1:          mov         %r10, %rax
            sub         %rdx, %rax
            cmpq        $8, %rax
            jb          2f                  # fewer than eight bytes left
            mov         (%r8,%rdx), %rax
            mov         %rax, (%r9,%rdx)
            add         $8, %rdx
            jmp         1b
2:          cmpq        %r10, %rdx
            jae         3f
            movb        (%r8,%rdx), %al
            movb        %al, (%r9,%rdx)
            inc         %rdx
            jmp         2b
3:          mov         %rcx, 8(%rdi)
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

# stringCpy1 into a 32-character destination that stringInit filled with '#'.

            lea         d1, %rdi
            mov         $32, %esi
            mov         $0x23, %edx         # '#'
            call        l184_stringInit

            lea         d1, %rdi
            lea         src, %rsi
            call        l184_stringCpy1
            mov         %eax, %ecx
            lea         nameCpy1, %rdi
            lea         srcBuf, %rsi
            mov         d1+16, %rdx
            mov         $1, %r8d
            call        l184_report

# stringCpy2 into its own initialized destination: the same result.

            lea         d2, %rdi
            mov         $32, %esi
            mov         $0x23, %edx         # '#'
            call        l184_stringInit

            lea         d2, %rdi
            lea         src, %rsi
            call        l184_stringCpy2
            mov         %eax, %ecx
            lea         nameCpy2, %rdi
            lea         srcBuf, %rsi
            mov         d2+16, %rdx
            mov         $1, %r8d
            call        l184_report

# Both versions must reject a five-character destination.

            lea         sm1, %rdi
            lea         src, %rsi
            call        l184_stringCpy1
            mov         %eax, %ecx
            lea         nameCpy1, %rdi
            lea         srcBuf, %rsi
            mov         sm1+16, %rdx
            mov         $0, %r8d
            call        l184_report

            lea         sm2, %rdi
            lea         src, %rsi
            call        l184_stringCpy2
            mov         %eax, %ecx
            lea         nameCpy2, %rdi
            lea         srcBuf, %rsi
            mov         sm2+16, %rdx
            mov         $0, %r8d
            call        l184_report

            leave
            ret