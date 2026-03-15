![](../../workflows/gds/badge.svg) ![](../../workflows/docs/badge.svg) ![](../../workflows/test/badge.svg) ![](../../workflows/fpga/badge.svg)

# UART-ALU Processor (Tiny Tapeout)

A small processor that receives opcode and two operands over UART, computes the result with an 8-bit ALU, and sends the result back over UART.

- [Read the documentation for project](docs/info.md)

## Protocol and opcodes

- **Frame:** Send 3 bytes (opcode, operand A, operand B); receive 1 byte (result). 8N1, same baud rate on both sides (e.g. 115200 at 10 MHz).
- **Opcodes:** 0x00 NOP, 0x01 ADD, 0x02 SUB, 0x03 AND, 0x04 OR, 0x05 XOR, 0x06 SHL, 0x07 SHR. SHL/SHR use B[2:0] as shift count.

## Wiring

- **uio[0] = RX** (chip receives from host TX)
- **uio[1] = TX** (chip sends to host RX)

## Testing

Tests need **Cocotb** and **Icarus Verilog**. Easiest: open the repo in VS Code/Cursor and use **Dev Container** (the container has the venv and tools). Then:

- **`make`** — führt die funktionierenden Tests aus: **test-alu** + **test-uart**
- **`make test-alu`** — nur ALU-Logik (alle 8 Opcodes)
- `make test-uart` — UART-Loopback (RX→TX)
- `make test-full` — voller UART-ALU-Integrationstest (kann noch Timeout haben)

Without the dev container: install Cocotb and Icarus (`pip install cocotb`, `iverilog` via your OS), then run the same commands.

**Hardware:** Connect a USB–serial adapter (115200 8N1) to RX/TX and send three bytes; read one byte result.

## What is Tiny Tapeout?

Tiny Tapeout is an educational project that aims to make it easier and cheaper than ever to get your digital and analog designs manufactured on a real chip.

To learn more and get started, visit https://tinytapeout.com.

## Set up your Verilog project

1. Add your Verilog files to the `src` folder.
2. Edit the [info.yaml](info.yaml) and update information about your project, paying special attention to the `source_files` and `top_module` properties. If you are upgrading an existing Tiny Tapeout project, check out our [online info.yaml migration tool](https://tinytapeout.github.io/tt-yaml-upgrade-tool/).
3. Edit [docs/info.md](docs/info.md) and add a description of your project.
4. Adapt the testbench to your design. See [test/README.md](test/README.md) for more information.

The GitHub action will automatically build the ASIC files using [LibreLane](https://www.zerotoasiccourse.com/terminology/librelane/).

## Enable GitHub actions to build the results page

- [Enabling GitHub Pages](https://tinytapeout.com/faq/#my-github-action-is-failing-on-the-pages-part)

## Resources

- [FAQ](https://tinytapeout.com/faq/)
- [Digital design lessons](https://tinytapeout.com/digital_design/)
- [Learn how semiconductors work](https://tinytapeout.com/siliwiz/)
- [Join the community](https://tinytapeout.com/discord)
- [Build your design locally](https://www.tinytapeout.com/guides/local-hardening/)

## What next?

- [Submit your design to the next shuttle](https://app.tinytapeout.com/).
- Edit [this README](README.md) and explain your design, how it works, and how to test it.
- Share your project on your social network of choice:
  - LinkedIn [#tinytapeout](https://www.linkedin.com/search/results/content/?keywords=%23tinytapeout) [@TinyTapeout](https://www.linkedin.com/company/100708654/)
  - Mastodon [#tinytapeout](https://chaos.social/tags/tinytapeout) [@matthewvenn](https://chaos.social/@matthewvenn)
  - X (formerly Twitter) [#tinytapeout](https://twitter.com/hashtag/tinytapeout) [@tinytapeout](https://twitter.com/tinytapeout)
  - Bluesky [@tinytapeout.com](https://bsky.app/profile/tinytapeout.com)
