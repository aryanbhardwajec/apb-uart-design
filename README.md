# APB UART Design (Verilog)

## Overview
This project implements a UART peripheral with an APB (Advanced Peripheral Bus) interface using Verilog.

## Features
- APB protocol compliant interface
- UART Transmitter (TX)
- UART Receiver (RX)
- Baud rate generator
- Testbench verification

## Architecture
![Block Diagram](docs/uart_block.png)

## Simulation Result
![Waveform](docs/uart_waveform.png)

## Tools Used
- Icarus Verilog (iverilog)
- GTKWave
- Yosys (for synthesis visualization)

## How to Run
1. Compile:
   iverilog -o sim.vvp rtl/apb_slave_if.v rtl/apb_uart_top.v rtl/baud_gen.v rtl/uart_rx.v rtl/uart_tx.v tb/apb_uart_tb.v

2. Run:
   vvp sim.vvp

3. View waveform:
   Open dump.vcd in GTKWave