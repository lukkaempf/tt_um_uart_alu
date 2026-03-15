# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge

@cocotb.test()
async def test_uart_loopback(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="us").start())

    dut.rst_n.value = 0
    dut.send.value = 0
    dut.data_in.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)

    # Send 0x55 and wait for valid_out
    dut.data_in.value = 0x55
    dut.send.value = 1
    await ClockCycles(dut.clk, 1)
    dut.send.value = 0

    # Loopback: ~10*16*10 = 1600 ticks per byte (bit_period=10, 16 ticks/bit, 10 bits)
    for _ in range(2000):
        await ClockCycles(dut.clk, 1)
        if dut.valid_out.value:
            break
    assert dut.valid_out.value, "Expected valid_out within 2000 cycles"
    assert dut.data_out.value == 0x55, f"Expected 0x55, got {dut.data_out.value.integer}"
