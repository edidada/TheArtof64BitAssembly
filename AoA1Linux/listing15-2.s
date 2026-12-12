# Listing 15-2
#
# Include demonstration: pull in aoa15proc.inc, which defines the
# printSum procedure (and, through its own include, the strings of
# aoa15lib.inc), then call it twice. This replaces the MASM version's
# "include print.asm".
#
#   $gcc -o listing15-2 -fno-pie -no-pie c.cpp listing15-2.s -lstdc++


            .include    "aoa15proc.inc"

            .section    const, "a"
ttlStr:     .asciz      "Listing 15-2"
fmtHdr:     .asciz      "Listing 15-2: calling printSum from aoa15proc.inc\n"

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
            call        printf

# printSum takes its two addends in EDI and ESI.

            mov         $12, %edi
            mov         $30, %esi
            call        printSum

            mov         $100, %edi
            mov         $-7, %esi
            call        printSum

            leave
            ret