# Research SOC — Project Context & Engineering Notes

## 1. System & Hardware Overview
- **Target Architecture:** Handheld game console prototype (Game Boy-style) and post-tapeout custom ASIC/PCB featuring a **CV32E40P** RISC-V core, **2D GPU** (sprites, tilemaps, layers, audio engine), and a **sub-720p display** (baseline target: **320×240 @ 60 FPS**, 16-bit RGB565, double-buffered = **307.2 KB**).
- **Selected Working Memory IC:** **Winbond W957D8MFYA5I** (128 Mbit / **16 MB** 1.8 V HyperRAM, 24-ball TFBGA 6×8 mm, HyperBus x8 DDR interface: `CK`, `CK#`, `CS#`, `RWDS`, `DQ[7:0]`, `RESET#`).
  - *BOM Note:* Check distributor lifecycle/stock status before locking the final post-tapeout BOM, as `W957D8MFYA5I` has appeared on obsolescence/last-time-buy notices on some distributor listings.
- **FPGA Prototyping Board:** **Digilent Nexys Video** (XC7A200T-1SBG484C Artix-7):
  - **On-Chip Block RAM (BRAM):** ~13 Mbits (~1.625 MB) single-cycle internal SRAM.
  - **External Volatile RAM:** 512 MiB DDR3 SDRAM (16-bit bus up to 800 MT/s, 1.5 V bank, managed via Vivado **MIG** IP with AXI4 slave interface).
  - **Non-Volatile Storage:** 32 MiB Quad-SPI Flash + MicroSD card slot (no mechanical HDD or onboard SSD).
  - **Expansion & I/O:** 160-pin ANSI/VITA 57.1 FMC LPC connector (Banks 15 & 16 with programmable **VADJ**: 1.2 V default at boot, configurable via `SET_VADJ[1:0]` to 1.8 V, 2.5 V, or 3.3 V), HDMI/DisplayPort, 24-bit audio codec, and buttons/switches.
- **Prior Nexys A7 Reference Notes:** Digilent Nexys A7 has 128 MiB DDR2 SDRAM (16-bit bus @ ~325–333 MHz) and Pmod headers rather than an FMC connector.

## 2. Two-Stage Prototyping & Custom PCB Strategy
1. **Stage 1A — Immediate Bring-Up on Nexys Video (No PCB Required):**
   - Run 320×240 @ 60 FPS using internal BRAM (~1.625 MB total; ~1.3 MB left after 307.2 KB double buffer) or use the onboard 512 MiB DDR3 via Vivado MIG.
   - Keep CPU, 2D GPU, and audio bus interfaces standardized (AXI4 / OBI) so swapping memory controllers later requires minimal changes.
2. **Stage 1B — Pre-Tapeout Validation on Custom FMC Mezzanine PCB:**
   - Real ASICs face a silicon die-area bottleneck for large on-chip SRAM and must rely on external memory (~12–13 pins for HyperRAM).
   - Build a **160-pin FMC LPC mezzanine card** holding the **Winbond W957D8MFYA5I** plus display/audio/control hardware to validate HyperRAM controller RTL, burst arbitration, initial latency (~35–40 ns), and chip-select low refresh limits ($t_{CSM} \le 4\ \mu\text{s}$) before tapeout.
   - Avoid Pmod headers for high-speed HyperRAM edges due to 100 Ω series protection resistors on Pmod pins.
3. **Stage 2 — Post-Tapeout Handheld Mainboard PCB:**
   - Reuse the validated **Winbond W957D8MFYA5I** circuit, decoupling, and peripheral layout around the fabricated ASIC, paired with a **MicroSD card slot** (and optional 8–32 MB QSPI Flash) for non-volatile game/firmware storage.

## 3. Altium Designer Pre-Schematic & FMC Mezzanine Checklist
- **Reference Files & Footprint:** Download the Nexys Video Master XDC and Nexys Video FMC Trace Lengths spreadsheet from Digilent; place a 160-pin FMC LPC connector (e.g., Samtec `ASP-134604-01` or `ASP-134603-01`) from Manufacturer Part Search and map `LA[00:33]` pairs for `CK`, `CK#`, `RWDS`, `CS#`, `DQ[7:0]`, `RESET#`, plus display/audio/SD signals.
- **Timing & Trace Length:** Account for Nexys Video internal PCB skew + FMC connector + mezzanine trace length; keep HyperRAM traces short (~50–75 mm total) and length-matched (within ~±2–3 mm).
- **Power & VADJ Boot Behavior:** `VADJ` defaults to **1.2 V** at power-up until the FPGA bitstream sets `SET_VADJ[1:0] = 01` for **1.8 V**; ensure the W957D8MFYA5I and any level shifters tolerate 1.2 V at boot without back-powering FPGA I/O banks, and power the memory rail cleanly via `VADJ` or a 3.3 V-to-1.8 V regulator from FMC `3P3V`.
- **Stack-Up & Constraints:** Configure a **4-layer stack-up** (Top Signal / GND / Power / Bottom Signal) in Altium's Layer Stack Manager targeting **50 Ω single-ended** and **100 Ω differential** (`CK`/`CK#`) impedance, group signals into Net Classes (`MEM_DATA`, `MEM_CLK`, `MEM_CTRL`) via Blankets/Parameter Sets, and sync pinouts with Vivado.

## 4. Resolution & Bandwidth Reality Check (Sub-720p vs. 720p / 1080p @ 60 FPS)
- **160×144 to 320×240 @ 60 FPS (RGB565):** ~2.8–9.2 MB/s display scanout; fits comfortably in BRAM (307.2 KB double-buffered at 320×240) and leaves ~90%+ of the W957D8MFYA5I's ~250–330 MB/s realistic throughput available for the 2D GPU, audio, and CV32E40P core.
- **720p (1280×720) @ 60 FPS:** ~110.6 MB/s scanout (RGB565) or ~166 MB/s (RGB888); exceeds 1.625 MB BRAM, fits capacity-wise in 16 MB HyperRAM, but competes heavily with GPU/audio/CPU traffic.
- **1080p (1920×1080) @ 60 FPS:** ~248.8 MB/s scanout (RGB565) or ~373 MB/s (RGB888); exceeds BRAM, strains or exceeds HyperRAM bandwidth/capacity for full bitmaps—use onboard DDR3 (via MIG) or procedural/tile-on-the-fly rendering if targeting high-res output.

## 5. Remaining Team Sign-Off Items
- Confirm worst-case combined read/write bandwidth for CV32E40P + 2D GPU + audio and burst vs. random access patterns (keeping transactions within $t_{CSM} \le 4\ \mu\text{s}$).
- Confirm non-volatile storage interface: MicroSD (SPI vs. 4-bit SDIO) and whether to include onboard QSPI Flash (8–32 MB) for standalone boot/saves/logs.

## 6. Chip-side constraints and decisions (added Dec 2026)
Sources: `core-v-mcu-wafer-space` repo (`docs/reference/design.md`, `docs/explanation/decisions.md`, `flow/config.yaml`) and the team lead.

**Decisions since sections 1-5 were written**
- **Memory part is now the 3.0 V W957A8MFYA5I** (same datasheet, ballout and package as the 1.8 V W957D8MFYA5I). GF180 pads are 3.3 V / 5 V, not 1.8 V.
- FMC pin assignment, XDC and trace-length matching are in `hyperram_fmc_pinmap.md` and `hyperram_fmc.xdc`. PCB steps are in `pcb_design_steps.md`.

**Clock domains**
- Slow domain (CPU, TCDM, slow peripherals): 5 MHz. The core logic does not close timing at 166 ns.
- **Fast domain (memory controller, audio controller, GPU, interconnect): target 50 MHz** (confirmed with the lead). CDC FIFOs sit between the domains.
- Open: how the 50 MHz is generated. The diagram shows a clock divider or a multiplier (PLL/FLL). There is no open GF180 PLL in the repo.

**HyperRAM timing at 50 MHz** ($t_{CK} = 20$ ns, lowest initial latency $L = 3$)

$$
N_{\text{data}} = \frac{t_{CSM}}{t_{CK}} - 3 - 2L = 200 - 3 - 6 = 191 \text{ clocks} \approx 382 \text{ bytes per CS# low}
$$

- Peak 100 MB/s. A 64-byte burst gives $32/(3+6+32) \approx 78\%$, about 78 MB/s. The 320x240 display needs about 9.2 MB/s.
- Burst length limits: tCSM = 4 us, and no burst across the die boundary (word address 0x400000).
- Risk to check in STA: read capture on RWDS through the GF180 pads (pad delay out, memory tCKD up to 6.5 ns at 3.0 V, pad delay in) against the 10 ns half period.

**Supplies**
- Core 3.3 V. I/O ring is 5.0 V in the current config (`gf180mcu_ocd_io`, level shifter in each pad).
- The flow already checks the pads against the library's 3.3 V corner files. HyperRAM VCC max is 3.6 V and no pin may exceed VCC + 0.5 V.
- Open: run DVDD at 3.3 V so the HyperRAM connects directly. Confirm the allowed DVDD range in the `gf180mcu_ocd_io` liberty files after `make pdk`. If it must stay 5 V, level shifters are needed on all 12 signals.

**Pads**
- 40 bidirectional signal pads, 39 assigned, 1 spare. Pad count and positions are fixed by the wafer.space template.
- HyperBus is currently cut (`N_HYPER = 0`). HyperRAM needs 12 pads (13 with CK#), so GPIO pads must be reassigned.
