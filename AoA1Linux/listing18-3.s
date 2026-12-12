# Listing 18-3
#
# The string structure and the functions that initialize and copy it.  A
# string descriptor is three quadwords: maxLen, the current length, and a
# pointer to the character buffer.
#
# l183_stringInit: %rdi = descriptor, %rsi = length, %edx = fill character.
# Fills the buffer with the character, zero-terminates it, and records the
# length.  Returns %rax = 1, or 0 when the length exceeds maxLen.
#
# l183_stringCpy: %rdi = destination, %rsi = source.  %rax = 1/0.
#
# The program prints the whole structure (maxLen, len, text) after each
# operation, which is how the chapter inspects a string object.
#
#   $gcc -o listing18-3 -fno-pie -no-pie c.cpp listing18-3.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-3"
fmtLine:    .asciz      "%-8s: maxLen=%llu, len=%llu, text='%s'\n"
initName:   .asciz      "init"
copyName:   .asciz      "copy"
srcName:    .asciz      "source"

            .data
            .balign 8
s1:         .quad       32, 0, s1Buf
s1Buf:      .fill       33, 1, 0

s2:         .quad       32, 13, s2Buf
s2Buf:      .asciz      "Hello, World!"
            .fill       18, 1, 0

            .text
            .extern     printf

# Print one structure: its name, maxLen, len, and the character data.
#
#   %rdi = name, %rsi = maxLen, %rdx = len, %rcx = text

l183_show:
            sub         $8, %rsp
            mov         %rcx, %r8
            mov         %rdx, %rcx
            mov         %rsi, %rdx
            mov         %rdi, %rsi
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l183_stringInit: %rdi = descriptor, %rsi = length, %edx = fill character.
# %rax = 1/0.

l183_stringInit:
            cmpq        (%rdi), %rsi        # length must fit maxLen
            ja          3f
            mov         16(%rdi), %r8       # buffer
            xor         %ecx, %ecx
1:          cmpq        %rsi, %rcx
            jae         2f
            movb        %dl, (%r8,%rcx)
            inc         %rcx
            jmp         1b
2:          movb        $0, (%r8,%rsi)       # zero-terminate the data
            mov         %rsi, 8(%rdi)       # store the new length
            mov         $1, %eax
            ret
3:          xor         %eax, %eax
            ret

# l183_stringCpy: %rdi = destination, %rsi = source.  %rax = 1/0.

l183_stringCpy:
            mov         8(%rsi), %rcx       # source length
            cmpq        (%rdi), %rcx        # does it fit the destination?
            ja          3f
            mov         16(%rsi), %r8       # source buffer
            mov         16(%rdi), %r9       # destination buffer
            xor         %rdx, %rdx
1:          movb        (%r8,%rdx), %al
            movb        %al, (%r9,%rdx)
            testb       %al, %al            # copy the zero byte as well
            jz          2f
            inc         %rdx
            jmp         1b
2:          mov         %rcx, 8(%rdi)       # store the new length
            mov         $1, %eax
            ret
3:          xor         %eax, %eax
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

# Initialize the first string with eight periods.

            lea         s1, %rdi
            mov         $8, %esi
            mov         $0x2e, %edx         # '.'
            call        l183_stringInit

            lea         initName, %rdi
            mov         s1, %rsi
            mov         s1+8, %rdx
            mov         s1+16, %rcx
            call        l183_show

# Copy "Hello, World!" over the initialized data.

            lea         s1, %rdi
            lea         s2, %rsi
            call        l183_stringCpy

            lea         copyName, %rdi
            mov         s1, %rsi
            mov         s1+8, %rdx
            mov         s1+16, %rcx
            call        l183_show

# Show the source structure for comparison.

            lea         srcName, %rdi
            mov         s2, %rsi
            mov         s2+8, %rdx
            mov         s2+16, %rcx
            call        l183_show

            leave
            ret