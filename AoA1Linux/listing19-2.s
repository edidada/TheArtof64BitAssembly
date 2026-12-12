# Listing 19-2
#
# Adding characters to a cset: BTS versus a hand-written OR.
#
# BTS takes the character code in a register and adds the character in
# one instruction.  The OR form computes the byte index (code/8) and
# the bit mask (1 << code%8) itself and ORs the mask into that byte.
#
# Both sets below receive the same seventeen characters; the program
# prints the four qwords of each bitmap, compares all 32 bytes, and
# counts the members of each set.
#
#   $gcc -o listing19-2 -fno-pie -no-pie c.cpp listing19-2.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-2"
fmtSet:     .asciz      "%-4s bitmap = %016lx %016lx %016lx %016lx\n"
fmtCount:   .asciz      "members: bts=%llu, or=%llu  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
btsName:    .asciz      "bts"
orName:     .asciz      "or"

# Members: a-f, A, Z, 0, 9, x, y, z, '~' (0x7e) and three high codes
# (0xb5, 0xc1, 0xfe).  The touched bytes span 6 through 31, so all four
# qwords of the bitmap are non-zero and a mistake in the byte index
# shows up in the printed bitmap.

addChar:    .byte       0x61, 0x62, 0x63, 0x64, 0x65, 0x66
            .byte       0x41, 0x5a, 0x30, 0x39, 0x78, 0x79, 0x7a, 0x7e
            .byte       0xb5, 0xc1, 0xfe

            .equ        addCnt, 17

            .data
            .balign 16
csetBTS:    .fill       32, 1, 0
            .balign 16
csetOR:     .fill       32, 1, 0

            .text
            .extern     printf

# l192_addBTS: %rdi = cset, %ecx = character code.

l192_addBTS:
            btsq        %rcx, (%rdi)
            ret

# l192_addOR: the same operation by hand.
#
#   %rdi = cset, %ecx = character code

l192_addOR:
            mov         %ecx, %eax
            and         $7, %ecx
            shr         $3, %eax            # byte index = code / 8
            mov         $1, %edx
            shl         %cl, %edx           # mask = 1 << (code % 8)
            orb         %dl, (%rdi,%rax)
            ret

# l192_count: %rdi = cset.  Returns %rax = number of members.

l192_count:
            xor         %eax, %eax
            xor         %ecx, %ecx
1:          btq         %rcx, (%rdi)
            jnc         2f
            inc         %rax
2:          inc         %rcx
            cmpq        $256, %rcx
            jb          1b
            ret

# l192_same: compare two 32-byte sets.
#
#   %rdi = first set, %rsi = second set
#   Returns %eax = 1 when all 32 bytes match, 0 otherwise.

l192_same:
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

# Add each character to both sets, using a different method for each.

            movl        $0, -4(%rbp)
1:          movslq      -4(%rbp), %rax
            lea         addChar, %r10
            movzbl      (%r10,%rax), %ecx
            movl        %ecx, -8(%rbp)

            lea         csetBTS, %rdi
            call        l192_addBTS

            lea         csetOR, %rdi
            movl        -8(%rbp), %ecx
            call        l192_addOR

            incl        -4(%rbp)
            cmpl        $addCnt, -4(%rbp)
            jl          1b

# Count the members of each set and compare the bitmaps.

            lea         csetBTS, %rdi
            call        l192_count
            movq        %rax, -16(%rbp)

            lea         csetOR, %rdi
            call        l192_count
            movq        %rax, -24(%rbp)

            lea         csetBTS, %rdi
            lea         csetOR, %rsi
            call        l192_same
            movl        %eax, -28(%rbp)

# Print both bitmaps as four 64-bit words.

            lea         btsName, %rsi
            lea         fmtSet, %rdi
            mov         csetBTS, %rdx
            mov         csetBTS+8, %rcx
            mov         csetBTS+16, %r8
            mov         csetBTS+24, %r9
            mov         $0, %al
            call        printf

            lea         orName, %rsi
            lea         fmtSet, %rdi
            mov         csetOR, %rdx
            mov         csetOR+8, %rcx
            mov         csetOR+16, %r8
            mov         csetOR+24, %r9
            mov         $0, %al
            call        printf

# Report the two member counts and whether both methods agree.

            lea         failStr, %rcx
            cmpl        $1, -28(%rbp)
            jne         2f
            mov         -16(%rbp), %rax
            cmpq        -24(%rbp), %rax
            jne         2f
            lea         okStr, %rcx
2:          mov         $0, %al
            lea         fmtCount, %rdi
            mov         -16(%rbp), %rsi
            mov         -24(%rbp), %rdx
            call        printf

            leave
            ret