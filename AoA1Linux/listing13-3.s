# Listing 13-3
#
# Same output as Listing 13-2, but every printf call is written out by
# hand: no .rept and no counter. The index and the array offset are
# still assembly-time constants, so the two listings show the same
# idea at two different levels of macro-ness.
#
#   $gcc -o listing13-3 -fno-pie -no-pie c.cpp listing13-3.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-3"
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

            mov         $0, %al
            lea         fmtArr, %rdi
            mov         $0, %esi
            movl        ary, %edx
            call        printf

            mov         $0, %al
            lea         fmtArr, %rdi
            mov         $1, %esi
            movl        ary+4, %edx
            call        printf

            mov         $0, %al
            lea         fmtArr, %rdi
            mov         $2, %esi
            movl        ary+8, %edx
            call        printf

            mov         $0, %al
            lea         fmtArr, %rdi
            mov         $3, %esi
            movl        ary+12, %edx
            call        printf

            mov         $0, %al
            lea         fmtArr, %rdi
            mov         $4, %esi
            movl        ary+16, %edx
            call        printf

            leave
            ret