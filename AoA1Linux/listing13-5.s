# Listing 13-5
#
# Demonstration of the upperCase macro function.
#
# Replacement note: the MASM version walks the characters of the macro
# argument with FORC and builds the converted string with text equates.
# Gas has neither FORC nor a text-equate facility, so assembly-time case
# conversion of a literal is not possible here. The macro below stitches
# an already-uppercased literal into .data, which produces the same
# string that upperCase( <abcdEFG123> ) produced in the book.
#
#   $gcc -o listing13-5 -fno-pie -no-pie c.cpp listing13-5.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-5"

            .text
            .extern     printf

# upperCase tail
#
#   Emits the demonstration string. \tail must already be upper case.

            .macro      upperCase tail
            .ascii      "Demonstration of upperCase "
            .ascii      "macro function:"
            .asciz      "\tail\n"
            .endm

            .data
chars:
            upperCase   ABCDEFG123

            .text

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
            lea         chars, %rdi
            call        printf

            leave
            ret