# Listing 12-10
#
# Pack ten 3-bit objects into a byte array with the book's clear-mask
# table. Each object is inserted with a read/modify/write of the word
# that holds it; the array is then read back object by object.
#
#   $gcc -o listing12-10 -fno-pie -no-pie c.cpp listing12-10.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 12-10"
fmtStore:   .asciz      "store object %d: value=%d, byte %d, bit %d, word=0x%04x\n"
fmtLoad:    .asciz      "load  object %d: field=%d (expected %d)\n"
fmtFinal:   .asciz      "packed dword = 0x%08x\n"

# Clear masks indexed by (object & 7). Entry N clears the three bits
# that start at bit position (N * 3) & 7 of the loaded word.

            .balign     2
maskTable:  .word       0xfff8, 0xffc7, 0xfe3f, 0xfff1
            .word       0xff8f, 0xfc7f, 0xffe3, 0xff1f

# Three-bit value stored in each object (always 0..7):

valueTable: .byte       1, 2, 3, 4, 5, 6, 7, 1, 2, 3

            .data
objectBytes:
            .fill       8, 1, 0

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

# Store the objects, one at a time.

            movl        $0, -4(%rbp)
1:          mov         -4(%rbp), %r10d
            mov         %r10d, %ecx
            and         $7, %ecx                # index into the table
            lea         maskTable, %r8
            movzwl      (%r8,%rcx,2), %edx      # clear mask for this field

# Bit position = object index * 3; split it into a byte index and a
# bit offset inside that byte.

            lea         (%r10,%r10,2), %r10
            mov         %r10d, %ecx
            and         $7, %ecx                # bit offset
            shr         $3, %r10d               # byte index

            lea         objectBytes, %r8
            andw        (%r8,%r10), %dx         # clear the field
            mov         -4(%rbp), %eax
            lea         valueTable, %r9
            movzbl      (%r9,%rax), %eax        # value for this object
            shl         %cl, %ax
            or          %ax, %dx
            mov         %dx, (%r8,%r10)         # write the word back

            mov         %dx, -8(%rbp)           # word just written
            mov         %ecx, -12(%rbp)         # bit offset
            mov         %r10d, -16(%rbp)        # byte index

            lea         fmtStore, %rdi
            mov         -4(%rbp), %esi
            mov         -4(%rbp), %eax
            lea         valueTable, %r9
            movzbl      (%r9,%rax), %edx
            mov         -16(%rbp), %ecx
            mov         -12(%rbp), %r8d
            movzwl      -8(%rbp), %r9d
            mov         $0, %al
            call        printf

            incl        -4(%rbp)
            cmpl        $10, -4(%rbp)
            jl          1b

# Read every object back out of the array.

            movl        $0, -4(%rbp)
2:          mov         -4(%rbp), %r10d
            lea         (%r10,%r10,2), %r10
            mov         %r10d, %ecx
            and         $7, %ecx
            shr         $3, %r10d

            lea         objectBytes, %r8
            movzwl      (%r8,%r10), %eax
            shr         %cl, %ax
            and         $7, %eax
            mov         %eax, -20(%rbp)         # field read back

            lea         fmtLoad, %rdi
            mov         -4(%rbp), %esi
            mov         -20(%rbp), %edx
            lea         valueTable, %r9
            mov         -4(%rbp), %eax
            movzbl      (%r9,%rax), %ecx
            mov         $0, %al
            call        printf

            incl        -4(%rbp)
            cmpl        $10, -4(%rbp)
            jl          2b

# Show the first four bytes of the array as one dword.

            lea         fmtFinal, %rdi
            mov         objectBytes, %esi
            mov         $0, %al
            call        printf

            leave
            ret