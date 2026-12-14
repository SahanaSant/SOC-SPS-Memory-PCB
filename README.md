# SOC Memory PCB

Altium mezzanine board that carries a Winbond W957A8MFYA5I HyperRAM and plugs into the Nexys Video FMC connector. Part of the memory subsystem for the CORE-V-MCU GF180 chip.

## Status

**Done**
- [x] HyperRAM chosen (3.0 V part)
- [x] Chip pad voltage investigated (leaning 3.3 V)
- [x] FMC pin map and Nexys XDC
- [x] Altium schematic drawn
- [x] Daily logs started in `logs/`

**Next (in order)**
- [ ] Add microSD slot to schematic (10 kΩ pull-ups on CMD and DAT0 to DAT3, card detect)
- [ ] Schematic review
- [ ] Footprint checks (HyperRAM, `ASP-134604-01`)
- [ ] Export schematic PDF
- [ ] Sim 1: series resistor sweep on `hr_cs#`, `hr_ck`, `hr_rwds`, `hr_dq1`
- [ ] Sim 2: power decoupling on `VADJ_3V3` (C1 to C3)
- [ ] Sim 3: CS# pull-up during power ramp
- [ ] Stack-up and 50 Ω impedance
- [ ] PCB layout
- [ ] Sim 4: 3D check (height vs `ASP-134604-01` and Nexys)
- [ ] Sim 5: IBIS signal integrity (needs HyperRAM IBIS model)
- [ ] Sim 6: power integrity (decoupling check in layout)
- [ ] Decide boot storage (QSPI flash and SD card)
- [ ] Testbench with Winbond Verilog model

Details for the sims are in `logs/2026-12-12.md`.

## Files
- `context.md`: project background
- `pcb_design_steps.md`: step-by-step design guide
- `hyperram_fmc_pinmap.md`, `hyperram_fmc.xdc`: FMC pin map and constraints
- `logs/`: one note per day
- `reference/rtl-references.md`: open-source HyperRAM, QSPI flash and SD card repos, with licences
- `reference/digilent-xdc`: Digilent constraint files (submodule)

## Where to start on RTL
- HyperRAM: [embelon/wb_hyperram](https://github.com/embelon/wb_hyperram)
- Board with the same RAM: [picolemon/hyperram](https://github.com/picolemon/hyperram)
- Booting from flash on GF180: [gregdavill/gf180mcu-tricycle](https://github.com/gregdavill/gf180mcu-tricycle)
- SD card: check the chip's own SD block first ([ZipCPU/sdspi](https://github.com/ZipCPU/sdspi) is GPL v3)
