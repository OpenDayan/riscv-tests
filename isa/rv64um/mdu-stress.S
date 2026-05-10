#include "riscv_test.h"

RVTEST_RV64M
RVTEST_CODE_BEGIN

  # ------------------------------------------------------------
  # case 1: continuous 4 muls, should all enter mul pipeline
  # ------------------------------------------------------------
  li gp, 1
  li x1, 3
  li x2, 5
  li x3, 7
  li x4, 11
  li x5, 13
  li x6, 17
  li x7, 19
  li x8, 23

  mul x10, x1, x2       # 15
  mul x11, x3, x4       # 77
  mul x12, x5, x6       # 221
  mul x13, x7, x8       # 437

  li x20, 15
  bne x10, x20, fail
  li x20, 77
  bne x11, x20, fail
  li x20, 221
  bne x12, x20, fail
  li x20, 437
  bne x13, x20, fail

  # ------------------------------------------------------------
  # case 2: 5th mul after 4 in-flight muls.
  # If v_gpr slot full handling is wrong, this may deadlock or corrupt.
  # ------------------------------------------------------------
  li gp, 2
  li x1, 2
  li x2, 3
  li x3, 4
  li x4, 5
  li x5, 6
  li x6, 7
  li x7, 8
  li x8, 9
  li x9, 10
  li x14, 11

  mul x10, x1, x2       # 6
  mul x11, x3, x4       # 20
  mul x12, x5, x6       # 42
  mul x13, x7, x8       # 72
  mul x15, x9, x14      # 110, should wait until one vslot frees

  li x20, 6
  bne x10, x20, fail
  li x20, 20
  bne x11, x20, fail
  li x20, 42
  bne x12, x20, fail
  li x20, 72
  bne x13, x20, fail
  li x20, 110
  bne x15, x20, fail

  # ------------------------------------------------------------
  # case 3: mul producer followed immediately by dependent ALU consumer.
  # Consumer must wait until long writeback releases v_gpr.
  # ------------------------------------------------------------
  li gp, 3
  li x1, 9
  li x2, 9
  mul x5, x1, x2        # 81
  addi x6, x5, 1        # must see 81, result 82
  add  x7, x6, x5       # 163

  li x20, 82
  bne x6, x20, fail
  li x20, 163
  bne x7, x20, fail

  # ------------------------------------------------------------
  # case 4: branch flush kills younger mul/div.
  # Flushed MDU ops must not write back later.
  # ------------------------------------------------------------
  li gp, 4
  li x5, 1234
  li x6, 5678

  beq x0, x0, 1f
  mul x5, x6, x6        # flushed, must not overwrite x5
  div x6, x6, x1        # flushed, must not enter DivUnit
1:
  li x20, 1234
  bne x5, x20, fail
  li x20, 5678
  bne x6, x20, fail

  # Give any incorrectly-started long writeback time to appear.
  addi x0, x0, 0
  addi x0, x0, 0
  addi x0, x0, 0
  addi x0, x0, 0
  addi x0, x0, 0
  bne x5, x20, 2f       # x20 is 5678 here, so skip this bogus compare
2:
  li x20, 1234
  bne x5, x20, fail
  li x20, 5678
  bne x6, x20, fail

  # ------------------------------------------------------------
  # case 5: continuous div/rem requests.
  # Later div must not overwrite busy DivUnit state.
  # ------------------------------------------------------------
  li gp, 5
  li x1, 100
  li x2, 7
  li x3, 55
  li x4, 6
  li x5, -100
  li x6, 9

  div  x10, x1, x2      # 14
  divu x11, x3, x4      # 9
  rem  x12, x1, x2      # 2
  rem  x13, x5, x6      # -1

  li x20, 14
  bne x10, x20, fail
  li x20, 9
  bne x11, x20, fail
  li x20, 2
  bne x12, x20, fail
  li x20, -1
  bne x13, x20, fail

  RVTEST_PASS

fail:
  RVTEST_FAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
RVTEST_DATA_END
