# ECE 3300L FPGA Labs (Verilog, Nexys A7-100T)

Eight digital design labs from ECE 3300L at Cal Poly Pomona (Summer 2026), written in Verilog, verified in simulation with testbenches (Labs 2-8), and run on a Digilent Nexys A7-100T (Artix-7) FPGA board using Xilinx Vivado.

Completed as Group V. I wrote the Verilog for every lab and recorded the demo videos.

## Labs

| Lab | Design | Key modules | Demo |
|---|---|---|---|
| [1](lab1-switch-led) | Switch-to-LED interface: maps the board's slide switches directly to its LEDs | switch_led | No demo video |
| [2](lab2-decoder-4x16) | 4-to-16 decoder, written two ways (gate-level and behavioral) and checked against each other in a testbench | decoder4x16_gate, decoder4x16_behav | [Demo video](https://livecsupomona-my.sharepoint.com/:v:/g/personal/rcbernabe_cpp_edu/IQBqxFbrWkf6Ro3H10_HUi19AdZrDLknkejBSzDs6mo1L8o?e=qga25u&nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJTdHJlYW1XZWJBcHAiLCJyZWZlcnJhbE1vZGUiOiJtaXMiLCJyZWZlcnJhbFZpZXciOiJwb3N0cm9sbC1jb3B5bGluayIsInJlZmVycmFsUGxheWJhY2tTZXNzaW9uSWQiOiJjNzgwOWI2My0wZDJhLTQ2MjQtOTA0MC03MjQ1MzcxYzA4ODQifX0%3D) |
| [3](lab3-mux-16x1) | 16-to-1 multiplexer built hierarchically from 2-to-1 muxes, with debounced push-button toggles for the select lines | mux16x1, mux2x1, debounce, toggle_switch | [Demo video](https://youtube.com/shorts/NOkQmuL_6sc) |
| [4](lab4-seven-segment-driver) | Seven-segment display driver for the board's 8-digit display | seg7_driver | [Demo video](https://youtube.com/shorts/XfLvqDs5p-c) |
| [5](lab5-bcd-up-down-counter) | Multi-digit BCD up/down counter shown on a time-multiplexed 7-segment display | bcd_up_down_counter, bcd_digit_counter, clock_divider, mux32x1, seg7_scan | [Demo video](https://youtu.be/I44C0LMaDQY) |
| [6](lab6-alu) | 4-bit ALU (add/subtract, 8-bit result) fed by BCD counters, with a control decoder and 7-segment output | alu, control_decoder, bcd_counter, seg7_scan | [Demo video](https://youtube.com/shorts/wELWZ7be7Ns) |
| [7](lab7-barrel-shifter) | 16-bit barrel shifter: logical shift or rotate, left or right, by 0-15 bits set with debounced buttons; result shown in hex | barrel_shifter16, debounce_toggle, shamt_counter, seg7_scan8 | [Demo video](https://youtube.com/shorts/x0zagdlczr4) |
| [8](lab8-pwm-rgb-led) | PWM RGB LED controller: an FSM loads switch values into period and per-color duty registers, with a two-flip-flop synchronizer between the 1 kHz and 20 kHz clock domains | pwm_core, load_fsm, debounce_onepulse, rgb_led_driver | [Demo video](https://youtube.com/shorts/uqIn91xQeeI?feature=share) |

## What's in each folder

- **.v**: Verilog design sources (the top-level module is top_*.v where there is one)
- ***_tb.v / tb_*.v**: simulation testbenches
- **.xdc**: Nexys A7-100T pin constraints

## Running a lab

1. Create a new Vivado project targeting **xc7a100tcsg324-1** (Nexys A7-100T).
2. Add the lab's .v files as design sources, its testbench as a simulation source, and its .xdc as a constraint.
3. Run behavioral simulation on the testbench, then synthesize, implement, generate the bitstream and program the board.

## Skills

Verilog HDL, combinational and sequential logic, finite state machines, clock division, button debouncing, clock domain crossing, PWM, time-multiplexed displays, testbench verification, Xilinx Vivado, Artix-7 FPGA.
