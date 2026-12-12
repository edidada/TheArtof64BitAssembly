# Listing 13-12
#
# putInt demonstration. The book's single putInt macro inspects a
# register number at assembly time (regSize) to choose between a 1-, 2-
# and 4-byte operand. Gas cannot look at a register and ask how wide it
# is, so there are three macros instead, one per source width.
#
# Replacement note: the first printf operand lives in ESI under the SysV
# ABI (the book used EDX for Windows), so each macro sign-extends the
# register into ESI and then prints it.
#
#   $gcc -o listing13-12 -fno-pie -no-pie c.cpp listing13-12.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-12"
fmtInt:     .asciz      "%d\n"
lbl1:       .asciz      "Value 1:"
lbl2:       .asciz      "Value 2:"
lbl3:       .asciz      "Value 3:"
lbl4:       .asciz      "Value 4:"

            .text
            .extern     printf

# putInt8 reg  - sign-extend an 8-bit register into ESI and print it.

            .macro      putInt8 reg
            movsbl      \reg, %esi
            mov         $0, %al
            lea         fmtInt, %rdi
            call        printf
            .endm

# putInt16 reg - sign-extend a 16-bit register into ESI and print it.

            .macro      putInt16 reg
            movswl      \reg, %esi
            mov         $0, %al
            lea         fmtInt, %rdi
            call        printf
            .endm

# putInt32 reg - copy a 32-bit register into ESI and print it.

            .macro      putInt32 reg
            movl        \reg, %esi
            mov         $0, %al
            lea         fmtInt, %rdi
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

            mov         $0, %al
            lea         lbl1, %rdi
            call        printf
            mov         $55, %al
            putInt8     %al

            mov         $0, %al
            lea         lbl2, %rdi
            call        printf
            mov         $1234, %cx
            putInt16    %cx

            mov         $0, %al
            lea         lbl3, %rdi
            call        printf
            mov         $12345678, %ecx
            putInt32    %ecx

            mov         $0, %al
            lea         lbl4, %rdi
            call        printf
            mov         $1, %edx
            putInt32    %edx

            leave
            ret