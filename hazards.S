#include "riscv_test.h"
RVTEST_CODE_BEGIN
    li gp, 2
    li a0, 256
    li a1, 4
    addi a1, a1, 1
    add a2, a1, a1
    sw a2, 0(a0)
    lw a3, 0(a0)
    sub a4, a3, a1
    bne a4, a1, fail
    beq a4, a1, taken
    sw zero, 0(a0)
    addi a1, zero, 0
taken:
    lw a5, 0(a0)
    bne a5, a2, fail
    beqz a1, fail
    RVTEST_PASS
fail:
    RVTEST_FAIL
RVTEST_CODE_END
