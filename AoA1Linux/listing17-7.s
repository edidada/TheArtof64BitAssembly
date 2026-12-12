# Listing 17-7
#
# strspn / strcspn: byte-at-a-time scans.  strspn counts the leading
# characters contained in a character set, strcspn counts the leading
# characters not contained in it.  A few fixed cases are printed with
# their expected values.
#
#   $gcc -o listing17-7 -fno-pie -no-pie c.cpp listing17-7.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 17-7"
fmtSpan:    .asciz      "%s  strspn(\"%s\",\"%s\")=%lu  strcspn=%lu\n"
okStr:      .asciz      "OK  "
badStr:     .asciz      "FAIL"

            .data
s1:         .asciz      "12345abc"
s2:         .asciz      "hello world"
s3:         .asciz      "abcabcxyz"
s4:         .asciz      "xyz"
s5:         .asciz      ""
cs1:        .asciz      "0123456789"
cs2:        .asciz      " "
cs3:        .asciz      "abc"
cs4:        .asciz      "abc"
cs5:        .asciz      "abc"

            .text
            .extern     printf

# strspn_byte- %rdi = string, %rsi = character set.  Returns the number
# of leading characters that appear in the set.

strspn_byte:
            xor         %eax, %eax
1:          movzbl      (%rdi,%rax), %edx
            testb       %dl, %dl
            jz          4f
            mov         %rsi, %r9
2:          movzbl      (%r9), %r8d
            testb       %r8b, %r8b
            jz          4f
            cmpb        %r8b, %dl
            je          3f
            inc         %r9
            jmp         2b
3:          inc         %rax
            jmp         1b
4:          ret

# strcspn_byte- %rdi = string, %rsi = character set.  Returns the number
# of leading characters that do not appear in the set.

strcspn_byte:
            xor         %eax, %eax
1:          movzbl      (%rdi,%rax), %edx
            testb       %dl, %dl
            jz          4f
            mov         %rsi, %r9
2:          movzbl      (%r9), %r8d
            testb       %r8b, %r8b
            jz          3f
            cmpb        %r8b, %dl
            je          4f
            inc         %r9
            jmp         2b
3:          inc         %rax
            jmp         1b
4:          ret

# doSpan- %rdi = string, %rsi = character set, %edx = expected strspn,
# %ecx = expected strcspn.  Runs both routines and prints the outcome.

doSpan:
            push        %rbp
            mov         %rsp, %rbp
            sub         $48, %rsp

            mov         %rdi, -8(%rbp)
            mov         %rsi, -16(%rbp)
            mov         %edx, -20(%rbp)
            mov         %ecx, -24(%rbp)

            call        strspn_byte
            mov         %rax, -32(%rbp)

            mov         -8(%rbp), %rdi
            mov         -16(%rbp), %rsi
            call        strcspn_byte
            mov         %rax, -40(%rbp)

            lea         badStr, %r10
            mov         -32(%rbp), %rax
            movslq      -20(%rbp), %rdx
            cmp         %rdx, %rax
            jne         1f
            mov         -40(%rbp), %rax
            movslq      -24(%rbp), %rdx
            cmp         %rdx, %rax
            jne         1f
            lea         okStr, %r10
1:          mov         $0, %al
            lea         fmtSpan, %rdi
            mov         %r10, %rsi
            mov         -8(%rbp), %rdx
            mov         -16(%rbp), %rcx
            mov         -32(%rbp), %r8
            mov         -40(%rbp), %r9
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

            lea         s1, %rdi
            lea         cs1, %rsi
            mov         $5, %edx
            mov         $0, %ecx
            call        doSpan

            lea         s2, %rdi
            lea         cs2, %rsi
            mov         $0, %edx
            mov         $5, %ecx
            call        doSpan

            lea         s3, %rdi
            lea         cs3, %rsi
            mov         $6, %edx
            mov         $0, %ecx
            call        doSpan

            lea         s4, %rdi
            lea         cs4, %rsi
            mov         $0, %edx
            mov         $3, %ecx
            call        doSpan

            lea         s5, %rdi
            lea         cs5, %rsi
            mov         $0, %edx
            mov         $0, %ecx
            call        doSpan

            leave
            ret