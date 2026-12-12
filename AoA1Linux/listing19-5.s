# Listing 19-5
#
# csetToString: expand a character set into a string of its members.
#
# The set is scanned from character code 0 to 255; every set bit emits
# its character code, so the result is in ascending order.  At most 256
# characters plus the zero terminator are produced.  The program builds
# four sets at run time and prints each string with its length.
#
#   $gcc -o listing19-5 -fno-pie -no-pie c.cpp listing19-5.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-5"
fmtLine:    .asciz      "%-8s '%s' length=%llu  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
emptyName:  .asciz      "empty"
vowelName:  .asciz      "vowels"
digitName:  .asciz      "digits"
upperName:  .asciz      "A-Z"

# Characters used to build the vowel set.

vowelChar:  .ascii      "aeiou"

            .equ        vowelCnt, 5
            .equ        capacity, 256

            .data
            .balign 16
emptyCset:  .fill       32, 1, 0
            .balign 16
vowelCset:  .fill       32, 1, 0
            .balign 16
digitCset:  .fill       32, 1, 0
            .balign 16
upperCset:  .fill       32, 1, 0

# Room for all 256 characters plus the zero terminator:

result:     .fill       300, 1, 0

            .text
            .extern     printf

# l195_add: %rdi = cset, %ecx = character code.

l195_add:
            btsq        %rcx, (%rdi)
            ret

# l195_toString: expand a set into a zero-terminated string.
#
#   %rdi = cset, %rsi = destination buffer, %edx = capacity
#
# Returns %rax = number of characters stored.  When the set does not
# fit, the destination is set to the empty string and -1 is returned.

l195_toString:
            xor         %eax, %eax          # output length
            xor         %ecx, %ecx          # character code
1:          cmp         $256, %ecx
            jae         3f
            btq         %rcx, (%rdi)
            jnc         2f
            cmpl        %edx, %eax          # room for one more?
            jae         4f
            mov         %cl, (%rsi,%rax)
            inc         %rax
2:          inc         %ecx
            jmp         1b
3:          movb        $0, (%rsi,%rax)
            ret
4:          movb        $0, (%rsi)
            mov         $-1, %rax
            ret

# l195_show: expand one set and print the string and its length.
#
#   %rdi = cset, %rsi = set name, %edx = expected length

l195_show:
            push        %rbx
            push        %r12
            push        %r13

            mov         %rsi, %rbx          # set name
            mov         %edx, %r12d         # expected length
            lea         result, %rsi
            mov         $capacity, %edx
            call        l195_toString
            mov         %rax, %r13          # length (or -1)

            lea         failStr, %r8
            cmpl        %r12d, %r13d
            jne         1f
            lea         okStr, %r8
1:          mov         $0, %al
            lea         fmtLine, %rdi
            mov         %rbx, %rsi
            lea         result, %rdx
            mov         %r13, %rcx
            call        printf

            pop         %r13
            pop         %r12
            pop         %rbx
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

# Vowel set {a,e,i,o,u}.

            movl        $0, -4(%rbp)
1:          movslq      -4(%rbp), %rax
            lea         vowelChar, %r10
            movzbl      (%r10,%rax), %ecx
            lea         vowelCset, %rdi
            call        l195_add
            incl        -4(%rbp)
            cmpl        $vowelCnt, -4(%rbp)
            jl          1b

# Numeric set: '0'-'9'.

            movl        $0x30, -4(%rbp)
2:          cmpl        $0x3a, -4(%rbp)
            jge         3f
            lea         digitCset, %rdi
            movl        -4(%rbp), %ecx
            call        l195_add
            incl        -4(%rbp)
            jmp         2b
3:
# Upper case set: 'A'-'Z'.

            movl        $0x41, -4(%rbp)
4:          cmpl        $0x5b, -4(%rbp)
            jge         5f
            lea         upperCset, %rdi
            movl        -4(%rbp), %ecx
            call        l195_add
            incl        -4(%rbp)
            jmp         4b
5:
# Expand and print each set.  The empty set still produces "".

            lea         emptyCset, %rdi
            lea         emptyName, %rsi
            mov         $0, %edx
            call        l195_show

            lea         vowelCset, %rdi
            lea         vowelName, %rsi
            mov         $vowelCnt, %edx
            call        l195_show

            lea         digitCset, %rdi
            lea         digitName, %rsi
            mov         $10, %edx
            call        l195_show

            lea         upperCset, %rdi
            lea         upperName, %rsi
            mov         $26, %edx
            call        l195_show

            leave
            ret