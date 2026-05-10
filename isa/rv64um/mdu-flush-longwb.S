#include "riscv_test.h"

RVTEST_RV64M
RVTEST_CODE_BEGIN

  li gp, 1
  li x5, 0x111
  li x6, 0x222
  li x1, 33
  li x2, 44

  # Branch resolved in E should flush the following younger instructions.
  beq x0, x0, taken
  mul x5, x1, x2        # flushed: would be 1452 if incorrectly executed
  div x6, x1, x2        # flushed: would be 0 if incorrectly executed

taken:
  # Wait longer than mul pipeline / dummy div latency.
  addi x10, x0, 32
wait_loop:
  addi x10, x10, -1
  bne x10, x0, wait_loop

  li x20, 0x111
  bne x5, x20, fail
  li x20, 0x222
  bne x6, x20, fail

  RVTEST_PASS

fail:
  RVTEST_FAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
RVTEST_DATA_END
