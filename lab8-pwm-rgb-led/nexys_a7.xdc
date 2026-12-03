## nexys_a7.xdc - Lab 8 RGB PWM Controller
## Pins taken from Digilent's Nexys-A7-100T-Master.xdc (also valid for the
## Nexys A7-50T and the Nexys 4 DDR - identical pinout).

## ---------------- Clock ----------------
set_property -dict { PACKAGE_PIN E3  IOSTANDARD LVCMOS33 } [get_ports { clk100mhz }];
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports { clk100mhz }];

## ---------------- Reset ----------------
## btnc_n is ACTIVE LOW, so it maps to CPU_RESETN - the red button above the
## power switch, NOT the center D-pad button.
## BTNC (N17) is active HIGH: wiring btnc_n there would hold the whole design in
## reset whenever the button is NOT pressed. If your instructor insists on BTNC,
## use pin N17 and change top_lab8 to "wire rst_n = ~btnc_n;".
set_property -dict { PACKAGE_PIN C12 IOSTANDARD LVCMOS33 } [get_ports { btnc_n }];

## ---------------- LOAD button (BTNR, right of the D-pad) ----------------
set_property -dict { PACKAGE_PIN M17 IOSTANDARD LVCMOS33 } [get_ports { btnr }];

## ---------------- Switches SW0..SW7 ----------------
set_property -dict { PACKAGE_PIN J15 IOSTANDARD LVCMOS33 } [get_ports { sw[0] }];
set_property -dict { PACKAGE_PIN L16 IOSTANDARD LVCMOS33 } [get_ports { sw[1] }];
set_property -dict { PACKAGE_PIN M13 IOSTANDARD LVCMOS33 } [get_ports { sw[2] }];
set_property -dict { PACKAGE_PIN R15 IOSTANDARD LVCMOS33 } [get_ports { sw[3] }];
set_property -dict { PACKAGE_PIN R17 IOSTANDARD LVCMOS33 } [get_ports { sw[4] }];
set_property -dict { PACKAGE_PIN T18 IOSTANDARD LVCMOS33 } [get_ports { sw[5] }];
set_property -dict { PACKAGE_PIN U18 IOSTANDARD LVCMOS33 } [get_ports { sw[6] }];
set_property -dict { PACKAGE_PIN R13 IOSTANDARD LVCMOS33 } [get_ports { sw[7] }];

## ---------------- Slot LEDs LD0..LD3 ----------------
set_property -dict { PACKAGE_PIN H17 IOSTANDARD LVCMOS33 } [get_ports { led[0] }];
set_property -dict { PACKAGE_PIN K15 IOSTANDARD LVCMOS33 } [get_ports { led[1] }];
set_property -dict { PACKAGE_PIN J13 IOSTANDARD LVCMOS33 } [get_ports { led[2] }];
set_property -dict { PACKAGE_PIN N14 IOSTANDARD LVCMOS33 } [get_ports { led[3] }];

## ---------------- Tri-color LED LD16 ----------------
## Per the Nexys A7 reference manual these are driven through transistors and
## light up when the pin is driven HIGH -> keep ACTIVE_LOW = 0 in top_lab8.
set_property -dict { PACKAGE_PIN N15 IOSTANDARD LVCMOS33 } [get_ports { rgb_r }];  ;# led16_r
set_property -dict { PACKAGE_PIN M16 IOSTANDARD LVCMOS33 } [get_ports { rgb_g }];  ;# led16_g
set_property -dict { PACKAGE_PIN R12 IOSTANDARD LVCMOS33 } [get_ports { rgb_b }];  ;# led16_b

## If you would rather use the second RGB LED (LD17):
##   rgb_r -> N16,  rgb_g -> R11,  rgb_b -> G14

## ---------------- Configuration ----------------
set_property CFGBVS VCCO        [current_design];
set_property CONFIG_VOLTAGE 3.3 [current_design];

## ---------------- Timing notes ----------------
## clk_1k and clk_pwm are toggled by fabric flip-flops, not by an MMCM, so
## Vivado will not derive them automatically and will report the logic they
## clock as unconstrained. That is harmless at 1 kHz / 20 kHz. If you want the
## warnings gone (and a cleaner report), declare them:
# create_generated_clock -name clk_1k  -source [get_pins u_div/c1_reg[0]/C] -divide_by 100000 [get_pins u_div/clk_1k_reg/Q]
# create_generated_clock -name clk_pwm -source [get_pins u_div/c2_reg[0]/C] -divide_by 5000   [get_pins u_div/clk_pwm_reg/Q]
## (pin names depend on synthesis; check them in the synthesized design first)
