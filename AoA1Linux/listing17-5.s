# Listing 17-5
#
# strchr / strrchr: byte scans that return a pointer to the match (or
# NULL).  strrchr keeps scanning to the terminator and remembers the
# last match.  Results are printed as offsets into the test string.
#
#   $gcc -o listing17-5 -fno-pie -no-pie c.cpp listing17-5.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 17-5"
chrStr:     .asciz      "The art of assembly language"
fmtChr:     .asciz      "strchr/strrchr: str=[%s] char=[%c] first=%d last=%d\n"

            .text
            .extern     printf

# strchr_byte- %rdi = string, %esi = character.  Returns a pointer to
# the first match, or NULL.

strchr_byte:
1:          movzbl      (%rdi), %eax
            cmpb        %sil, %al
            je          2f
            testb       %al, %al
            jz          3f
            inc         %rdi
            jmp         1b
2:          mov         %rdi, %rax
            ret
3:          xor         %eax, %eax
            ret

# strrchr_byte- %rdi = string, %esi = character.  Returns a pointer to
# the last match, or NULL.

strrchr_byte:
            xor         %eax, %eax
1:          movzbl      (%rdi), %edx
            cmpb        %sil, %dl
            jne         2f
            mov         %rdi, %rax
2:          testb       %dl, %dl
            jz          3f
            inc         %rdi
            jmp         1b
3:          ret

# offsetOf- %rdi = base, %rsi = pointer.  Returns the offset, or -1
# when the pointer is NULL.

offsetOf:
            test        %rsi, %rsi
            jz          1f
            mov         %rsi, %rax
            sub         %rdi, %rax
            ret
1:          mov         $-1, %rax
            ret

# doSearch- %edi = character to search for.

doSearch:
            push        %rbp
            mov         %rsp, %rbp
            sub         $48, %rsp

            mov         %edi, -4(%rbp)

            lea         chrStr, %rdi
            mov         -4(%rbp), %esi
            call        strchr_byte
            mov         %rax, %rsi
            lea         chrStr, %rdi
            call        offsetOf
            mov         %rax, -16(%rbp)

            lea         chrStr, %rdi
            mov         -4(%rbp), %esi
            call        strrchr_byte
            mov         %rax, %rsi
            lea         chrStr, %rdi
            call        offsetOf
            mov         %rax, -24(%rbp)

            mov         $0, %al
            lea         fmtChr, %rdi
            lea         chrStr, %rsi
            mov         -4(%rbp), %edx
            mov         -16(%rbp), %ecx
            mov         -24(%rbp), %r8
            call        printf

            leave
            ret


# Here is the "asmMain" function.

            .global     getTitle
getTitle:
            lea         ttlStr, %rax
            ret

            .global     asmMain
asmMain:
            push        %rbp
            mov         %rsp, %rbp
            sub         $32, %rsp

            mov         $0x61, %edi          #'a'
            call        doSearch

            mov         $0x7a, %edi          #'z'
            call        doSearch

            mov         $0x20, %edi          #space
            call        doSearch

            leave
            ret