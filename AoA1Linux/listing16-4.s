# Listing 16-4
#
# File I/O demonstration: a stand-alone program with no C runtime.
# It opens this source file, reads it and writes the bytes back to
# stdout, the Linux/syscall counterpart of the Win32 CreateFile /
# ReadFile / WriteFile version in the book.
#
#   $gcc -nostdlib -no-pie -o listing16-4 listing16-4.s
#   $listing16-4


            .section    const, "a"
fileName:   .asciz      "listing16-4.s"
badMsg:     .ascii      "Could not open file\n"
badLen      =           . - badMsg

            .data
buffer:     .fill       512, 1, 0

            .text

            .global     _start
_start:

# fd = open( "listing16-4.s", O_RDONLY )

            mov         $2, %rax        #System call number: open
            lea         fileName, %rdi
            xor         %esi, %esi      #Flags: O_RDONLY
            xor         %edx, %edx      #Mode: unused
            syscall

            test        %rax, %rax
            js          1f

# Save the handle in a callee-saved register, then read the file.

            mov         %rax, %r12

            mov         $0, %rax        #System call number: read
            mov         %r12, %rdi
            lea         buffer, %rsi
            mov         $512, %rdx
            syscall

            mov         %rax, %r13      #Bytes actually read

# write( 1, buffer, bytesRead )

            mov         $1, %rax        #System call number: write
            mov         $1, %rdi        #stdout
            lea         buffer, %rsi
            mov         %r13, %rdx
            syscall

# close( fd )

            mov         $3, %rax        #System call number: close
            mov         %r12, %rdi
            syscall
            jmp         2f

# The open failed: say so and leave with a zero exit code.

1:          mov         $1, %rax
            mov         $1, %rdi
            lea         badMsg, %rsi
            mov         $badLen, %rdx
            syscall

2:          mov         $60, %rax       #System call number: exit
            xor         %rdi, %rdi
            syscall