# Listing 17-3
#
# strcpy: byte-at-a-time copy, including the zero terminator.  A single
# fixed destination buffer is reused for several fixed test strings.
#
#   $gcc -o listing17-3 -fno-pie -no-pie c.cpp listing17-3.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 17-3"
fmtCpy:     .asciz      "strcpy(dest,\"%s\") -> \"%s\"  %s\n"
okStr:      .asciz      "OK"
badStr:     .asciz      "FAIL"

            .data
src0:       .asciz      ""
src1:       .asciz      "A"
src2:       .asciz      "Hello"
src3:       .asciz      "The Art of 64-bit Assembly"
src4:       .asciz      "0123456789"
            .balign     8
destBuf:    .fill       128, 1, 0

            .text
            .extern     printf

# strcpy_byte- %rdi = dest, %rsi = src.  Returns dest in RAX.

strcpy_byte:
            mov         %rdi, %rax
1:          movb        (%rsi), %r8b
            movb        %r8b, (%rdi)
            inc         %rdi
            inc         %rsi
            testb       %r8b, %r8b
            jnz         1b
            ret

# streq- %rdi = a, %rsi = b.  Returns 1 when the strings are identical.

streq:
1:          movb        (%rdi), %r8b
            cmpb        (%rsi), %r8b
            jne         2f
            testb       %r8b, %r8b
            jz          3f
            inc         %rdi
            inc         %rsi
            jmp         1b
2:          xor         %eax, %eax
            ret
3:          mov         $1, %eax
            ret

# doCopy- %rdi = source string.  Copies it, verifies the copy and
# prints one line.

doCopy:
            push        %rbp
            mov         %rsp, %rbp
            sub         $32, %rsp

            mov         %rdi, -8(%rbp)

            lea         destBuf, %rdi
            mov         -8(%rbp), %rsi
            call        strcpy_byte

            lea         destBuf, %rdi
            mov         -8(%rbp), %rsi
            call        streq

            lea         badStr, %r10
            test        %eax, %eax
            jz          1f
            lea         okStr, %r10
1:          mov         $0, %al
            lea         fmtCpy, %rdi
            mov         -8(%rbp), %rsi
            lea         destBuf, %rdx
            mov         %r10, %rcx
            call        printf

            leave
            ret


# Here is the "asmMain" function.

            .global     getTitle
getTitle:
            lea         ttlStr, %rax
            ret

            .global     asmMain
asmMain:
            push        %rbp
            mov         %rsp, %rbp
            sub         $32, %rsp

            lea         src0, %rdi
            call        doCopy

            lea         src1, %rdi
            call        doCopy

            lea         src2, %rdi
            call        doCopy

            lea         src3, %rdi
            call        doCopy

            lea         src4, %rdi
            call        doCopy

            leave
            ret