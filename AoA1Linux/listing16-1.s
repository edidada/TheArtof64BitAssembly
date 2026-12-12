# Listing 16-1
#
# A stand-alone assembly language program: no C/C++ driver and no
# C runtime, only system calls, the Linux counterpart of the
# Win32/WriteFile version in the book.
#
#   $gcc -nostdlib -no-pie -o listing16-1 listing16-1.s
#   $listing16-1


            .section    const, "a"
hwStr:      .ascii      "Hello World!"
hwLen       =           . - hwStr

            .text

# The process entry point. The kernel enters here with the stack
# holding argc, argv[] and envp[].

            .global     _start
_start:

# write( 1, hwStr, hwLen )

            mov         $1, %rax        #System call number: write
            mov         $1, %rdi        #File descriptor: stdout
            lea         hwStr, %rsi     #Pointer to the string
            mov         $hwLen, %rdx    #Length of the string
            syscall

# exit( 0 )

            mov         $60, %rax       #System call number: exit
            xor         %rdi, %rdi      #Exit code: 0
            syscall