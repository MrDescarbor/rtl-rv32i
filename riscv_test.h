#pragma once
#define RVTEST_RV32U
#define RVTEST_RV64U
#define TESTNUM gp
#define RVTEST_CODE_BEGIN .section .text; .global _start; _start:
#define RVTEST_CODE_END unimp
#define RVTEST_DATA_BEGIN .balign 16; begin_signature:
#define RVTEST_DATA_END end_signature:
#define RVTEST_PASS li gp,1; ebreak
#define RVTEST_FAIL slli gp,gp,1; ori gp,gp,1; ebreak
