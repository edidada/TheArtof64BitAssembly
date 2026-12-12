# Listing 13-6
#
# Building lookup tables with macros. Gas has no FORC, so a single macro
# emits each 256-byte table from three .rept blocks: the bytes below the
# source letter range, the 26 letters shifted by \delta, and the bytes
# above the range. Not one of the 256 entries is written by hand.
#
# lcToUC turns 'a'..'z' into 'A'..'Z', UCTolc does the reverse; every
# other byte maps to itself, so the tables can be indexed by any byte.
#
#   $gcc -o listing13-6 -fno-pie -no-pie c.cpp listing13-6.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-6"
fmtUC:      .asciz      "testString converted to UC:\n%s\n"
fmtLC:      .asciz      "testString converted to LC:\n%s\n"

testString: .ascii      "This is a test string\n"
            .ascii      "Containing UPPER CASE\n"
            .asciz      "and lower case chars\n"

# caseTable first, delta
#
#   \first = value of the first letter of the range to shift ('a' = 97,
#            'A' = 65)
#   \delta = amount added to the 26 letters of that range

            .macro      caseTable first, delta
            .set        ch, 0
            .rept       \first
            .byte       ch
            .set        ch, ch+1
            .endr
            .rept       26
            .byte       ch + (\delta)
            .set        ch, ch+1
            .endr
            .rept       256 - \first - 26
            .byte       ch
            .set        ch, ch+1
            .endr
            .endm

            .balign     4
lcToUC:     caseTable   97, -32              # 97 = 'a', 65 = 'A'
UCTolc:     caseTable   65, 32               # 65 = 'A', 97 = 'a'

            .data
toUC:       .fill       256, 1, 0
toLc:       .fill       256, 1, 0

            .text
            .extern     printf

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
            sub         $32, %rsp

# Convert testString to upper case, one byte at a time.

            lea         testString, %rsi
            lea         toUC, %rdi
            lea         lcToUC, %r10
1:          movzbl      (%rsi), %eax
            testb       %al, %al
            je          2f
            movzbl      (%r10,%rax), %eax
            movb        %al, (%rdi)
            inc         %rsi
            inc         %rdi
            jmp         1b
2:          movb        $0, (%rdi)

            mov         $0, %al
            lea         fmtUC, %rdi
            lea         toUC, %rsi
            call        printf

# Now the same string in lower case.

            lea         testString, %rsi
            lea         toLc, %rdi
            lea         UCTolc, %r10
3:          movzbl      (%rsi), %eax
            testb       %al, %al
            je          4f
            movzbl      (%r10,%rax), %eax
            movb        %al, (%rdi)
            inc         %rsi
            inc         %rdi
            jmp         3b
4:          movb        $0, (%rdi)

            mov         $0, %al
            lea         fmtLC, %rdi
            lea         toLc, %rsi
            call        printf

            leave
            ret