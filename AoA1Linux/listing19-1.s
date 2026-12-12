# Listing 19-1
#
# cset membership with BT.  A cset is a 256-bit bitmap: bit N of the
# character set lives in byte N/8, bit N%8.  BT takes the character
# code in a register as a bit offset into the whole memory bit string,
# so one instruction tests any of the 256 bits without computing a
# byte index or a mask.
#
# The TEST form below does that indexing by hand (byte = code/8,
# mask = 1 << (code%8)) and must agree with BT for every character.
# The program builds the vowel set {a,e,i,o,u} at run time with BTS,
# then tests eight characters with both forms.
#
#   $gcc -o listing19-1 -fno-pie -no-pie c.cpp listing19-1.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-1"
fmtTest:    .asciz      "'%c' (0x%02x) in {a,e,i,o,u}: bt=%d test=%d  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"

# The characters packed into the set, and the characters to test.
# The test string is "aeiou" plus four non-members (x, B, z and 0).
# B shares no bit with the lower case vowel set.

vowelChar:  .ascii      "aeiou"
testChar:   .ascii      "aeixuBz0"

            .equ        vowelCnt, 5
            .equ        testCnt, 8

            .data
            .balign 16
vowels:     .fill       32, 1, 0

            .text
            .extern     printf

# l191_add: add a character to a set.
#
#   %rdi = cset, %ecx = character code (0..255)

l191_add:
            btsq        %rcx, (%rdi)
            ret

# l191_hasBT: test membership with BT.
#
#   %rdi = cset, %ecx = character code
#   Returns %eax = 1 when the character is a member, 0 otherwise.

l191_hasBT:
            btq         %rcx, (%rdi)
            setc        %al
            movzbl      %al, %eax
            ret

# l191_hasTEST: the same test, written with TEST.  The byte index and
# the bit mask are computed with shifts and AND instead of letting BT
# use the register bit offset.

l191_hasTEST:
            mov         %ecx, %edx          # keep the code
            mov         $1, %r8d
            and         $7, %ecx
            shl         %cl, %r8d           # mask = 1 << (code % 8)
            mov         %edx, %eax
            shr         $3, %eax            # byte = code / 8
            testb       %r8b, (%rdi,%rax)
            setne       %al
            movzbl      %al, %eax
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

# Build {a,e,i,o,u} with BTS.  The set is a 32-byte run of zeros, so
# the resulting bit positions 97, 101, 105, 111 and 117 are set.

            movl        $0, -4(%rbp)
1:          movslq      -4(%rbp), %rax
            lea         vowelChar, %r10
            movzbl      (%r10,%rax), %ecx
            lea         vowels, %rdi
            call        l191_add
            incl        -4(%rbp)
            cmpl        $vowelCnt, -4(%rbp)
            jl          1b

# Test each character both ways and report whether the answers agree.

            movl        $0, -4(%rbp)
2:          movslq      -4(%rbp), %rax
            lea         testChar, %r10
            movzbl      (%r10,%rax), %ecx
            movl        %ecx, -8(%rbp)      # character under test

            lea         vowels, %rdi
            call        l191_hasBT
            movl        %eax, -12(%rbp)     # BT result

            lea         vowels, %rdi
            movl        -8(%rbp), %ecx
            call        l191_hasTEST
            movl        %eax, -16(%rbp)     # TEST result

            lea         failStr, %r9
            movl        -12(%rbp), %eax
            cmpl        -16(%rbp), %eax
            jne         3f
            lea         okStr, %r9
3:          mov         $0, %al
            lea         fmtTest, %rdi
            movl        -8(%rbp), %esi
            movl        -8(%rbp), %edx
            movl        -12(%rbp), %ecx
            movl        -16(%rbp), %r8d
            call        printf

            incl        -4(%rbp)
            cmpl        $testCnt, -4(%rbp)
            jl          2b

            leave
            ret