# Listing 19-9
#
# stringTokenize: split a CSV-style string on a delimiter character set.
# The delimiter set is an ordinary 256-bit cset, built here from ';', ',',
# a space and a tab.  The routine works in place: every delimiter is
# replaced by a zero byte and the address of each token is stored in the
# caller's pointer array, so no heap storage is needed.
#
# l199_stringTokenize:
#   %rdi = string to tokenize, %rsi = cset, %rdx = pointer array,
#   %ecx = capacity of the array.  Returns the number of tokens in %rax.
#
# A fast SSE4.2 scanner would only speed up the delimiter search; the
# scalar BT loop below is used for every character, and the pcmpistri
# version is demonstrated separately in listing19-8.  The loop runs over
# a 26-character sample, far below one second.
#
#   $gcc -o listing19-9 -fno-pie -no-pie c.cpp listing19-9.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-9"
fmtCount:   .asciz      "%d components\n"
fmtToken:   .asciz      "%2d: '%s'\n"

            .data
            .balign 16
csvSet:     .fill       32, 1, 0

csvStr:     .ascii      "1, 2, 3,"
            .byte       0x09            # tab
            .asciz      "4, 5, 6, 7, 8; 90"

            .balign 8
components: .fill       128, 1, 0

            .text
            .extern     printf

# l199_addChar: add one character to the delimiter set.
#
#   %rdi = cset, %esi = character code.

l199_addChar:
            btsq        %rsi, (%rdi)
            ret

# l199_stringTokenize: split the string in place.
#
#   %rdi = string, %rsi = delimiter cset, %rdx = pointer array,
#   %ecx = array capacity.  Returns the token count in %rax.

l199_stringTokenize:
            xor         %eax, %eax          # token count
            mov         %rdi, %r8           # current position
1:          movzbl      (%r8), %r9d
            test        %r9b, %r9b
            jz          8f
            btq         %r9, (%rsi)
            jnc         2f
            inc         %r8                 # skip a delimiter
            jmp         1b

# The current character starts a token:

2:          cmp         %ecx, %eax
            jae         8f                  # no room left in the array
            mov         %r8, (%rdx,%rax,8)
            inc         %eax
3:          movzbl      (%r8), %r9d
            test        %r9b, %r9b
            jz          8f
            btq         %r9, (%rsi)
            jc          4f
            inc         %r8                 # still inside the token
            jmp         3b

# Terminate the token and move past the delimiter:

4:          movb        $0, (%r8)
            inc         %r8
            jmp         1b

8:          ret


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

# Build the delimiter set { ';', ',', ' ', tab }:

            lea         csvSet, %rdi
            mov         $0x3b, %esi
            call        l199_addChar
            lea         csvSet, %rdi
            mov         $0x2c, %esi
            call        l199_addChar
            lea         csvSet, %rdi
            mov         $0x20, %esi
            call        l199_addChar
            lea         csvSet, %rdi
            mov         $0x09, %esi
            call        l199_addChar

# Tokenize the sample string:

            lea         csvStr, %rdi
            lea         csvSet, %rsi
            lea         components, %rdx
            mov         $16, %ecx
            call        l199_stringTokenize
            mov         %eax, -8(%rbp)

            lea         fmtCount, %rdi
            mov         -8(%rbp), %esi
            mov         $0, %al
            call        printf

# Print every token:

            movl        $0, -4(%rbp)
1:          mov         -4(%rbp), %eax
            cmp         -8(%rbp), %eax
            jae         2f
            movslq      -4(%rbp), %rcx
            lea         components, %rax
            mov         (%rax,%rcx,8), %rdx
            mov         -4(%rbp), %esi
            lea         fmtToken, %rdi
            mov         $0, %al
            call        printf
            incl        -4(%rbp)
            jmp         1b

2:          leave
            ret