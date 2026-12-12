# Listing 13-2
#
# Assembly-time loop that emits five printf calls. The .rept block with
# a .set counter plays the role of the book's CTL while loop, so both
# the index and the array offset are resolved while assembling; the
# running program only does the printing.
#
#   $gcc -o listing13-2 -fno-pie -no-pie c.cpp listing13-2.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-2"
fmtArr:     .asciz      "array[ %d ] = %d\n"

            .data
            .balign     4
ary:        .long       2, 3, 5, 8, 13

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

# i is an absolute symbol, so ".rept" repeats the same five lines with a
# different constant substituted for every expansion.

            .set        i, 0
            .rept       5
            mov         $0, %al
            lea         fmtArr, %rdi
            mov         $i, %esi
            movl        ary+4*i, %edx
            call        printf
            .set        i, i+1
            .endr

            leave
            ret