# Listing 17-2
#
# memset: a naive byte loop and a rep stosb version.  Instead of the
# book's 1 MB timing arrays this uses a 64-byte buffer bracketed by
# guard bytes, so overwrites before or after the block are detected.
#
#   $gcc -o listing17-2 -fno-pie -no-pie c.cpp listing17-2.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 17-2"
fmtA:       .asciz      "memset_bytes(buf,0x41,32) -> %s\n"
fmtB:       .asciz      "memset_rep(buf,0,64)      -> %s\n"
fmtC:       .asciz      "memset_rep(buf,0x78,5)    -> [%s]\n"
fmtD:       .asciz      "memset_bytes(buf,0x79,8)  -> [%s]\n"
okStr:      .asciz      "OK"
badStr:     .asciz      "FAIL"

            .data
            .balign     8
leadGuard:  .byte       0x55
buf:        .fill       64, 1, 0xaa
tailGuard:  .byte       0x55
errCount:   .long       0

            .text
            .extern     printf

# Compare one byte with the expected value, counting mismatches.

            .macro      EXPECT addr, val
            cmpb        $\val, \addr
            je          9f
            incl        errCount
9:
            .endm

# memset_bytes- %rdi = dest, %esi = fill byte, %rdx = count.
# Returns dest in RAX.

memset_bytes:
            mov         %rdi, %r9
            mov         %esi, %eax
            test        %rdx, %rdx
            jz          2f
1:          movb        %al, (%rdi)
            inc         %rdi
            dec         %rdx
            jnz         1b
2:          mov         %r9, %rax
            ret

# memset_rep- same arguments, implemented with rep stosb.

memset_rep:
            push        %rdi
            mov         %rdi, %r9
            mov         %esi, %eax
            mov         %rdx, %rcx
            cld
            rep stosb
            mov         %r9, %rax
            pop         %rdi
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

# Case A: the byte loop fills the first 32 bytes with 0x41.

            lea         buf, %rdi
            mov         $0x41, %esi
            mov         $32, %edx
            call        memset_bytes

            movl        $0, errCount
            lea         buf, %r10
            EXPECT      (%r10), 0x41
            EXPECT      31(%r10), 0x41
            EXPECT      32(%r10), 0xaa
            EXPECT      leadGuard, 0x55
            EXPECT      tailGuard, 0x55

            lea         badStr, %rsi
            cmpl        $0, errCount
            jne         1f
            lea         okStr, %rsi
1:          mov         $0, %al
            lea         fmtA, %rdi
            call        printf

# Case B: rep stosb zeroes the whole 64-byte block.

            lea         buf, %rdi
            xor         %esi, %esi
            mov         $64, %edx
            call        memset_rep

            movl        $0, errCount
            lea         buf, %r10
            EXPECT      (%r10), 0
            EXPECT      16(%r10), 0
            EXPECT      63(%r10), 0
            EXPECT      leadGuard, 0x55
            EXPECT      tailGuard, 0x55

            lea         badStr, %rsi
            cmpl        $0, errCount
            jne         2f
            lea         okStr, %rsi
2:          mov         $0, %al
            lea         fmtB, %rdi
            call        printf

# Case C: five 0x78 bytes on the zeroed buffer gives a printable string.

            lea         buf, %rdi
            mov         $0x78, %esi
            mov         $5, %edx
            call        memset_rep

            mov         $0, %al
            lea         fmtC, %rdi
            lea         buf, %rsi
            call        printf

# Case D: eight 0x79 bytes, the buffer is still zero past byte 8.

            lea         buf, %rdi
            mov         $0x79, %esi
            mov         $8, %edx
            call        memset_bytes

            mov         $0, %al
            lea         fmtD, %rdi
            lea         buf, %rsi
            call        printf

            leave
            ret