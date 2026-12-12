# Listing 17-1
#
# strlen: a naive byte-at-a-time version and a qword-at-a-time version.
# The book times the two routines over 256 generated strings; here a
# handful of fixed strings is used so the program stays fast.
#
#   $gcc -o listing17-1 -fno-pie -no-pie c.cpp listing17-1.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 17-1"
fmtRes:     .asciz      "strlen(\"%s\")  naive=%lu  qword=%lu  %s\n"
okStr:      .asciz      "OK"
badStr:     .asciz      "FAIL"

            .data
s0:         .asciz      ""
s1:         .asciz      "A"
s2:         .asciz      "Hello, world!"
s3:         .asciz      "The Art of 64-bit Assembly"
s4:         .asciz      "0123456789ABCDEF"

            .text
            .extern     printf

# strlen_naive- %rdi points at the string, length returned in RAX.

strlen_naive:
            xor         %eax, %eax
1:          cmpb        $0, (%rdi,%rax)
            je          2f
            inc         %rax
            jmp         1b
2:          ret

# strlen_qword- reads eight bytes at a time and finds the lowest zero
# byte with the classic (x - 0x0101..) & ~x & 0x8080.. mask.

strlen_qword:
            mov         %rdi, %rax
            movabs      $0x0101010101010101, %r9
            movabs      $0x8080808080808080, %r10
1:          mov         (%rax), %rdx
            mov         %rdx, %r8
            sub         %r9, %r8
            not         %rdx
            and         %rdx, %r8
            and         %r10, %r8
            jnz         2f
            add         $8, %rax
            jmp         1b
2:          bsf         %r8, %r8
            shr         $3, %r8
            add         %r8, %rax
            sub         %rdi, %rax
            ret

# checkLen- %rdi = string, %esi = expected length.  Runs both versions
# and prints one line with the two results and the verdict.

checkLen:
            push        %rbp
            mov         %rsp, %rbp
            sub         $48, %rsp

            mov         %rdi, -8(%rbp)
            mov         %esi, -12(%rbp)

            call        strlen_naive
            mov         %rax, -24(%rbp)

            mov         -8(%rbp), %rdi
            call        strlen_qword
            mov         %rax, -32(%rbp)

            mov         -12(%rbp), %eax
            lea         badStr, %r10
            cmp         %rax, -24(%rbp)
            jne         1f
            cmp         %rax, -32(%rbp)
            jne         1f
            lea         okStr, %r10
1:          mov         $0, %al
            lea         fmtRes, %rdi
            mov         -8(%rbp), %rsi
            mov         -24(%rbp), %rdx
            mov         -32(%rbp), %rcx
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

            lea         s0, %rdi
            mov         $0, %esi
            call        checkLen

            lea         s1, %rdi
            mov         $1, %esi
            call        checkLen

            lea         s2, %rdi
            mov         $13, %esi
            call        checkLen

            lea         s3, %rdi
            mov         $26, %esi
            call        checkLen

            lea         s4, %rdi
            mov         $16, %esi
            call        checkLen

            leave
            ret