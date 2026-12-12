# Listing 15-4
#
# Multi-include demonstration: aoa15lib.inc, aoa15proc.inc and
# aoa15data.inc are all combined into this one translation unit, then
# the code prints the shared strings, calls the included procedure and
# sums the included data table. aoa15proc.inc pulls aoa15lib.inc in a
# second time; the guard in that file keeps the symbols single.
#
#   $gcc -o listing15-4 -fno-pie -no-pie c.cpp listing15-4.s -lstdc++


            .include    "aoa15lib.inc"
            .include    "aoa15proc.inc"
            .include    "aoa15data.inc"

            .section    const, "a"
ttlStr:     .asciz      "Listing 15-4"
fmtStr:     .asciz      "%s\n"
fmtSum:     .asciz      "combined table sum = %ld\n"
fmtDone:    .asciz      "Listing 15-4: all three include units assembled\n"

            .text
            .extern     printf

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
            sub         $32, %rsp

            mov         $0, %al
            lea         fmtStr, %rdi
            lea         aoa15banner, %rsi
            call        printf

            mov         $0, %al
            lea         fmtStr, %rdi
            lea         aoa15greet, %rsi
            call        printf

            mov         $0, %al
            lea         fmtStr, %rdi
            lea         aoa15name, %rsi
            call        printf

# Call the procedure that came from aoa15proc.inc.

            mov         $7, %edi
            mov         $35, %esi
            call        printSum

# Sum the table that came from aoa15data.inc.

            lea         aoa15table, %rsi
            mov         $aoa15tblLen, %ecx
            xor         %eax, %eax
1:          add         (%rsi), %rax
            add         $8, %rsi
            dec         %ecx
            jnz         1b

            mov         %rax, %rsi
            mov         $0, %al
            lea         fmtSum, %rdi
            call        printf

            mov         $0, %al
            lea         fmtDone, %rdi
            call        printf

            leave
            ret