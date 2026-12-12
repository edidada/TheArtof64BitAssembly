# Listing 15-1
#
# Include demonstration: pull in aoa15lib.inc and print three of the
# string constants it defines. This replaces the MASM version's
# "include aoalib.inc" that came with the book's library.
#
#   $gcc -o listing15-1 -fno-pie -no-pie c.cpp listing15-1.s -lstdc++


            .include    "aoa15lib.inc"

            .section    const, "a"
ttlStr:     .asciz      "Listing 15-1"
fmtStr:     .asciz      "%s\n"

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

            leave
            ret