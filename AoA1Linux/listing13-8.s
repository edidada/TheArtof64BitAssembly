# Listing 13-8
#
# Fixed-point number to string conversion.  The book converts 80-bit
# reals with a routine the MASM macros generate; the Gas port uses the
# integer fixed-point simplification (a value scaled by 100, printed
# with two decimal digits).
#
#   $gcc -o listing13-8 -fno-pie -no-pie c.cpp listing13-8.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 13-8"
fmtStr:     .asciz      "fixed-point %d -> '%s'\n"

            .data
numBuf:     .fill       32, 1, 0
numTmp:     .fill       32, 1, 0

            .text
            .extern     printf

# u64toa- %rax = unsigned value, %rdi = destination.  Writes the decimal
# digits and a terminating zero, and advances RDI past the string.

u64toa:
            push        %rbx
            push        %r12

            mov         %rdi, %rbx
            mov         $10, %r12
            lea         numTmp+31, %r8
            movb        $0, (%r8)

1:          xor         %edx, %edx
            div         %r12
            add         $0x30, %dl
            dec         %r8
            movb        %dl, (%r8)
            test        %rax, %rax
            jnz         1b

2:          movb        (%r8), %dl
            testb       %dl, %dl
            jz          3f
            movb        %dl, (%rbx)
            inc         %rbx
            inc         %r8
            jmp         2b

3:          movb        $0, (%rbx)
            mov         %rbx, %rdi
            pop         %r12
            pop         %rbx
            ret

# fixedToStr- %rax = fixed-point value (scaled by 100), %rdi = dest.

fixedToStr:
            push        %rbx
            push        %r12

            mov         %rax, %rbx
            xor         %edx, %edx
            mov         $100, %rcx
            div         %rcx
            mov         %rdx, %r12          #Fractional part, 0..99

            call        u64toa              #Integer part, RDI advanced

            movb        $0x2e, (%rdi)       #Decimal point
            inc         %rdi

            mov         %r12, %rax
            xor         %edx, %edx
            mov         $10, %rcx
            div         %rcx
            add         $0x30, %al          #Tens digit
            movb        %al, (%rdi)
            inc         %rdi
            mov         %dl, %al
            add         $0x30, %al          #Ones digit
            movb        %al, (%rdi)
            inc         %rdi
            movb        $0, (%rdi)

            pop         %r12
            pop         %rbx
            ret

# showFixed- %edi = fixed-point value to convert and print.

showFixed:
            push        %rbp
            mov         %rsp, %rbp
            sub         $32, %rsp

            mov         %edi, -4(%rbp)

            lea         numBuf, %rdi
            mov         -4(%rbp), %eax
            call        fixedToStr

            mov         $0, %al
            lea         fmtStr, %rdi
            mov         -4(%rbp), %esi
            lea         numBuf, %rdx
            call        printf

            leave
            ret


# Here is the "asmMain" function.

            .global     getTitle
getTitle:
            lea         ttlStr, %rax
            ret

            .global     asmMain
asmMain:
            push        %rbp
            mov         %rsp, %rbp
            sub         $32, %rsp

            mov         $12345, %edi
            call        showFixed

            mov         $100, %edi
            call        showFixed

            leave
            ret