# aoa15lib.inc
#
# Shared constants for the chapter 15 listings: the two newline values
# and a few string constants. Data only - this file never defines
# asmMain and never exports a symbol, so any listing may include it.
#
# The include guard makes a second inclusion harmless: Listing 15-4
# includes this file itself and also pulls it in through aoa15proc.inc.
#
# Gas resolves .include against the assembler's working directory, which
# is AoA1Linux when the CI script assembles the chapter 15 listings.

            .ifndef     AOA15LIB_INC
            .set        AOA15LIB_INC, 1

            .equ        NL, 10
            .equ        CR, 13

            .section    const, "a"
aoa15greet:     .asciz      "Hello from aoa15lib.inc"
aoa15name:      .asciz      "The Art of 64-bit Assembly (Gas edition)"
aoa15banner:    .asciz      "aoa15lib.inc: shared string constants loaded"

            .text
            .endif