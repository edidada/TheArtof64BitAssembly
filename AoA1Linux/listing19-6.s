# Listing 19-6
#
# csetToRange: compress a 256-bit character set (cset) into the range
# notation the book uses, for example "0-9A-Za-z".  A cset is a 32-byte
# bitmap: bit N (0..255) belongs to character code N.  The scan walks one
# 16-byte block of the bitmap (128 characters) at a time with BT and closes
# a range whenever a gap appears, so a range may cross a 64-bit boundary.
# A hyphen is inserted between the two ends for readability; listing 19-7
# keeps the bare (first,last) byte pairs that pcmpistri expects.
#
# l196_csetToRange: %rdi = destination string, %rsi = cset.
# Returns %rax = number of characters stored in the destination.
#
# The empty set, the numeric set, the alphabetic set and the
# alphanumeric set are each printed on their own line.
#
#   $gcc -o listing19-6 -fno-pie -no-pie c.cpp listing19-6.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-6"
fmtRange:   .asciz      "%-14s '%s' (len=%d)\n"
nameEmpty:  .asciz      "empty"
nameDigit:  .asciz      "numerics"
nameAlpha:  .asciz      "alphabetics"
nameAlnum:  .asciz      "alphanumerics"

            .data
            .balign 16
emptySet:   .fill       32, 1, 0
numerics:   .fill       32, 1, 0
alphaSet:   .fill       32, 1, 0
alnumSet:   .fill       32, 1, 0
result:     .fill       512, 1, 0

            .text
            .extern     printf

# l196_addRange: mark every character in the inclusive range first..last.
#
#   %rdi = cset, %esi = first character code, %edx = last character code.

l196_addRange:
            mov         %esi, %ecx
1:          btsq        %rcx, (%rdi)
            inc         %ecx
            cmp         %edx, %ecx
            jbe         1b
            ret

# l196_putRange: append one range ("first-last") or one single character
# when first and last are equal.
#
#   %rdi = destination, %rsi = current index, %edx = first, %ecx = last
# Returns the updated index in %rax.

l196_putRange:
            mov         %rsi, %rax
            movb        %dl, (%rdi,%rax)
            inc         %rax
            cmp         %ecx, %edx
            je          1f
            movb        $0x2d, (%rdi,%rax)  # '-'
            inc         %rax
            movb        %cl, (%rdi,%rax)
            inc         %rax
1:          ret

# l196_csetToRange: convert a cset to range notation.
#
#   %rdi = destination string, %rsi = cset, returns the length in %rax.

l196_csetToRange:
            push        %rbx
            push        %r12
            push        %r13
            push        %r14
            push        %r15
            mov         %rdi, %r12          # destination
            mov         %rsi, %r13          # cset
            xor         %r14, %r14          # output index
            mov         $-1, %r15           # start of the open range
            xor         %ebx, %ebx          # first character of the 16-byte block
1:          xor         %r10d, %r10d        # character within the block
2:          lea         (%rbx,%r10), %r11   # character code
            btq         %r11, (%r13)
            jnc         3f
            cmpq        $-1, %r15
            jne         4f
            mov         %r11, %r15          # open a new range
            jmp         4f
3:          cmpq        $-1, %r15
            je          4f
            lea         -1(%r11), %rcx      # last character of the run
            mov         %r12, %rdi
            mov         %r14, %rsi
            mov         %r15d, %edx
            call        l196_putRange
            mov         %rax, %r14
            mov         $-1, %r15
4:          inc         %r10
            cmp         $128, %r10
            jb          2b
            add         $128, %rbx
            cmpq        $256, %rbx
            jb          1b

# Close a range that runs through character 255.

            cmpq        $-1, %r15
            je          5f
            mov         $255, %ecx
            mov         %r12, %rdi
            mov         %r14, %rsi
            mov         %r15d, %edx
            call        l196_putRange
            mov         %rax, %r14
5:          movb        $0, (%r12,%r14)
            mov         %r14, %rax
            pop         %r15
            pop         %r14
            pop         %r13
            pop         %r12
            pop         %rbx
            ret

# l196_show: convert one set and print the result.
#
#   %rdi = set name, %rsi = cset.

l196_show:
            push        %r12
            push        %r13
            push        %r14
            mov         %rdi, %r12
            mov         %rsi, %r13
            lea         result, %rdi
            mov         %r13, %rsi
            call        l196_csetToRange
            mov         %eax, %r14d
            lea         fmtRange, %rdi
            mov         %r12, %rsi
            lea         result, %rdx
            mov         %r14d, %ecx
            mov         $0, %al
            call        printf
            pop         %r14
            pop         %r13
            pop         %r12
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

# Build the numeric set, 0-9:

            lea         numerics, %rdi
            mov         $0x30, %esi
            mov         $0x39, %edx
            call        l196_addRange

# Build the alphabetic set, A-Z and a-z:

            lea         alphaSet, %rdi
            mov         $0x41, %esi
            mov         $0x5a, %edx
            call        l196_addRange
            lea         alphaSet, %rdi
            mov         $0x61, %esi
            mov         $0x7a, %edx
            call        l196_addRange

# Build the alphanumeric set, 0-9, A-Z and a-z:

            lea         alnumSet, %rdi
            mov         $0x30, %esi
            mov         $0x39, %edx
            call        l196_addRange
            lea         alnumSet, %rdi
            mov         $0x41, %esi
            mov         $0x5a, %edx
            call        l196_addRange
            lea         alnumSet, %rdi
            mov         $0x61, %esi
            mov         $0x7a, %edx
            call        l196_addRange

# Print one line per set.  The empty set has no bits set:

            lea         nameEmpty, %rdi
            lea         emptySet, %rsi
            call        l196_show

            lea         nameDigit, %rdi
            lea         numerics, %rsi
            call        l196_show

            lea         nameAlpha, %rdi
            lea         alphaSet, %rsi
            call        l196_show

            lea         nameAlnum, %rdi
            lea         alnumSet, %rsi
            call        l196_show

            leave
            ret