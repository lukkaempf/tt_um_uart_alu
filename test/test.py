# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import os
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge

# GL_TEST: gate-level netlist synthesized at 50 MHz / 115200 baud -> BIT_PERIOD=27 -> 432 cycles/bit
# RTL:     testbench overrides to 100 kHz / 4800 baud -> BIT_PERIOD=1 -> 16 cycles/bit
CYCLES_PER_BIT = 432 if os.environ.get("GL_TEST") == "1" else 16
BYTE_CYCLES = 10 * CYCLES_PER_BIT


async def uart_send_byte(dut, byte_val):
    """Trigger TB's synchronous UART sender (same clock as DUT -> fixed timing)."""
    dut.send_byte_data.value = int(byte_val) & 0xFF
    dut.send_trigger.value = 1
    await ClockCycles(dut.clk, 1)
    dut.send_trigger.value = 0
    for _ in range(BYTE_CYCLES + 10):
        await ClockCycles(dut.clk, 1)
        if dut.send_busy.value == 0:
            break
    else:
        pass
    await ClockCycles(dut.clk, 2)


async def uart_read_byte(dut, timeout_cycles=15000):
    """Read one 8N1 byte from TX (uio_out[1]). Sample on rising edge."""
    def tx():
        return (int(dut.uio_out.value) >> 1) & 1

    for _ in range(timeout_cycles):
        await RisingEdge(dut.clk)
        if tx() == 0:
            break
    else:
        return None
    await ClockCycles(dut.clk, CYCLES_PER_BIT + CYCLES_PER_BIT // 2)
    result = 0
    for i in range(8):
        await RisingEdge(dut.clk)
        result |= tx() << i
        await ClockCycles(dut.clk, CYCLES_PER_BIT - 1)
    return result


@cocotb.test()
async def test_uart_alu_all_opcodes(dut):
    dut._log.info("Start")
    cocotb.start_soon(Clock(dut.clk, 10, unit="us").start())

    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.send_trigger.value = 0
    dut.send_byte_data.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 30)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 100)

    async def run_cmd(opcode, a, b, expected):
        await uart_send_byte(dut, opcode)
        await uart_send_byte(dut, a)
        await uart_send_byte(dut, b)
        res = await uart_read_byte(dut)
        assert res is not None, f"Timeout reading result for op {opcode}"
        assert res == expected, f"opcode={opcode} a={a} b={b}: expected {expected}, got {res}"
        dut._log.info("opcode=%d a=%d b=%d -> %d", opcode, a, b, res)

    await run_cmd(0x00, 0xFF, 0xFF, 0)
    await run_cmd(0x01, 20, 30, 50)
    await run_cmd(0x02, 5, 2, 3)
    await run_cmd(0x03, 0xF0, 0x0F, 0)
    await run_cmd(0x04, 0xF0, 0x0F, 0xFF)
    await run_cmd(0x05, 0xFF, 0x0F, 0xF0)
    await run_cmd(0x06, 1, 3, 8)
    await run_cmd(0x07, 8, 2, 2)

    dut._log.info("All opcodes passed")
