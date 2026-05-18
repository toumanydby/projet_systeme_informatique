set_property CLOCK_DEDICATED_ROUTE FALSE [get_nets CLK]

set_property -dict {PACKAGE_PIN R2 IOSTANDARD LVCMOS33} [get_ports CLK]

set_property -dict {PACKAGE_PIN T1 IOSTANDARD LVCMOS33} [get_ports RST]

set_property -dict {PACKAGE_PIN V14 IOSTANDARD LVCMOS33} [get_ports R1[7]]

set_property -dict {PACKAGE_PIN U14 IOSTANDARD LVCMOS33} [get_ports R1[6]]

set_property -dict {PACKAGE_PIN U15 IOSTANDARD LVCMOS33} [get_ports R1[5]]

set_property -dict {PACKAGE_PIN W18 IOSTANDARD LVCMOS33} [get_ports R1[4]]

set_property -dict {PACKAGE_PIN V19 IOSTANDARD LVCMOS33} [get_ports R1[3]]

set_property -dict {PACKAGE_PIN U19 IOSTANDARD LVCMOS33} [get_ports R1[2]]

set_property -dict {PACKAGE_PIN E19 IOSTANDARD LVCMOS33} [get_ports R1[1]]

set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports R1[0]]

set_property BITSTREAM.General.UnconstrainedPins Allow [current_design]


