## HyperRAM on Nexys Video FMC (Bank 15). Requires VADJ = 3.3 V. Set VADJ before using these pins.
## Port names are examples. Match them to your top level.

set_property -dict { PACKAGE_PIN N18 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_ck }];      # FMC LA03_P
set_property -dict { PACKAGE_PIN N20 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_cs_n }];    # FMC LA04_P
set_property -dict { PACKAGE_PIN M21 IOSTANDARD LVCMOS33 SLEW SLOW DRIVE 8 } [get_ports { hr_reset_n }]; # FMC LA05_P
set_property -dict { PACKAGE_PIN L19 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_rwds }];    # FMC LA12_P (SRCC)
set_property -dict { PACKAGE_PIN N22 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_dq[0] }];   # FMC LA06_P
set_property -dict { PACKAGE_PIN M13 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_dq[1] }];   # FMC LA07_P
set_property -dict { PACKAGE_PIN M15 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_dq[2] }];   # FMC LA08_P
set_property -dict { PACKAGE_PIN K21 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_dq[3] }];   # FMC LA10_P
set_property -dict { PACKAGE_PIN L14 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_dq[4] }];   # FMC LA11_P
set_property -dict { PACKAGE_PIN K17 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_dq[5] }];   # FMC LA13_P
set_property -dict { PACKAGE_PIN L16 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_dq[6] }];   # FMC LA15_P
set_property -dict { PACKAGE_PIN J22 IOSTANDARD LVCMOS33 SLEW FAST DRIVE 8 } [get_ports { hr_dq[7] }];   # FMC LA14_P
