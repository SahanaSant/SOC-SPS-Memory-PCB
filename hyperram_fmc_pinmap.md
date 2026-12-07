# HyperRAM on Nexys Video FMC: pin map (Bank 15)

Sources: `Nexys-Video-Master.xdc`, `nexys_video_fmc_trace_lengths.xls`, Nexys Video schematic (FMC connector J10).
Connector pins marked * were not found as text in the schematic PDF and come from the VITA 57.1 LPC pinout. Check them on the schematic.

## Assignment (single-ended, P pins only; N pins left unused)

| HyperRAM signal | FMC net | FPGA pin | FMC conn. pin | Carrier length (mm) | Extra mezz length to equalize (mm) |
|---|---|---|---|---|---|
| CK | LA03_P | N18 | G9* | 80.632 | 0.77 |
| CS# | LA04_P | N20 | H10 | 80.229 | 1.18 |
| RESET# | LA05_P | M21 | D11 | 80.814 | not critical |
| RWDS | LA12_P (SRCC) | L19 | G15 | 78.899 | 2.51 |
| DQ0 | LA06_P | N22 | C10* | 81.355 | 0.05 |
| DQ1 | LA07_P | M13 | H13 | 79.639 | 1.77 |
| DQ2 | LA08_P | M15 | G12 | 78.665 | 2.74 |
| DQ3 | LA10_P | K21 | C14 | 81.355 | 0.05 |
| DQ4 | LA11_P | L14 | H16 | 81.404 | 0.00 |
| DQ5 | LA13_P | K17 | D17 | 79.854 | 1.55 |
| DQ6 | LA15_P | L16 | H19 | 78.400 | 3.00 |
| DQ7 | LA14_P | J22 | C18 | 78.361 | 3.04 |

- All signals are in Bank 15, so they share one `VADJ` voltage and one clock region.
- Total path = carrier length + mezzanine length. Tune the mezzanine traces so every DQ/RWDS/CK total equals the longest (DQ4: 81.404 mm + your mezzanine run).
- RWDS is on a clock-capable pin (SRCC) so the FPGA can use it as the read strobe.
- Optional `CK#` (if you ever use differential clock): LA03_N, FPGA N19.

## Things this changed in the earlier plan
1. **Carrier traces are already 78-84 mm.** The "50-75 mm total" target in `pcb_design_steps.md` is wrong for this setup. Keep the mezzanine run short, but the total will be about 90-110 mm. That is fine at 25-50 MHz. Re-check at 100 MHz or more.
2. **The XDC defaults to `LVCMOS12`** on all FMC pins (the 1.2 V boot value). For 3.3 V memory, use `LVCMOS33` and set `VADJ` to 3.3 V first. See `hyperram_fmc.xdc`.
3. **Signal count:** HyperRAM needs 12 signals with single-ended clock (CK, CS#, RESET#, RWDS, DQ[7:0]), 13 with CK#. Earlier I said 11.
4. **`VADJ` control** is on Bank 13: `set_vadj[0]` AA13, `set_vadj[1]` AB17, `vadj_en` V14, all LVCMOS25. The code that selects 3.3 V is not in the files I have. Check it in the Nexys Video Reference Manual.

## Still missing
The real **Nexys Video Reference Manual** is not in `Datasheets/`. The 19 MB PDF there is the Xilinx MIG guide (UG586).
