# Listing 17-4
#
# strcmp: byte-at-a-time comparison returning the signed difference of
# the first differing characters, or zero when both strings end.
#
#   $gcc -o listing17-4 -fno-pie -no-pie c.cpp listing17-4.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 17-4"
fmtCmp:     .asciz      "strcmp(\"%s\",\"%s\") = %d (%s)\n"
negStr:     .asciz      "negative"
zeroStr:    .asciz      "zero"
posStr:     .asciz      "positive"

            .data
c1a:        .asciz      "abc"
c1b:        .asciz      "abc"
c2a:        .asciz      "abc"
c2b:        .asciz      "abd"
c3a:        .asciz      "abd"
c3b:        .asciz      "abc"
c4a:        .asciz      "abc"
c4b:        .asciz      "ab"
c5a:        .asciz      ""
c5b:        .asciz      ""

            .text
            .extern     printf

# strcmp_byte- %rdi = left, %rsi = right.  Returns <0, 0 or >0 in EAX.

strcmp_byte:
1:          movzbl      (%rdi), %eax
            movzbl      (%rsi), %edx
            cmpl        %edx, %eax
            jne         2f
            testl       %eax, %eax
            jz          3f
            inc         %rdi
            inc         %rsi
            jmp         1b
2:          subl        %edx, %eax
            ret
3:          xor         %eax, %eax
            ret

# doCmp- %rdi = left, %rsi = right.  Compares and prints one line.

doCmp:
            push        %rbp
            mov         %rsp, %rbp
            sub         $48, %rsp

            mov         %rdi, -8(%rbp)
            mov         %rsi, -16(%rbp)

            call        strcmp_byte
            mov         %eax, -20(%rbp)

            lea         zeroStr, %r10
            cmpl        $0, %eax
            je          1f
            lea         posStr, %r10
            jg          1f
            lea         negStr, %r10
1:          mov         $0, %al
            lea         fmtCmp, %rdi
            mov         -8(%rbp), %rsi
            mov         -16(%rbp), %rdx
            mov         -20(%rbp), %ecx
            mov         %r10, %r8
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

            lea         c1a, %rdi
            lea         c1b, %rsi
            call        doCmp

            lea         c2a, %rdi
            lea         c2b, %rsi
            call        doCmp

            lea         c3a, %rdi
            lea         c3b, %rsi
            call        doCmp

            lea         c4a, %rdi
            lea         c4b, %rsi
            call        doCmp

            lea         c5a, %rdi
            lea         c5b, %rsi
            call        doCmp

            leave
            ret