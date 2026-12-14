# External RTL and PCB references

Checked 2026-12-14 by reading the code. Nothing has been simulated or synthesized.

## Closest to this chip (GF180 or CORE-V-MCU)

| Repo | Language | Licence | What it is | Use for |
|---|---|---|---|---|
| [embelon/wb_hyperram](https://github.com/embelon/wb_hyperram) | Verilog/SystemVerilog | Apache 2.0 | Wishbone HyperRAM controller; a GF180 version was taped out ([gf180-wb-hyperram](https://github.com/embelon/gf180-wb-hyperram)) | First HyperRAM controller to read; HyperRAM clock is half the bus clock |
| [gregdavill/gf180mcu-tricycle](https://github.com/gregdavill/gf180mcu-tricycle) | SystemVerilog | Apache 2.0 | wafer.space GF180 microcontroller, 3.3 V, 50 MHz target | Booting from SPI flash (execute in place), PSRAM, SRAM macros |
| [MichaelBell/ws03-tinyqv-bio](https://github.com/MichaelBell/ws03-tinyqv-bio) | Verilog | Apache 2.0 | wafer.space RISC-V SoC | Running code straight from QSPI flash |
| [pulp-platform/udma_qspi](https://github.com/pulp-platform/udma_qspi) | SystemVerilog | Solderpad 0.51 | uDMA QSPI master | Compare with the chip repo's QSPI block |
| [pulp-platform/udma_sdio](https://github.com/pulp-platform/udma_sdio) | SystemVerilog | Solderpad 0.51 | uDMA SD card interface | Compare with the chip repo's SD block |
| [pulp-platform/hyperbus](https://github.com/pulp-platform/hyperbus) | SystemVerilog | Solderpad 0.51 | AXI4 HyperBus controller, tested with HyperRAM | Larger reference; needs an AXI bridge |

## Other

| Repo | Language | Licence | What it is | Use for |
|---|---|---|---|---|
| [2AMLogic/sky130-hyperram-ctrl](https://github.com/2AMLogic/sky130-hyperram-ctrl) | Verilog | Apache 2.0 | HyperBus controller on SKY130, designed by AI agents | Read-strobe timing ideas; verify anything taken from it |
| [irfannhlm/OpenQSPI_Chipathon2026](https://github.com/irfannhlm/OpenQSPI_Chipathon2026) | SystemVerilog | No licence file found | APB QSPI master aimed at GF180 | Reading and testbench ideas only |

## HyperRAM

| Repo | Language | Licence | Tied to | Use for |
|---|---|---|---|---|
| [picolemon/hyperram](https://github.com/picolemon/hyperram) | VHDL | MIT | No vendor I/O primitives in the controller; PLLs in the examples | Board schematic with the same RAM (W957A8MFYA5I); simple Wishbone controller |
| [MJoergen/HyperRAM](https://github.com/MJoergen/HyperRAM) | VHDL-2008 | MIT | Xilinx IDELAY and XPM; 90 degree and 200 MHz clocks | State machine structure; testbench and simulation model |
| [gtjennings1/HyperBUS](https://github.com/gtjennings1/HyperBUS) | Verilog | MIT text in file headers, no LICENSE file | Lattice iCE40 SB_IO | Short Verilog controller to read; fixed write latency |

## SPI / QSPI flash (not SD card)

| Repo | Language | Licence | Tied to | Use for |
|---|---|---|---|---|
| [GOOD-Stuff/FPGA-SPI-Flash](https://github.com/GOOD-Stuff/FPGA-SPI-Flash) | Verilog | MIT | Vivado FIFO and debug IP; Kintex-7 | Programming sequence for an N25Q128A flash |

## SD card

| Repo | Language | Licence | Tied to | Use for |
|---|---|---|---|---|
| [ZipCPU/sdspi](https://github.com/ZipCPU/sdspi) | Verilog | **GPL v3** | Optional DDR/SERDES I/O files for fast modes | SPI (`rtl/spi/`) and SDIO (`rtl/sdio/`) controllers, Wishbone; drivers in `sw/` |

GPL v3 is copyleft: ask the team lead before copying this code into the chip. The CORE-V-MCU docs already list an SD card interface, so check that first.

## Notes for the GF180 chip

- Vendor primitives (IDELAY, XPM, SB_IO, Vivado IP) do not exist in GF180 and must be replaced.
- VHDL sources need converting or rewriting if the chip flow takes only Verilog/SystemVerilog.
- picolemon: in the port list, `wdata_o` is an output and `rdata_i` is an input. Check the direction of each before connecting.
- Check latency and configuration register values against the W957A8MFY datasheet.
- Keep the copyright and licence notice with any copied code.

## Listed earlier, not yet checked

- [OpenHBMC](https://github.com/OVGN/OpenHBMC): AXI4 HyperBus controller for Xilinx 7-series
- [ZipCPU/qspiflash](https://github.com/ZipCPU/qspiflash): Wishbone SPI flash controllers
