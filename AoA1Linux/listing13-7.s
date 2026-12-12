# Listing 13-7
#
# cprintf macro: printf with a format string, in two flavours.
#
#             cprintf "Hello World!"     the literal is copied into .data
#             cprintf fmtStr, direct     fmtStr already holds the string
#
# Replacement note: the MASM version asks OPATTR whether the argument is
# constant and decides by itself; Gas has no OPATTR, so the caller says
# which flavour is wanted by supplying (or omitting) the second argument.
#
# Gas strips the enclosing quotes of a quoted macro argument, so the body
# puts the quotes back when it emits the copy.
#
#   $gcc -o listing13-7 -fno-pie -no-pie c.cpp listing13-7.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-7"
fmtStr:     .asciz      "\nHello, World! #2\n"

            .text
            .extern     printf

# cprintf str, inMemory
#
#   \@ is the macro invocation counter, so every expansion gets its own
#   private .data label for the copy of the literal string.

            .macro      cprintf str, inMemory
            .ifb        \inMemory
            .pushsection .data
.Lcstr\@:   .asciz      "\str"
            .popsection
            lea         .Lcstr\@, %rdi
            .else
            lea         \str, %rdi
            .endif
            mov         $0, %al
            call        printf
            .endm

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

            cprintf     "Hello World!"
            cprintf     fmtStr, direct

            leave
            ret