## QSPI flash and microSD on Nexys Video FMC (Bank 16). Requires VADJ = 3.3 V. Set VADJ before using these pins.
## Port names are examples. Match them to your top level.

set_property -dict { PACKAGE_PIN B17 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { qspi_clk }];     # FMC LA17_P_CC
set_property -dict { PACKAGE_PIN A18 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { qspi_cs_n }];    # FMC LA19_P
set_property -dict { PACKAGE_PIN F19 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { qspi_io[0] }];   # FMC LA20_P
set_property -dict { PACKAGE_PIN E19 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { qspi_io[1] }];   # FMC LA21_P
set_property -dict { PACKAGE_PIN E21 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { qspi_io[2] }];   # FMC LA22_P
set_property -dict { PACKAGE_PIN B21 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { qspi_io[3] }];   # FMC LA23_P

set_property -dict { PACKAGE_PIN D17 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { sd_clk }];       # FMC LA18_P_CC
set_property -dict { PACKAGE_PIN B15 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { sd_cmd }];       # FMC LA24_P
set_property -dict { PACKAGE_PIN F16 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { sd_dat[0] }];    # FMC LA25_P
set_property -dict { PACKAGE_PIN F18 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { sd_dat[1] }];    # FMC LA26_P
set_property -dict { PACKAGE_PIN B20 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { sd_dat[2] }];    # FMC LA27_P
set_property -dict { PACKAGE_PIN C13 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { sd_dat[3] }];    # FMC LA28_P
set_property -dict { PACKAGE_PIN C14 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8 } [get_ports { sd_cd }];        # FMC LA29_P
