# HyperRAM FMC Mezzanine PCB — Step-by-Step Design Guide

Companion to `context.md`. Covers the Stage 1B FMC mezzanine card (Nexys Video + Winbond HyperRAM). Most of it carries over to the Stage 2 handheld mainboard.

> **Part decision:** use **W957A8MFYA5I (3.0 V)**, not W957D8MFYA5I (1.8 V). GF180 pads are 3.3 V/5 V. Both parts share one datasheet, ballout and package, so the footprint is identical.

---

## 0. Big-picture flow

```mermaid
flowchart LR
  A[1. Requirements] --> B[2. Parts + Libraries]
  B --> C[3. Schematic]
  C --> D[4. ERC + Review]
  D --> E[5. Stack-up + Rules]
  E --> F[6. Placement]
  F --> G[7. Routing]
  G --> H[8. Power + Pours]
  H --> I[9. DRC + 3D check]
  I --> J[10. Fab outputs + Order]
  J --> K[11. Bring-up]
```

---

## 1. Lock the requirements (before opening Altium)

| Item | Decision / value |
|---|---|
| Carrier board | Digilent Nexys Video (FMC **LPC**, Banks 15/16 on `VADJ`) |
| Memory | W957A8MFYA5I, 128 Mb (2 × 64 Mb dies), HyperBus x8 |
| I/O voltage | **3.3 V** (`VADJ` set to 3.3 V by bitstream) |
| HyperBus clock | Plan for **≤ 100 MHz** (matches realistic GF180 speed); layout good to 200 MHz anyway |
| Clock type | **Single-ended `CK`** (memory default, CR1[6]=1). Route `CK#` as an optional pair only if pins allow |
| Other functions on card | Display connector, audio, buttons, MicroSD (list each with its I/O voltage) |
| Board size | FMC single-width mezzanine (check VITA 57.1 drawing for outline, hole positions and 10 mm stack height) |
| Layers | 4 (Top Sig / GND / PWR / Bottom Sig) |

Write a **pin budget**: HyperRAM needs 12 signals single-ended (`CK, CS#, RESET#, RWDS, DQ[7:0]`), or 13 with `CK#`. **The pin assignment is already done: see `hyperram_fmc_pinmap.md` and `hyperram_fmc.xdc`** (Bank 15, `LA03`-`LA15` P pins). Add display/audio/SD signals from the remaining pins (Bank 16 `LA17`-`LA33` is free) and confirm they fit.

---

## 2. Parts and libraries

1. **Download references**
   - Nexys Video reference manual, schematic, **Master XDC**, **FMC trace-length spreadsheet**.
   - W957x8MFYA datasheet (Rev A01-004).
   - VITA 57.1 FMC pinout (LPC subset).
2. **FMC connector:** Samtec `ASP-134604-01` (mezzanine side, LPC). Confirm it's the *mezzanine* (male) side, not the carrier side.
3. **HyperRAM footprint** (TFBGA-24, 6 × 8 mm, 1.0 mm pitch, 5×5-1 array):
   - Use Manufacturer Part Search, then **check it against datasheet p.44**: ball Ø 0.40 mm, suggested PCB land **≤ 0.35 mm** (NSMD).
   - Check A1 orientation and the ball map (p.4) pin by pin.
4. **Passives:** pick 0402 (or 0603 if hand-soldering) for decoupling and series resistors.
5. **Power parts** (see §3.3): load switch / LDO, TVS, ferrite if needed.
6. Run the **BOM availability check** now: lifecycle and stock on Digikey/Mouser for every part.

---

## 3. Schematic (sheet by sheet)

### 3.1 Sheet plan
1. `FMC_Connector` — the connector, all power pins, presence/geo pins.
2. `HyperRAM` — memory, decoupling, pull-ups, series resistors.
3. `Power` — rails, protection, sequencing.
4. `Peripherals` — display, audio, SD, buttons.
5. `Test_Debug` — test points, LEDs.

### 3.2 HyperRAM sheet checklist
- [ ] `VCC` and `VCCQ` tied to the **same 3.3 V rail**. The datasheet requires VCC = VCCQ, applied together, with VCC ≥ VCCQ.
- [ ] **CS# pull-up** to VCCQ (10 kΩ) keeps the chip deselected during power-up (datasheet p.33).
- [ ] **RESET#:** add a **10 kΩ pull-down** + FPGA control (see §3.3 "VADJ boot and power-on reset"). The internal weak pull-up is overridden by the external pull-down.
- [ ] **Series resistor footprints (0402, start at 0 Ω or 22–33 Ω)** at the *driver* end:
  - `CK`, `CS#`, `DQ[7:0]` driven by FPGA → resistors near the FMC connector.
  - `RWDS`, `DQ` read-back driven by memory → its drive strength is programmable (CR0[14:12]), so 0 Ω is usually fine.
- [ ] RFU balls left **unconnected**, no routing under them.
- [ ] Decoupling: **1 × 100 nF per VCC/VCCQ ball** (3 balls) + **1 × 1 µF** + **1 × 10 µF bulk** on the rail.
- [ ] Optional: tiny test pads on `CK`, `CS#`, `RWDS`, `DQ0` for scope probing (no long stubs).

### 3.3 Power sheet — protection questions answered

**Reverse-polarity protection — not needed on the FMC card.**
Power comes in through the keyed FMC connector, so it can't be plugged in backwards. A series diode/MOSFET would only waste voltage.
→ **Needed on Stage 2 (handheld)** if power comes from a removable battery, barrel jack or loose wires. Use a **P-MOSFET reverse-polarity circuit** or an **ideal-diode IC** (near-zero drop, unlike a Schottky). USB-C is keyed, but still add a TVS.

**Over-current protection — recommended, cheaply.**
- The carrier's rails have their own limits: **`VADJ` 2 A max (typical 0.1 A in use)** and **3.3 V 4 A max**, both shared with the rest of the Nexys Video. Keep your card's total well under that. The HyperRAM itself draws about 60 mA at 200 MHz.
- Add a **load switch with current limit + soft-start** (or an **eFuse**) on your main rail. It:
  - limits **inrush** from charging bulk capacitors (protects the carrier's regulator),
  - shuts down on a solder short during first power-up,
  - gives you an `EN` pin for sequencing.
- Inrush estimate without soft-start:

$$
I_{\text{inrush}} = C_{\text{bulk}}\,\frac{dV}{dt}
$$

  e.g. $C = 47\,\mu\text{F}$, $dV/dt = 3.3\,\text{V}/100\,\mu\text{s}$ → $I \approx 1.55\,\text{A}$. With a 1 ms soft-start → $\approx 155\,\text{mA}$.
- A **PTC fuse** is an acceptable low-cost alternative, but it's slow and has extra resistance.

**ESD / TVS:**
- Anything a human touches (buttons, SD slot, audio jack, display cable) gets a **low-capacitance TVS array**.
- HyperRAM lines stay on-board, so they don't need TVS. Adding TVS there just loads the high-speed lines.

**VADJ boot and power-on reset (important):**
`VADJ` boots at **1.2 V**, and the memory needs 2.7-3.6 V. The datasheet only guarantees its power-on reset if VCC first drops below $V_{RST} = 0.7\,\text{V}$ for $t_{PD} \ge 50\,\mu\text{s}$. Going straight from 1.2 V to 3.3 V does not do that.

The Nexys Video manual gives the sequence for changing `VADJ`: bring `VADJ_EN` low, set `SET_VADJ[1:0]`, then re-enable. `SET_VADJ = 11` gives 3.3 V (`01` = 1.8 V, `10` = 2.5 V, `00` = 1.2 V). That sequence also gives the memory a proper power cycle, if you do it this way:
1. FPGA configured (VADJ is 1.2 V). Hold `RESET#` low (10 kΩ pull-down does this at boot).
2. `VADJ_EN` = 0 and **wait long enough for VADJ to fall below 0.7 V for more than 50 µs**. The decay time depends on the load. **Measure it on a scope** and add margin.
3. `SET_VADJ` = `11`, then `VADJ_EN` = 1. The memory sees a clean 0 to 3.3 V ramp.
4. Wait for VADJ to be stable. Release `RESET#` (pulse width at least 200 ns when you use it as a reset, `RESET#` high to `CS#` low at least 200 ns).
5. Wait **tVCS = 150 µs** before the first access.

Keep the RESET# pull-down and the RTL reset sequence even if the power cycle works. They are cheap insurance.

> Power the memory from **VADJ** (FMC `VADJ` pins) so memory and FPGA I/O always share one voltage and nothing back-powers. Nexys Video limits: **VADJ 2 A max**, **3.3 V rail 4 A max**, both shared with the rest of the board (VADJ also feeds Banks 15/16, the buttons, the switches and the XADC Pmod).

### 3.4 FMC connector sheet
- [ ] `PRSNT_M2C_L` → **GND** on the mezzanine (tells the carrier a card is present).
- [ ] `GA0`/`GA1` (geographical address): leave per carrier docs.
- [ ] Optional: I²C ID **EEPROM** on `3P3VAUX` per VITA 57.1 (nice to have; check whether Nexys Video reads it).
- [ ] Connect **every** GND pin of the connector.
- [ ] Use the pin map in `hyperram_fmc_pinmap.md` (lengths from the trace-length spreadsheet are already compared there).
- [ ] `RWDS` is on `LA12_P`, a clock-capable (SRCC) pin, because the FPGA uses it as the read capture strobe.
- [ ] The XDC from Digilent uses `LVCMOS12`. Use `LVCMOS33` for these pins (see `hyperram_fmc.xdc`).
- [ ] The Nexys Video manual says the carrier does not read the FMC ID EEPROM automatically, so you do not need one. `PRSNT_M2C_L` is on connector pin H2 in the schematic.

---

## 4. ERC and schematic review
1. Run **Project → Validate** (ERC). Clear every error and make sure each remaining warning is intended.
2. Cross-probe the FMC pin map against the **Master XDC** and the Vivado pinout. Export the pinout to a CSV and diff it.
3. Peer review with the team (memory, RTL and display owners) using a printed PDF.
4. Freeze the BOM revision.

---

## 5. Stack-up and design rules

### 5.1 Stack-up (get the real numbers from your fab)
Use your fab's published 4-layer impedance stack-up (e.g. JLCPCB/PCBWay 1.6 mm), and enter it in **Layer Stack Manager**:

| Layer | Use |
|---|---|
| L1 Top | HyperRAM + high-speed signals (microstrip) |
| L2 | **Solid GND** — never split under HyperRAM |
| L3 | Power (3.3 V pour, other rails as islands) |
| L4 Bottom | Low-speed signals, extra routing |

Have Altium's impedance calculator find the trace width for **50 Ω single-ended** (and 100 Ω diff if `CK#` is used). Then **order with impedance control**.

### 5.2 Rules (Design → Rules)
- Net classes: `MEM_CLK` (CK, CK#), `MEM_DATA` (DQ[7:0], RWDS), `MEM_CTRL` (CS#, RESET#).
- Width rules from the impedance profile for MEM classes.
- **Length matching:** `MEM_DATA` + `MEM_CLK` in one matched group.
  - Propagation on FR-4 microstrip ≈ 6–7 ps/mm, so 3 mm ≈ 20 ps. The setup/hold window at 100 MHz is 1.0 ns, so ±2–3 mm is very safe (and still fine at 200 MHz).

$$
t_{\text{skew}} \approx \Delta L \times 6.5\,\tfrac{\text{ps}}{\text{mm}}
$$

  - **Carrier traces are 78-84 mm** (spreadsheet). Match the *total* path: tune the mezzanine traces so carrier + mezzanine is equal for every signal. The extra length needed per signal is in `hyperram_fmc_pinmap.md` (0 to 3 mm).
  - Add the carrier length in Altium as a pin-delay/offset so the length report shows totals.
- Clearance: ≥ 3× trace width between HyperRAM nets where possible (crosstalk).
- Via sizes per fab minimum; BGA fanout via e.g. 0.3 mm drill / 0.5–0.6 mm pad.

---

## 6. Placement
1. Place the **FMC connector** first, at the exact VITA 57.1 position. Lock it.
2. Add **mounting holes** at the standard positions (standoffs to the carrier).
3. Place the **HyperRAM as close to the HyperRAM `LA` pins as possible** (keep the mezzanine run short. The carrier already adds about 80 mm, so expect 90-110 mm total, which is fine at 25-50 MHz).
4. Decoupling caps: on the **bottom side directly under the BGA**, or tight on top, with the shortest via-to-ball path.
5. Series resistors close to the driver pins.
6. Power circuitry away from the memory, near the FMC power pins.
7. Connectors (display/audio/SD) on board edges.
8. Check component heights against the FMC stack-height keep-out (10 mm standard). Tall parts mustn't hit the carrier.

---

## 7. Routing (in priority order)
1. **BGA fanout:** dog-bone vias for the inner balls. At 1.0 mm pitch the outer row routes straight out on L1, and there's no need for via-in-pad.
2. **CK** first: shortest, smooth 45° bends, solid GND below, no vias if possible.
3. **DQ[7:0] + RWDS** as one bundle on L1, same number of vias each.
4. **Length tune** with Interactive Length Tuning (accordion away from other nets).
5. **CS#, RESET#** (not timing-critical).
6. Everything else.

Rules of thumb:
- Never route a high-speed trace across a gap or split in the GND plane.
- When a signal changes layer, put a **GND stitching via** next to its via (return path).
- Avoid stubs (test pads directly on the trace, not on a branch).

---

## 8. Power distribution and copper pours
- L3 3.3 V pour under the memory area. Keep other rails out from under the HyperRAM.
- GND pour on L1/L4 stitched to L2 with vias every ~5 mm, especially around the board edge and the memory.
- Check trace widths for current with Altium's calculator or IPC-2152 (power traces ≥ 0.3–0.5 mm for a few hundred mA).

---

## 9. Verification
1. **DRC** with zero violations (or documented waivers).
2. **Length report** for the MEM group.
3. **3D view**: check connector, standoffs and component heights. Export a STEP if you want to check the fit against a Nexys Video model.
4. **Silkscreen:** pin 1 / A1 marks, rail names, test-point labels, board name + rev + date.
5. Re-run the **pinout diff** against the final XDC.
6. Second-person review of the layout.

---

## 10. Fabrication outputs and ordering
- Gerber X2 (or ODB++), NC drill, **pick-and-place**, **BOM**, assembly drawing, stack-up drawing.
- Specify **impedance control** + stack-up name, 1.6 mm, ENIG finish (flat pads suit BGA).
- **Have the fab assemble the BGA** (reflow + ideally X-ray). Hand-soldering a BGA is very hard to do reliably.
- Order 5 boards and assemble 2 at first.

---

## 11. Bring-up plan
1. Visual inspection, then **continuity check rail-to-GND** (no shorts) before connecting.
2. Plug into the Nexys Video **with no bitstream loaded** and measure `VADJ` (1.2 V) and `3P3V`.
3. Load a bitstream that sets `VADJ` = 3.3 V. Confirm the rail, and check current draw is sane (standby ≲ 0.5 mA per datasheet + other parts).
4. RTL reset sequence: RESET# low ≥ 200 ns → high → wait 150 µs.
5. **First transaction: read ID Register 0, Die 0.** Expected fields:
   - Manufacturer [3:0] = `0110b` (Winbond)
   - Column bits [7:4] = `1000b`, row bits [12:8] = `01100b`
6. Write CR0 for your clock (e.g. **4-clock latency @ 100 MHz**, keep CR0[3] = 1), read it back.
7. Memory test pattern (walking 1s, address-in-address) across **both dies**, never letting a burst cross `0x400000` (word address) or exceed **tCSM = 4 µs**.
8. Scope `CK` and one `DQ` for ringing. Tune series R / drive strength (CR0[14:12]).

---

## 12. Other "special" PCB considerations (quick list)
- **Signal integrity:** solid reference plane, matched lengths, series termination footprints, controlled impedance.
- **Power integrity:** decoupling close to balls, bulk cap per rail, soft-start.
- **Protection:** ESD/TVS on human-facing connectors; current limit/eFuse on input; reverse polarity on the Stage 2 battery/jack input.
- **Sequencing:** VCC = VCCQ together; RESET# handling for the VADJ boot; CS# high during power-up.
- **DFM/DFA:** fab's min trace/space/via, BGA land size, fiducials (3 on the panel/board for assembly), part orientation consistency.
- **Testability:** test points on every rail and key signals, a power-good LED, labeled headers.
- **Mechanical:** FMC outline + holes, stack height, connector keep-outs.
- **Thermal:** low here (≈60 mA max at 200 MHz), so no special handling.
- **EMI:** short clock routes, GND stitching around the edge, no clocks along the board edge.
- **Documentation:** rev letter on silkscreen, keep the pin map in sync with Vivado XDC, store the Altium project in git.

---

## 13. Stage 2 (handheld) extras to plan for later
- Power input: USB-C (CC resistors, TVS) and/or Li-ion battery → **charger IC + protection IC**, reverse-polarity protection on any battery connector.
- Regulators: 3.3 V I/O (memory + GF180 pads) + ASIC core rail (check the GF180 core voltage you're using).
- GF180 ASIC footprint/package, its decoupling, clock source (crystal/oscillator), JTAG/debug header.
- Same HyperRAM circuit and layout copied from this card.

---

### Learning links
- Altium — 4-layer stack-up design: https://resources.altium.com/p/4-layer-pcb-stackup
- Altium — 50 Ω traces on 4 layers: https://resources.altium.com/p/designing-4-layer-pcb-stackup-50-ohm-impedance

---

## Checkpoint log

### 2026-12-06: before starting Altium
**Done**
- Chose the 3.0 V part (W957A8MFYA5I). It shares its datasheet, ballout and package with the 1.8 V part.
- Read the Winbond datasheet, Nexys Video XDC, FMC trace-length sheet, schematic and the online reference manual.
- Assigned all 12 HyperRAM signals to Bank 15 FMC pins. Connector pins checked against the schematic. See `hyperram_fmc_pinmap.md` and `hyperram_fmc.xdc`.
- Corrected the carrier trace length assumption (78-84 mm, not 50-75 mm total).
- Wrote the VADJ power-up sequence (`SET_VADJ = 11` for 3.3 V) and the memory reset steps.
- Linked the repo, the XDC submodule and the datasheets folder to GitHub.

**Findings from the chip repo (`core-v-mcu-wafer-space`)**
- Core is 3.3 V and the I/O ring is 5.0 V in the current config.
- The flow already checks the pads at 3.3 V corners, so DVDD = 3.3 V looks plausible. Not confirmed.
- HyperBus is currently cut from the chip. The memory controller sits in the fast domain, which targets 50 MHz (confirmed with the lead).
- 40 bidirectional pads, 39 assigned, 1 spare. HyperRAM needs 12.

**Open items**
1. Can the `ocd_io` pads run at DVDD = 3.3 V? The check needs `make pdk` (about 60 GB, Docker). Not run yet. Look at `libs.ref/gf180mcu_ocd_io/lib/*.lib` after the build.
2. Pad reassignment (12 pads for HyperRAM) with the team.
3. Read-capture timing through the GF180 pads at 50 MHz (STA).

**Decisions for the PCB**
- Stage 1B (FMC card) is not affected by the pad voltage. Continue with Altium.
- Stage 2 (handheld): include a 12-signal level-shifter footprint with 0 ohm bypass options, so the pad-voltage answer decides what gets soldered, not whether the board is redrawn. Put the HyperRAM on its own 3.3 V rail.

**Next**
- Start the Altium project: schematic sheets, FMC connector (`ASP-134604-01`) and HyperRAM footprint (check against datasheet p.44).

### 2026-12-07: pad voltage (DVDD) check and FPGA speed target

**Findings**
- `gf180mcu_ocd_io` liberty corner files exist with **DVDD = VDD = 3.3 V** (`tt_025C_3v30`), plus slow `ss_125C_2v97` and fast `ff_n40C_3v63`. **Correction (same day):** the files in the cloned `gf180mcu_ocd_io` repo are header-only (about 108 lines, no cell timing tables). They show the corners are set up with both rails equal, but the pad delays and output edge times are not in that repo. The real tables should appear in the built PDK (`make pdk`, then `libs.ref/gf180mcu_ocd_io/lib/`). So "characterized at 3.3 V" is not yet confirmed.
- The pad library's datasheet tables are written for DVDD = 4.5 to 5.5 V. Output drive currents (4/8/12/16/24 mA) are specified "only @ DVDD 4.5-5.5V", so drive at 3.3 V is not guaranteed.
- Pad input levels are fixed voltages: VIL max 0.8 V, VIH min 2.0 V, VIH max DVDD + 0.3 V.
- Chip repo: the 5.0 V ring is stated in `flow/config.yaml`, `docs/reference/design.md` and `docs/explanation/decisions.md`. `decisions.md` explains why the domains are split but gives no reason for 5 V. The flow checks the pads at the core (3.3 V) corner, so 3.3 V matches what was checked.
- `flow/config.yaml` (lines 121-125): the chip flow maps its 3.3 V corner names onto the pad library's 3v30 / 3v63 / 2v97 files, so the pads are timed at the core supply, not the 5.0 V the ring is planned to use. The config says this is pessimistic on the output driver and left that way on purpose. With DVDD = 3.3 V the existing pad timing matches reality, and the pessimism goes away.
- Bidirectional pads in the chip are `gf180mcu_ocd_io__bi_24t` (24 mA drive cell, `flow/config.yaml` lines 397-400), so the strongest drive is already selected by cell choice.
- Existing breakout PCB (`docs/reference/pinout.md`) may expect 5 V on DVDD. Not checked.

**HyperRAM side (W957A8MFYA5I datasheet, 11.3.1 and Table 21)**
- VCC = VCCQ: 2.7 to 3.6 V. VIL max 0.3 x VCC. VIH min 0.7 x VCC. VOL max 0.2 V and VOH min VCCQ - 0.2 V (IOL/IOH = 100 uA).
- Minimum input slew rate at 3.0 V: 2.06 V/ns. Test load 15 pF.

**DC level check at 3.3 V (both rails 3.3 V)**
- Chip to RAM: pad drives about 3.3 V, RAM needs at least 2.31 V. OK.
- RAM to chip: RAM drives at least 3.1 V, pad needs at least 2.0 V. RAM low is 0.2 V max, pad needs 0.8 V max. OK.
- RAM output never exceeds VCCQ = 3.3 V, below the pad limit DVDD + 0.3 V. OK.

**Decisions**
- Plan for DVDD = 3.3 V on one rail for Stage 2 (provisional until the pad output edge time is checked) (chip core, pads, HyperRAM). No level shifters. Keep the 0 ohm bypass footprints only as a fallback.
- HyperRAM pads: the chip's bidirectional pad is already the 24 mA cell (`bi_24t`), so no extra action. Drive strength is set by cell choice, not a register.
- FPGA prototype (Stage 1B): design the board for 200 MHz, run it at 100 MHz first. Confirm the maximum clock in the AC table (distributors list 200 MHz for this part).

**Open items**
1. Pad output edge time at `ss_125C_2v97` with about 15 pF load must meet the RAM's 2.06 V/ns slew minimum. Not yet checked. The cell tables are not in the `gf180mcu_ocd_io` repo (header-only liberty files). Find them in a built PDK, or in the foundry `gf180mcu_fd_io` liberty files as a stand-in, which are a different cell design.
2. Write the DVDD = 3.3 V decision into the chip repo (`design.md`, `decisions.md`, `config.yaml` comments) and check what the breakout PCB supplies.
3. Verify series resistor values (R = Z0 - R_driver) with the IBIS model and simulation.
4. Pad reassignment (12 pads) and read-capture timing through the pads.
