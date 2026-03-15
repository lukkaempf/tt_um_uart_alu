# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

OP_NOP, OP_ADD, OP_SUB, OP_AND, OP_OR, OP_XOR, OP_SHL, OP_SHR = range(8)


@cocotb.test()
async def test_alu_all_ops(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="us").start())

    # NOP -> 0
    dut.opcode.value = OP_NOP
    dut.a.value = 0xFF
    dut.b.value = 0xFF
    await ClockCycles(dut.clk, 1)
    assert dut.result.value == 0

    # ADD
    dut.opcode.value = OP_ADD
    dut.a.value = 20
    dut.b.value = 30
    await ClockCycles(dut.clk, 1)
    assert dut.result.value == 50

    # SUB
    dut.opcode.value = OP_SUB
    dut.a.value = 5
    dut.b.value = 2
    await ClockCycles(dut.clk, 1)
    assert dut.result.value == 3

    # AND
    dut.opcode.value = OP_AND
    dut.a.value = 0xF0
    dut.b.value = 0x0F
    await ClockCycles(dut.clk, 1)
    assert dut.result.value == 0

    # OR
    dut.opcode.value = OP_OR
    dut.a.value = 0xF0
    dut.b.value = 0x0F
    await ClockCycles(dut.clk, 1)
    assert dut.result.value == 0xFF

    # XOR
    dut.opcode.value = OP_XOR
    dut.a.value = 0xFF
    dut.b.value = 0x0F
    await ClockCycles(dut.clk, 1)
    assert dut.result.value == 0xF0

    # SHL: 1 << 3 = 8
    dut.opcode.value = OP_SHL
    dut.a.value = 1
    dut.b.value = 3
    await ClockCycles(dut.clk, 1)
    assert dut.result.value == 8

    # SHR: 8 >> 2 = 2
    dut.opcode.value = OP_SHR
    dut.a.value = 8
    dut.b.value = 2
    await ClockCycles(dut.clk, 1)
    assert dut.result.value == 2
