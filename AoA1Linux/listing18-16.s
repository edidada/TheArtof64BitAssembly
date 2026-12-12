# Listing 18-16
#
# stringUpper / stringLower: convert the alphabetic characters of a string
# descriptor in place.  A descriptor is three quadwords: maxLen, the current
# length, and a pointer to the character buffer.
#
# Both routines use a 256-byte translation table that is built once at the
# start of the program:
#
#   upperTab   identity mapping with 'a'..'z' mapped to 'A'..'Z'
#   lowerTab   identity mapping with 'A'..'Z' mapped to 'a'..'z'
#
# Every other byte, including digits and punctuation, maps to itself, so a
# table lookup converts exactly the letters and nothing else.
#
#   $gcc -o listing18-16 -fno-pie -no-pie c.cpp listing18-16.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 18-16"
fmtCase:    .asciz      "%-12s[%s] = [%s]  %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameUp:     .asciz      "stringUpper"
nameLo:     .asciz      "stringLower"

t1:         .asciz      "Hello, World! 123"
t2:         .asciz      "MiXeD 42 cAsE"

expUp1:     .asciz      "HELLO, WORLD! 123"
expLo1:     .asciz      "hello, world! 123"
expUp2:     .asciz      "MIXED 42 CASE"
expLo2:     .asciz      "mixed 42 case"

            .data
            .balign 16
upperTab:   .fill       256, 1, 0
lowerTab:   .fill       256, 1, 0

            .balign 8
u1:         .quad       32, 0, u1Buf
u1Buf:      .fill       33, 1, 0

lo1:        .quad       32, 0, l1Buf
l1Buf:      .fill       33, 1, 0

u2:         .quad       32, 0, u2Buf
u2Buf:      .fill       33, 1, 0

lo2:        .quad       32, 0, l2Buf
l2Buf:      .fill       33, 1, 0

            .text
            .extern     printf

# Print one conversion result: the original text in brackets, the converted
# text in brackets, and OK/FAIL.
#
#   %rdi = name, %rsi = original text, %rdx = converted text, %eax = 1 when
#   the converted text equals the expected text

l1816_report:
            sub         $8, %rsp
            mov         %rdx, %rcx          # converted text is the fourth
            mov         %rsi, %rdx          # original text is the third
            mov         %rdi, %rsi          # name is the second
            lea         okStr, %r8
            testl       %eax, %eax
            jnz         1f
            lea         failStr, %r8
1:          lea         fmtCase, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l1816_cstrEq: %rdi = first string, %rsi = second string.  %eax = 1 when
# both are the same zero-terminated string.

l1816_cstrEq:
            xor         %rcx, %rcx
1:          movb        (%rdi,%rcx), %al
            cmpb        (%rsi,%rcx), %al
            jne         2f
            testb       %al, %al
            jz          3f
            inc         %rcx
            jmp         1b
2:          xor         %eax, %eax
            ret
3:          mov         $1, %eax
            ret

# l1816_copyFromCstr: %rdi = descriptor, %rsi = zero-terminated source.

l1816_copyFromCstr:
            mov         16(%rdi), %r8       # buffer
            xor         %rcx, %rcx
1:          movb        (%rsi,%rcx), %al
            movb        %al, (%r8,%rcx)
            testb       %al, %al
            jz          2f
            inc         %rcx
            jmp         1b
2:          mov         %rcx, 8(%rdi)       # store the length
            ret

# l1816_buildTables: fill both 256-byte tables with the identity mapping,
# then map 'a'..'z' to uppercase and 'A'..'Z' to lowercase.

l1816_buildTables:
            lea         upperTab, %r8
            lea         lowerTab, %r9
            xor         %ecx, %ecx
1:          movb        %cl, (%r8,%rcx)
            movb        %cl, (%r9,%rcx)
            inc         %ecx
            cmpl        $256, %ecx
            jb          1b
            mov         $97, %ecx           # 'a'
2:          mov         %cl, %al
            sub         $32, %al
            movb        %al, (%r8,%rcx)     # upperTab['a'..'z'] = -32
            inc         %ecx
            cmpl        $122, %ecx          # 'z'
            jbe         2b
            mov         $65, %ecx           # 'A'
3:          mov         %cl, %al
            add         $32, %al
            movb        %al, (%r9,%rcx)     # lowerTab['A'..'Z'] = +32
            inc         %ecx
            cmpl        $90, %ecx           # 'Z'
            jbe         3b
            ret

# l1816_stringUpper: %rdi = descriptor.  Every byte is replaced by the
# upperTab entry for that byte value.

l1816_stringUpper:
            mov         16(%rdi), %r8       # buffer
            mov         8(%rdi), %rcx       # length
            lea         upperTab, %r9
            xor         %rdx, %rdx
1:          cmpq        %rcx, %rdx
            jae         2f
            movzbl      (%r8,%rdx), %eax
            movzbl      (%r9,%rax), %eax
            movb        %al, (%r8,%rdx)
            inc         %rdx
            jmp         1b
2:          ret

# l1816_stringLower: %rdi = descriptor.  Same loop with lowerTab.

l1816_stringLower:
            mov         16(%rdi), %r8       # buffer
            mov         8(%rdi), %rcx       # length
            lea         lowerTab, %r9
            xor         %rdx, %rdx
1:          cmpq        %rcx, %rdx
            jae         2f
            movzbl      (%r8,%rdx), %eax
            movzbl      (%r9,%rax), %eax
            movb        %al, (%r8,%rdx)
            inc         %rdx
            jmp         1b
2:          ret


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

# Build the translation tables before the first conversion:

            call        l1816_buildTables

# "Hello, World! 123" to uppercase:

            lea         u1, %rdi
            lea         t1, %rsi
            call        l1816_copyFromCstr
            lea         u1, %rdi
            call        l1816_stringUpper
            lea         u1Buf, %rdi
            lea         expUp1, %rsi
            call        l1816_cstrEq
            lea         nameUp, %rdi
            lea         t1, %rsi
            mov         u1+16, %rdx
            call        l1816_report

# "Hello, World! 123" to lowercase:

            lea         lo1, %rdi
            lea         t1, %rsi
            call        l1816_copyFromCstr
            lea         lo1, %rdi
            call        l1816_stringLower
            lea         l1Buf, %rdi
            lea         expLo1, %rsi
            call        l1816_cstrEq
            lea         nameLo, %rdi
            lea         t1, %rsi
            mov         lo1+16, %rdx
            call        l1816_report

# Mixed case input to uppercase, digits and spaces unchanged:

            lea         u2, %rdi
            lea         t2, %rsi
            call        l1816_copyFromCstr
            lea         u2, %rdi
            call        l1816_stringUpper
            lea         u2Buf, %rdi
            lea         expUp2, %rsi
            call        l1816_cstrEq
            lea         nameUp, %rdi
            lea         t2, %rsi
            mov         u2+16, %rdx
            call        l1816_report

# Mixed case input to lowercase:

            lea         lo2, %rdi
            lea         t2, %rsi
            call        l1816_copyFromCstr
            lea         lo2, %rdi
            call        l1816_stringLower
            lea         l2Buf, %rdi
            lea         expLo2, %rsi
            call        l1816_cstrEq
            lea         nameLo, %rdi
            lea         t2, %rsi
            mov         lo2+16, %rdx
            call        l1816_report

            leave
            ret
