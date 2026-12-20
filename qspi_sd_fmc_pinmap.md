# QSPI flash and microSD on Nexys Video FMC: pin map (Bank 16)

Sources: `Nexys-Video-Master.xdc`, Nexys Video schematic (FMC connector J10).
All pins are P pins of the LA pairs (N pins unused), in Bank 16. Banks 15 and 16 both take VCCO from `VADJ`, so set `VADJ` to 3.3 V first (see `hyperram_fmc_pinmap.md`).
HyperRAM uses Bank 15 only, so there is no overlap.
Diagram: `logs/images/nexys_fmc_pinout_qspi_sd.png`.

## QSPI flash (W25Q128JVSIM)

| Signal | FMC net | FPGA pin | FMC conn. pin |
|---|---|---|---|
| qspi_clk | LA17_P_CC | B17 | D20 |
| qspi_cs# | LA19_P | A18 | H22 |
| qspi_io0 | LA20_P | F19 | G21 |
| qspi_io1 | LA21_P | E19 | H25 |
| qspi_io2 | LA22_P | E21 | G24 |
| qspi_io3 | LA23_P | B21 | D23 |

## microSD (DM3AT-SF-PEJM5)

| Signal | FMC net | FPGA pin | FMC conn. pin |
|---|---|---|---|
| sd_clk | LA18_P_CC | D17 | C22 |
| sd_cmd | LA24_P | B15 | H28 |
| sd_dat0 | LA25_P | F16 | G27 |
| sd_dat1 | LA26_P | F18 | D26 |
| sd_dat2 | LA27_P | B20 | C26 |
| sd_dat3 | LA28_P | C13 | H31 |
| sd_cd | LA29_P | C14 | G30 |

## Notes
- Both clocks are on clock-capable pins (LA17_P_CC and LA18_P_CC).
- Carrier trace lengths for these pins are in `Datasheets/nexys_video_fmc_trace_lengths.xls`. Length matching is not critical at flash and SD speeds, so it was not checked.
- Pins were picked by hand from unused LA pairs. Check them against the schematic once the PCB nets are named.
- These FMC pins only connect the Nexys FPGA to the memory board. The GF180 chip pads are a separate mapping.
