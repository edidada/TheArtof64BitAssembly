# Listing 19-3
#
# Removing characters from a cset: BTR versus AND with an inverted mask.
#
# Two identical sets are built at run time with BTS.  The same four
# characters are then removed from each set, one set with BTR and the
# other with the hand-written "shift, NOT, AND" sequence.  The program
# prints the member counts before and after the deletions, compares the
# resulting bitmaps, and checks that the deleted characters are gone
# while the remaining characters are still members.
#
#   $gcc -o listing19-3 -fno-pie -no-pie c.cpp listing19-3.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-3"
fmtBefore:  .asciz      "before delete: btr=%llu and=%llu (expected %llu)  %s\n"
fmtAfter:   .asciz      "after delete:  btr=%llu and=%llu (expected %llu), bitmaps same=%d  %s\n"
fmtCheck:   .asciz      "deleted still present=%d (want 0), kept present=%d (want %llu)  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"

# Sixteen members, then four of them removed; twelve remain.

keepChar:   .ascii      "abcdefghijklmnop"
delChar:    .ascii      "cflp"

            .equ        keepCnt, 16
            .equ        delCnt, 4
            .equ        finalCnt, 12

            .data
            .balign 16
csetBTR:    .fill       32, 1, 0
            .balign 16
csetAND:    .fill       32, 1, 0

            .text
            .extern     printf

# l193_add: %rdi = cset, %ecx = character code.

l193_add:
            btsq        %rcx, (%rdi)
            ret

# l193_delBTR: remove a character with BTR.
#
#   %rdi = cset, %ecx = character code

l193_delBTR:
            btrq        %rcx, (%rdi)
            ret

# l193_delAND: remove the same character with AND and an inverted mask.

l193_delAND:
            mov         %ecx, %eax
            and         $7, %ecx
            shr         $3, %eax            # byte index = code / 8
            mov         $1, %edx
            shl         %cl, %edx           # mask = 1 << (code % 8)
            not         %edx
            andb        %dl, (%rdi,%rax)
            ret

# l193_has: %rdi = cset, %ecx = character code.  %eax = 1/0.

l193_has:
            btq         %rcx, (%rdi)
            setc        %al
            movzbl      %al, %eax
            ret

# l193_count: %rdi = cset.  Returns %rax = number of members.

l193_count:
            xor         %eax, %eax
            xor         %ecx, %ecx
1:          btq         %rcx, (%rdi)
            jnc         2f
            inc         %rax
2:          inc         %rcx
            cmpq        $256, %rcx
            jb          1b
            ret

# l193_same: compare two 32-byte sets.
#
#   %rdi = first set, %rsi = second set
#   Returns %eax = 1 when all 32 bytes match, 0 otherwise.

l193_same:
            mov         (%rdi), %rax
            cmp         (%rsi), %rax
            jne         1f
            mov         8(%rdi), %rax
            cmp         8(%rsi), %rax
            jne         1f
            mov         16(%rdi), %rax
            cmp         16(%rsi), %rax
            jne         1f
            mov         24(%rdi), %rax
            cmp         24(%rsi), %rax
            jne         1f
            mov         $1, %eax
            ret
1:          xor         %eax, %eax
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

# Build the same sixteen-character set twice.

            movl        $0, -4(%rbp)
1:          movslq      -4(%rbp), %rax
            lea         keepChar, %r10
            movzbl      (%r10,%rax), %ecx
            movl        %ecx, -8(%rbp)

            lea         csetBTR, %rdi
            call        l193_add

            lea         csetAND, %rdi
            movl        -8(%rbp), %ecx
            call        l193_add

            incl        -4(%rbp)
            cmpl        $keepCnt, -4(%rbp)
            jl          1b

# Count the members before deleting anything.

            lea         csetBTR, %rdi
            call        l193_count
            movq        %rax, -16(%rbp)

            lea         csetAND, %rdi
            call        l193_count
            movq        %rax, -24(%rbp)

            lea         failStr, %r8
            cmpq        $keepCnt, -16(%rbp)
            jne         2f
            cmpq        $keepCnt, -24(%rbp)
            jne         2f
            lea         okStr, %r8
2:          mov         $0, %al
            lea         fmtBefore, %rdi
            mov         -16(%rbp), %rsi
            mov         -24(%rbp), %rdx
            mov         $keepCnt, %ecx
            call        printf

# Delete c, f, l and p from both sets, one method per set.

            movl        $0, -4(%rbp)
3:          movslq      -4(%rbp), %rax
            lea         delChar, %r10
            movzbl      (%r10,%rax), %ecx
            movl        %ecx, -8(%rbp)

            lea         csetBTR, %rdi
            call        l193_delBTR

            lea         csetAND, %rdi
            movl        -8(%rbp), %ecx
            call        l193_delAND

            incl        -4(%rbp)
            cmpl        $delCnt, -4(%rbp)
            jl          3b

# Count again and compare the two bitmaps.

            lea         csetBTR, %rdi
            call        l193_count
            movq        %rax, -16(%rbp)

            lea         csetAND, %rdi
            call        l193_count
            movq        %rax, -24(%rbp)

            lea         csetBTR, %rdi
            lea         csetAND, %rsi
            call        l193_same
            movl        %eax, -28(%rbp)

            lea         failStr, %r9
            cmpq        $finalCnt, -16(%rbp)
            jne         4f
            cmpq        $finalCnt, -24(%rbp)
            jne         4f
            cmpl        $0, -28(%rbp)
            je          4f
            lea         okStr, %r9
4:          mov         $0, %al
            lea         fmtAfter, %rdi
            mov         -16(%rbp), %rsi
            mov         -24(%rbp), %rdx
            mov         $finalCnt, %ecx
            mov         -28(%rbp), %r8d
            call        printf

# Verify membership directly: the four deleted characters must be gone
# from both sets, and the twelve remaining characters must still be
# present.

            movl        $0, -32(%rbp)       # deleted characters found
            movl        $0, -4(%rbp)
5:          movslq      -4(%rbp), %rax
            lea         delChar, %r10
            movzbl      (%r10,%rax), %ecx
            movl        %ecx, -8(%rbp)

            lea         csetBTR, %rdi
            call        l193_has
            addl        %eax, -32(%rbp)

            lea         csetAND, %rdi
            movl        -8(%rbp), %ecx
            call        l193_has
            addl        %eax, -32(%rbp)

            incl        -4(%rbp)
            cmpl        $delCnt, -4(%rbp)
            jl          5b

            movl        $0, -36(%rbp)       # kept characters found
            movl        $0, -4(%rbp)
6:          movslq      -4(%rbp), %rax
            lea         keepChar, %r10
            movzbl      (%r10,%rax), %ecx
            movl        %ecx, -8(%rbp)

            lea         csetBTR, %rdi
            call        l193_has
            addl        %eax, -36(%rbp)

            lea         csetAND, %rdi
            movl        -8(%rbp), %ecx
            call        l193_has
            addl        %eax, -36(%rbp)

            incl        -4(%rbp)
            cmpl        $keepCnt, -4(%rbp)
            jl          6b

# Each kept character is tested against both sets, so a correct run
# reports 24 hits; the deleted characters must report none.

            lea         failStr, %r8
            cmpl        $0, -32(%rbp)
            jne         7f
            cmpl        $keepCnt*2, -36(%rbp)
            jne         7f
            lea         okStr, %r8
7:          mov         $0, %al
            lea         fmtCheck, %rdi
            mov         -32(%rbp), %esi
            mov         -36(%rbp), %edx
            mov         $keepCnt*2, %ecx
            call        printf

            leave
            ret