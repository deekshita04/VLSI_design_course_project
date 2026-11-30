# ============================================================
# Boolean Board - Registered 4-bit CLA
# ============================================================

set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]


# ------------------------------------------------------------
# Operand A : SW0 - SW3
# ------------------------------------------------------------

set_property -dict {PACKAGE_PIN V2 IOSTANDARD LVCMOS33} [get_ports {A[0]}]
set_property -dict {PACKAGE_PIN U2 IOSTANDARD LVCMOS33} [get_ports {A[1]}]
set_property -dict {PACKAGE_PIN U1 IOSTANDARD LVCMOS33} [get_ports {A[2]}]
set_property -dict {PACKAGE_PIN T2 IOSTANDARD LVCMOS33} [get_ports {A[3]}]


# ------------------------------------------------------------
# Operand B : SW4 - SW7
# ------------------------------------------------------------

set_property -dict {PACKAGE_PIN T1 IOSTANDARD LVCMOS33} [get_ports {B[0]}]
set_property -dict {PACKAGE_PIN R2 IOSTANDARD LVCMOS33} [get_ports {B[1]}]
set_property -dict {PACKAGE_PIN R1 IOSTANDARD LVCMOS33} [get_ports {B[2]}]
set_property -dict {PACKAGE_PIN P2 IOSTANDARD LVCMOS33} [get_ports {B[3]}]


# ------------------------------------------------------------
# Carry input : SW8
# ------------------------------------------------------------

set_property -dict {PACKAGE_PIN P1 IOSTANDARD LVCMOS33} [get_ports cin]


# ------------------------------------------------------------
# 100 MHz onboard clock
# ------------------------------------------------------------

set_property -dict {PACKAGE_PIN F14 IOSTANDARD LVCMOS33} [get_ports clk]

create_clock -period 10.000 -name sys_clk [get_ports clk]


# ------------------------------------------------------------
# SUM outputs : LED0 - LED3
# ------------------------------------------------------------

set_property -dict {PACKAGE_PIN G1 IOSTANDARD LVCMOS33} [get_ports {sum[0]}]
set_property -dict {PACKAGE_PIN G2 IOSTANDARD LVCMOS33} [get_ports {sum[1]}]
set_property -dict {PACKAGE_PIN F1 IOSTANDARD LVCMOS33} [get_ports {sum[2]}]
set_property -dict {PACKAGE_PIN F2 IOSTANDARD LVCMOS33} [get_ports {sum[3]}]


# ------------------------------------------------------------
# Carry output : LED4
# ------------------------------------------------------------

set_property -dict {PACKAGE_PIN E1 IOSTANDARD LVCMOS33} [get_ports cout]