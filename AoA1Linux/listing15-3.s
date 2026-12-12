# Listing 15-3
#
# Include demonstration: pull in aoa15data.inc and sum the table it
# defines. This replaces the data include of the MASM version.
#
#   $gcc -o listing15-3 -fno-pie -no-pie c.cpp listing15-3.s -lstdc++


            .include    "aoa15data.inc"

            .section    const, "a"
ttlStr:     .asciz      "Listing 15-3"
fmtHdr:     .asciz      "Listing 15-3: summing %d entries of aoa15table\n"
fmtSum:     .asciz      "table sum = %ld\n"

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
            lea         fmtHdr, %rdi
            mov         $aoa15tblLen, %esi
            call        printf

# Add the quadwords of the table into RAX.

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

            leave
            ret