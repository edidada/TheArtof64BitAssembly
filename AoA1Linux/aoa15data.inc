# aoa15data.inc
#
# Data table for the chapter 15 listings. Data only; no asmMain and no
# exported symbols.

            .ifndef     AOA15DATA_INC
            .set        AOA15DATA_INC, 1

            .section    const, "a"
            .balign     8
aoa15table:     .quad       10, 20, 30, 40, 50
            .equ        aoa15tblLen, 5

            .text
            .endif