# Listing 13-9
#
# HLL-like procedure calls with a varying parameter list.
#
# The print macro emits "call _print" followed by the string itself, in
# the middle of the instruction stream. _print prints the string and
# returns to the byte just past the terminating zero, so the data bytes
# are never executed.
#
#   $gcc -o listing13-9 -fno-pie -no-pie c.cpp listing13-9.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-9"

            .text
            .extern     printf

# print arg
#
#   Prints the argument text. With no argument at all, a single newline
#   character is printed instead. Gas strips the quotes of a quoted macro
#   argument, so the emitted .asciz puts them back.

            .macro      print arg
            call        _print
            .ifb        \arg
            .asciz      "\n"
            .else
            .asciz      "\arg"
            .endif
            .endm

# _print - print the inline string that follows the call.
#
#   The return address sits at 8(%rbp). It points at the string, which
#   is also the printf format. After printing, the return address is
#   advanced past the terminating zero so that the "ret" returns to the
#   instruction that follows the string.
#
#   Only caller-saved registers are used, and printf may destroy them,
#   but no caller keeps a value live across a print.

_print:
            push        %rbp
            mov         %rsp, %rbp
            sub         $32, %rsp

            mov         8(%rbp), %rdi            # inline string
            mov         $0, %al
            call        printf

            mov         8(%rbp), %rax
1:          cmpb        $0, (%rax)
            je          2f
            inc         %rax
            jmp         1b
2:          inc         %rax                     # skip the zero byte
            mov         %rax, 8(%rbp)            # new return address

            leave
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
            sub         $16, %rsp

            print       "Hello world"
            print
            print       "Hello, World!\n"

            leave
            ret