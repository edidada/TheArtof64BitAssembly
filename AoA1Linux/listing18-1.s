# Listing 18-1
#
# stringCpy: copy the character data of one string descriptor into another.
# A string descriptor is three quadwords: maxLen, the current length, and a
# pointer to the character buffer.
#
# l181_stringCpy: %rdi = destination descriptor, %rsi = source descriptor.
# Returns %rax = 1 when the copy succeeded, or 0 when the source does not
# fit in the destination (the destination is then left unchanged).  The
# copy includes the zero-terminating byte and the destination length is
# updated, so the printed length is the length statistics the book tracks.
#
#   $gcc -o listing18-1 -fno-pie -no-pie c.cpp listing18-1.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-1"
fmtLine:    .asciz      "%-8s('%s' -> '%s') ok=%d, len=%llu\n"
dstName:    .asciz      "copy"
smallName:  .asciz      "overflow"

            .data
            .balign 8
src:        .quad       32, 13, srcBuf
srcBuf:     .asciz      "Hello, World!"
            .fill       18, 1, 0

dst:        .quad       32, 0, dstBuf
dstBuf:     .fill       33, 1, 0

small:      .quad       5, 0, smallBuf
smallBuf:   .fill       6, 1, 0

            .text
            .extern     printf

# Print one copy result: the source text, the destination text, the
# returned status, and the new destination length.
#
#   %rdi = name, %rsi = source text, %rdx = destination text
#   %ecx = status, %r8 = destination length

l181_show:
            sub         $8, %rsp
            mov         %r8, %r9            # length is the sixth argument
            mov         %ecx, %r8d          # status is the fifth argument
            mov         %rdx, %rcx          # destination text
            mov         %rsi, %rdx          # source text
            mov         %rdi, %rsi          # name
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l181_stringCpy: %rdi = destination, %rsi = source.  %rax = 1/0.

l181_stringCpy:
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

# Copy "Hello, World!" into a 32-character destination.

            lea         dst, %rdi
            lea         src, %rsi
            call        l181_stringCpy
            mov         %eax, %ecx
            mov         dst+8, %r8
            lea         dstName, %rdi
            lea         srcBuf, %rsi
            mov         dst+16, %rdx
            call        l181_show

# A five-character destination cannot hold the 13-character source, so the
# copy reports failure and the destination keeps its empty contents.

            lea         small, %rdi
            lea         src, %rsi
            call        l181_stringCpy
            mov         %eax, %ecx
            mov         small+8, %r8
            lea         smallName, %rdi
            lea         srcBuf, %rsi
            mov         small+16, %rdx
            call        l181_show

            leave
            ret