# Listing 19-4
#
# Population count of a cset (the number of members in the set), done
# three ways:
#
#   bit-loop   one BT per bit of the 256-bit set
#   swar-64    the classic shift/mask/add sequence on each of the four
#              qwords, with a multiply that sums the four byte counts
#   popcnt     the POPCNT instruction, used only when CPUID leaf 1
#              reports it (ECX bit 23)
#
# The sets are empty, alphanumeric (62 characters) and full (256 bits).
# Every version is compared against the expected count; the program
# prints one line per version and set with OK or FAIL.
#
#   $gcc -o listing19-4 -fno-pie -no-pie c.cpp listing19-4.s -lstdc++


            .section    const, "a"
ttlStr:     .asciz      "Listing 19-4"
fmtLine:    .asciz      "%-6s %-10s count=%llu (expected %llu)  %s\n"
noPopStr:   .asciz      "CPU does not support POPCNT; skipping that version\n"
okStr:      .asciz      "OK"
failStr:    .asciz      "FAIL"
emptyName:  .asciz      "empty"
alnumName:  .asciz      "alnum"
fullName:   .asciz      "full"
bitName:    .asciz      "bit-loop"
swarName:   .asciz      "swar-64"
instrName:  .asciz      "popcnt"

# SWAR constants, read as memory operands so the assembler does not
# have to encode 64-bit immediates.

m5555:      .quad       0x5555555555555555
m3333:      .quad       0x3333333333333333
m0f0f:      .quad       0x0f0f0f0f0f0f0f0f
m0101:      .quad       0x0101010101010101

            .data
            .balign 16
emptyCset:  .fill       32, 1, 0
            .balign 16
alnumCset:  .fill       32, 1, 0
            .balign 16
fullCset:   .fill       32, 1, 0

            .text
            .extern     printf

# l194_add: %rdi = cset, %ecx = character code.

l194_add:
            btsq        %rcx, (%rdi)
            ret

# l194_popBit: %rdi = cset.  Returns %rax = member count, one BT per bit.

l194_popBit:
            xor         %eax, %eax
            xor         %ecx, %ecx
1:          btq         %rcx, (%rdi)
            jnc         2f
            inc         %rax
2:          inc         %rcx
            cmpq        $256, %rcx
            jb          1b
            ret

# l194_swar64: %rax = value.  Returns %rax = number of set bits.

l194_swar64:
            mov         %rax, %rdx
            shr         $1, %rdx
            mov         m5555, %rcx
            and         %rcx, %rdx
            sub         %rdx, %rax          # pairs: 2-bit sums
            mov         %rax, %rdx
            shr         $2, %rdx
            mov         m3333, %rcx
            and         %rcx, %rax
            and         %rcx, %rdx
            add         %rdx, %rax          # nibbles: 4-bit sums
            mov         %rax, %rdx
            shr         $4, %rdx
            add         %rdx, %rax
            mov         m0f0f, %rcx
            and         %rcx, %rax          # bytes: 8-bit sums
            mov         m0101, %rdx
            imul        %rdx, %rax          # total into the top byte
            shr         $56, %rax
            ret

# l194_popSWAR: %rdi = cset.  Returns %rax = member count using the
# SWAR routine on each of the four qwords.

l194_popSWAR:
            sub         $8, %rsp

            mov         (%rdi), %rax
            call        l194_swar64
            mov         %rax, (%rsp)

            mov         8(%rdi), %rax
            call        l194_swar64
            add         %rax, (%rsp)

            mov         16(%rdi), %rax
            call        l194_swar64
            add         %rax, (%rsp)

            mov         24(%rdi), %rax
            call        l194_swar64
            add         (%rsp), %rax

            add         $8, %rsp
            ret

# l194_popInstr: %rdi = cset.  Returns %rax = member count using POPCNT.

l194_popInstr:
            popcnt      (%rdi), %rax
            popcnt      8(%rdi), %rdx
            add         %rdx, %rax
            popcnt      16(%rdi), %rdx
            add         %rdx, %rax
            popcnt      24(%rdi), %rdx
            add         %rdx, %rax
            ret

# l194_show: print one result line.
#
#   %rdi = set name, %rsi = method name, %edx = count, %ecx = expected

l194_show:
            sub         $8, %rsp
            cmpl        %ecx, %edx
            lea         failStr, %r9
            jne         1f
            lea         okStr, %r9
1:          mov         %ecx, %r8d
            mov         %edx, %ecx
            mov         %rsi, %rdx
            mov         %rdi, %rsi
            lea         fmtLine, %rdi
            mov         $0, %al
            call        printf
            add         $8, %rsp
            ret

# l194_runSet: run every counting version on one set.
#
#   %rdi = set, %rsi = set name, %edx = expected count
#   %ecx = nonzero when POPCNT is available

l194_runSet:
            push        %rbx
            push        %r12
            push        %r13
            push        %r14
            sub         $8, %rsp

            mov         %rdi, %rbx          # set
            mov         %rsi, %r12          # set name
            mov         %edx, %r13d         # expected count
            mov         %ecx, %r14d         # POPCNT available

            mov         %rbx, %rdi
            call        l194_popBit
            mov         %r12, %rdi
            lea         bitName, %rsi
            mov         %eax, %edx
            mov         %r13d, %ecx
            call        l194_show

            mov         %rbx, %rdi
            call        l194_popSWAR
            mov         %r12, %rdi
            lea         swarName, %rsi
            mov         %eax, %edx
            mov         %r13d, %ecx
            call        l194_show

            test        %r14d, %r14d
            jz          1f
            mov         %rbx, %rdi
            call        l194_popInstr
            mov         %r12, %rdi
            lea         instrName, %rsi
            mov         %eax, %edx
            mov         %r13d, %ecx
            call        l194_show
1:          add         $8, %rsp
            pop         %r14
            pop         %r13
            pop         %r12
            pop         %rbx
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
            sub         $48, %rsp

# CPUID overwrites EBX, which the SysV ABI requires us to preserve.
# -16(%rbp) is an 8-byte slot so the whole register comes back.

            mov         %rbx, -16(%rbp)

# Does this CPU have POPCNT?  Leaf 1, ECX bit 23.

            mov         $1, %eax
            xor         %ecx, %ecx
            cpuid
            and         $0x00800000, %ecx
            movl        %ecx, -4(%rbp)

            cmpl        $0, -4(%rbp)
            jne         1f
            mov         $0, %al
            lea         noPopStr, %rdi
            call        printf
1:
# Build the alphanumeric set: '0'-'9', 'A'-'Z', 'a'-'z' (62 members).

            movl        $0x30, -8(%rbp)     # '0'
2:          cmpl        $0x3a, -8(%rbp)     # one past '9'
            jge         3f
            lea         alnumCset, %rdi
            movl        -8(%rbp), %ecx
            call        l194_add
            incl        -8(%rbp)
            jmp         2b
3:          movl        $0x41, -8(%rbp)     # 'A'
4:          cmpl        $0x5b, -8(%rbp)     # one past 'Z'
            jge         5f
            lea         alnumCset, %rdi
            movl        -8(%rbp), %ecx
            call        l194_add
            incl        -8(%rbp)
            jmp         4b
5:          movl        $0x61, -8(%rbp)     # 'a'
6:          cmpl        $0x7b, -8(%rbp)     # one past 'z'
            jge         7f
            lea         alnumCset, %rdi
            movl        -8(%rbp), %ecx
            call        l194_add
            incl        -8(%rbp)
            jmp         6b
7:
# Build the full set: all 256 bit positions.

            movl        $0, -8(%rbp)
8:          cmpl        $256, -8(%rbp)
            jge         9f
            lea         fullCset, %rdi
            movl        -8(%rbp), %ecx
            call        l194_add
            incl        -8(%rbp)
            jmp         8b
9:
# Run all the counting versions on each set.

            lea         emptyCset, %rdi
            lea         emptyName, %rsi
            mov         $0, %edx
            mov         -4(%rbp), %ecx
            call        l194_runSet

            lea         alnumCset, %rdi
            lea         alnumName, %rsi
            mov         $62, %edx
            mov         -4(%rbp), %ecx
            call        l194_runSet

            lea         fullCset, %rdi
            lea         fullName, %rsi
            mov         $256, %edx
            mov         -4(%rbp), %ecx
            call        l194_runSet

            mov         -16(%rbp), %rbx
            leave
            ret