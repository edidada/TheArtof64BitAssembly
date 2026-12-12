# Listing 19-testScanning
#
# skipCset and skipToCset on a 256-bit character set, in two versions:
#
#   scalar  BT against the cset bitmap for every character
#   table   256-byte byte table built from the cset, one lookup per byte
#
# skipCset skips characters that are members of the set and returns the
# offset of the first character that is not a member (like strspn).
# skipToCset skips characters that are not members and returns the offset
# of the first member (like strcspn).  Both return the string length when
# the scan reaches the terminating zero byte.
#
# A third, SSE4.2 pcmpistri version is optional here; the same technique
# is demonstrated with fixed inputs in listing19-8, so this file keeps the
# two portable versions and reports OK/FAIL against the expected offsets.
#
#   $gcc -o listing19-testScanning -fno-pie -no-pie c.cpp listing19-testScanning.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-testScanning"
fmtLine:    .asciz      "%-12s %-6s scalar=%2d table=%2d %s\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
nameCS1:    .asciz      "skipCset"
nameCT1:    .asciz      "skipToCset"
setName1:   .asciz      "a-o"
setName5:   .asciz      "A-Z"

            .data
            .balign 16
cs1:        .fill       32, 1, 0
cs5:        .fill       32, 1, 0

            .balign 16
text1:      .asciz      "abcdefghijklmnoABC012_."
text2:      .asciz      "0123456789abcXYZ"
text3:      .asciz      "abcdefghijklmno"

            .balign 16
tbl1:       .fill       256, 1, 0
tbl5:       .fill       256, 1, 0

            .text
            .extern     printf

# l19t_addRange: mark every character in the inclusive range first..last.
#
#   %rdi = cset, %esi = first character code, %edx = last character code.

l19t_addRange:
            mov         %esi, %eax
1:          btsq        %rax, (%rdi)
            inc         %eax
            cmp         %edx, %eax
            jbe         1b
            ret

# l19t_buildTable: clear the 256-byte table and set one byte for every
# member of the cset.
#
#   %rdi = cset, %rsi = table.

l19t_buildTable:
            xor         %eax, %eax
1:          movb        $0, (%rsi,%rax)
            inc         %eax
            cmp         $256, %eax
            jb          1b
            xor         %eax, %eax
2:          btq         %rax, (%rdi)
            jnc         3f
            movb        $1, (%rsi,%rax)
3:          inc         %eax
            cmp         $256, %eax
            jb          2b
            ret

# l19t_skipCsetScalar: skip members of the set.
#
#   %rdi = text, %rsi = cset, returns the offset in %rax.

l19t_skipCsetScalar:
            xor         %eax, %eax
1:          movzbl      (%rdi,%rax), %ecx
            test        %cl, %cl
            jz          2f
            btq         %rcx, (%rsi)
            jnc         2f
            inc         %rax
            jmp         1b
2:          ret

# l19t_skipCsetTable: skip members of the set using the byte table.
#
#   %rdi = text, %rsi = table, returns the offset in %rax.

l19t_skipCsetTable:
            xor         %eax, %eax
1:          movzbl      (%rdi,%rax), %ecx
            test        %cl, %cl
            jz          2f
            cmpb        $0, (%rsi,%rcx)
            je          2f
            inc         %rax
            jmp         1b
2:          ret

# l19t_skipToCsetScalar: skip characters outside the set.
#
#   %rdi = text, %rsi = cset, returns the offset in %rax.

l19t_skipToCsetScalar:
            xor         %eax, %eax
1:          movzbl      (%rdi,%rax), %ecx
            test        %cl, %cl
            jz          2f
            btq         %rcx, (%rsi)
            jc          2f
            inc         %rax
            jmp         1b
2:          ret

# l19t_skipToCsetTable: skip characters outside the set using the table.
#
#   %rdi = text, %rsi = table, returns the offset in %rax.

l19t_skipToCsetTable:
            xor         %eax, %eax
1:          movzbl      (%rdi,%rax), %ecx
            test        %cl, %cl
            jz          2f
            cmpb        $0, (%rsi,%rcx)
            jne         2f
            inc         %rax
            jmp         1b
2:          ret

# l19t_show: print both offsets and check them against the expected one.
#
#   %rdi = test name, %rsi = set name, %edx = scalar, %ecx = table,
#   %r8d = expected offset.

l19t_show:
            sub         $8, %rsp
            mov         %r8, %r10
            lea         failStr, %r9
            cmp         %r10d, %edx
            jne         1f
            cmp         %r10d, %ecx
            jne         1f
            lea         okStr, %r9
1:          mov         %ecx, %r8d
            mov         %edx, %ecx
            mov         %rsi, %rdx
            mov         %rdi, %rsi
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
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

# cs1 = a-o, cs5 = A-Z, and a byte table for each:

            lea         cs1, %rdi
            mov         $0x61, %esi
            mov         $0x6f, %edx
            call        l19t_addRange

            lea         cs5, %rdi
            mov         $0x41, %esi
            mov         $0x5a, %edx
            call        l19t_addRange

            lea         cs1, %rdi
            lea         tbl1, %rsi
            call        l19t_buildTable

            lea         cs5, %rdi
            lea         tbl5, %rsi
            call        l19t_buildTable

# "abcdefghijklmnoABC012_.": the a-o prefix ends at offset 15:

            lea         text1, %rdi
            lea         cs1, %rsi
            call        l19t_skipCsetScalar
            mov         %eax, -4(%rbp)
            lea         text1, %rdi
            lea         tbl1, %rsi
            call        l19t_skipCsetTable
            mov         %eax, %ecx
            mov         -4(%rbp), %edx
            lea         nameCS1, %rdi
            lea         setName1, %rsi
            mov         $15, %r8d
            call        l19t_show

# "abcdefghijklmno": every character is a member, so the length, 15, is
# returned:

            lea         text3, %rdi
            lea         cs1, %rsi
            call        l19t_skipCsetScalar
            mov         %eax, -4(%rbp)
            lea         text3, %rdi
            lea         tbl1, %rsi
            call        l19t_skipCsetTable
            mov         %eax, %ecx
            mov         -4(%rbp), %edx
            lea         nameCS1, %rdi
            lea         setName1, %rsi
            mov         $15, %r8d
            call        l19t_show

# The same string, skipping to the first uppercase character, also 15:

            lea         text1, %rdi
            lea         cs5, %rsi
            call        l19t_skipToCsetScalar
            mov         %eax, -4(%rbp)
            lea         text1, %rdi
            lea         tbl5, %rsi
            call        l19t_skipToCsetTable
            mov         %eax, %ecx
            mov         -4(%rbp), %edx
            lea         nameCT1, %rdi
            lea         setName5, %rsi
            mov         $15, %r8d
            call        l19t_show

# "0123456789abcXYZ": the first uppercase character, 'X', is at offset 13:

            lea         text2, %rdi
            lea         cs5, %rsi
            call        l19t_skipToCsetScalar
            mov         %eax, -4(%rbp)
            lea         text2, %rdi
            lea         tbl5, %rsi
            call        l19t_skipToCsetTable
            mov         %eax, %ecx
            mov         -4(%rbp), %edx
            lea         nameCT1, %rdi
            lea         setName5, %rsi
            mov         $13, %r8d
            call        l19t_show

# "abcdefghijklmno" has no uppercase character, so the length, 15, is
# returned:

            lea         text3, %rdi
            lea         cs5, %rsi
            call        l19t_skipToCsetScalar
            mov         %eax, -4(%rbp)
            lea         text3, %rdi
            lea         tbl5, %rsi
            call        l19t_skipToCsetTable
            mov         %eax, %ecx
            mov         -4(%rbp), %edx
            lea         nameCT1, %rdi
            lea         setName5, %rsi
            mov         $15, %r8d
            call        l19t_show

            leave
            ret