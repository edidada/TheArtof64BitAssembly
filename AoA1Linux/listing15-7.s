# Listing 15-7
#
# Procedure-call demonstration: proc1 conditionally chains into proc2.
# proc1 reports its entry and, when it does not chain, its exit; proc2
# reports its entry. The printed lines therefore show the call path for
# both cases. The MASM version linked aoalib.lib; here everything is
# local text and only printf is used.
#
#   $gcc -o listing15-7 -fno-pie -no-pie c.cpp listing15-7.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 15-7"
p1Enter:    .asciz      "  entered proc1\n"
p1Leave:    .asciz      "  leaving proc1\n"
p2Enter:    .asciz      "  entered proc2\n"
fmtCall0:   .asciz      "asmMain -> proc1(flag=0) -> proc2\n"
fmtCall1:   .asciz      "asmMain -> proc1(flag=1)\n"
fmtDone:    .asciz      "Listing 15-7: call chain complete\n"

            .text
            .extern     printf

# Return program title to C++ program:

            .global     getTitle
getTitle:
            lea         ttlStr, %rax
            ret


# proc2 - leaf procedure, just reports that it was reached.

proc2:
            push        %rbp
            mov         %rsp, %rbp
            sub         $16, %rsp

            mov         $0, %al
            lea         p2Enter, %rdi
            call        printf

            leave
            ret


# proc1 - %edi = flag. A zero flag chains to proc2; otherwise proc1
# reports its exit and returns to its caller.

proc1:
            push        %rbp
            mov         %rsp, %rbp
            sub         $16, %rsp

            mov         %edi, -4(%rbp)

            mov         $0, %al
            lea         p1Enter, %rdi
            call        printf

            cmpl        $0, -4(%rbp)
            je          1f

            mov         $0, %al
            lea         p1Leave, %rdi
            call        printf
            leave
            ret

1:          call        proc2
            leave
            ret


# Here is the "asmMain" function.

            .global     asmMain
asmMain:
            push        %rbp
            mov         %rsp, %rbp
            sub         $32, %rsp

            mov         $0, %al
            lea         fmtCall0, %rdi
            call        printf
            mov         $0, %edi
            call        proc1

            mov         $0, %al
            lea         fmtCall1, %rdi
            call        printf
            mov         $1, %edi
            call        proc1

            mov         $0, %al
            lea         fmtDone, %rdi
            call        printf

            leave
            ret