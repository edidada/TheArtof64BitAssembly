# Listing 17-6
#
# strstr / strrstr: naive substring search, no SSE and no libc search.
# strstr returns the first match; strrstr keeps scanning and remembers
# the last match.  Offsets are printed, -1 meaning "not found".
#
#   $gcc -o listing17-6 -fno-pie -no-pie c.cpp listing17-6.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 17-6"
hayStr:     .asciz      "abracadabra abracadabra"
needle1:    .asciz      "abra"
needle2:    .asciz      "cad"
needle3:    .asciz      "zzz"
fmtStr:     .asciz      "strstr/strrstr(\"%s\",\"%s\") -> first=%d last=%d\n"

            .text
            .extern     printf

# strstr_naive- %rdi = haystack, %rsi = needle.  Returns a pointer to
# the first occurrence, or NULL.

strstr_naive:
            mov         %rsi, %r9
1:          mov         %rdi, %r10
            mov         %r9, %r11
2:          movb        (%r11), %al
            testb       %al, %al
            jz          3f
            cmpb        (%r10), %al
            jne         4f
            inc         %r10
            inc         %r11
            jmp         2b
4:          cmpb        $0, (%rdi)
            jz          5f
            inc         %rdi
            jmp         1b
3:          mov         %rdi, %rax
            ret
5:          xor         %eax, %eax
            ret

# strrstr_naive- %rdi = haystack, %rsi = needle.  Returns a pointer to
# the last occurrence, or NULL.

strrstr_naive:
            xor         %eax, %eax
1:          mov         %rdi, %r10
            mov         %rsi, %r11
2:          movb        (%r11), %r9b
            testb       %r9b, %r9b
            jz          3f
            cmpb        (%r10), %r9b
            jne         4f
            inc         %r10
            inc         %r11
            jmp         2b
3:          mov         %rdi, %rax
4:          cmpb        $0, (%rdi)
            jz          5f
            inc         %rdi
            jmp         1b
5:          ret

# offsetOf- %rdi = base, %rsi = pointer.  Returns the offset, or -1.

offsetOf:
            test        %rsi, %rsi
            jz          1f
            mov         %rsi, %rax
            sub         %rdi, %rax
            ret
1:          mov         $-1, %rax
            ret

# doNeedle- %rdi = needle.  Searches the fixed haystack and prints the
# offsets of the first and last match.

doNeedle:
            push        %rbp
            mov         %rsp, %rbp
            sub         $48, %rsp

            mov         %rdi, -8(%rbp)

            lea         hayStr, %rdi
            mov         -8(%rbp), %rsi
            call        strstr_naive
            mov         %rax, %rsi
            lea         hayStr, %rdi
            call        offsetOf
            mov         %rax, -16(%rbp)

            lea         hayStr, %rdi
            mov         -8(%rbp), %rsi
            call        strrstr_naive
            mov         %rax, %rsi
            lea         hayStr, %rdi
            call        offsetOf
            mov         %rax, -24(%rbp)

            mov         $0, %al
            lea         fmtStr, %rdi
            lea         hayStr, %rsi
            mov         -8(%rbp), %rdx
            mov         -16(%rbp), %ecx
            mov         -24(%rbp), %r8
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

            lea         needle1, %rdi
            call        doNeedle

            lea         needle2, %rdi
            call        doNeedle

            lea         needle3, %rdi
            call        doNeedle

            leave
            ret