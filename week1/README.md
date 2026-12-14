# Week 1: Asynchronous FIFO with Clock-Domain Crossing

## 1. Project Overview

The objective is to design and verify an asynchronous FIFO using Verilog HDL.

An asynchronous FIFO is used to transfer data between two independent clock domains.

## 2. Design Specifications

| Parameter | Value |
|---|---|
| Data Width | 8 bits |
| FIFO Depth | 8 |
| Address Width | 3 bits |
| Pointer Width | 4 bits |
| Write Clock | Independent |
| Read Clock | Independent |
| Reset | Active-low asynchronous |

## 3. Design Features

- Parameterized FIFO architecture.
- Independent read and write clock domains.
- Binary read and write pointers.
- Binary-to-Gray code conversion.
- Two-stage synchronizers.
- Full and empty detection.
- FIFO memory management.

## 4. Project Files

- rtl/async_fifo.v: FIFO RTL implementation.
- testbench/async_fifo_tb.v: Testbench.
- simulation/: Simulation logs.
- waveforms/: GTKWave waveform files.

## 5. Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Ubuntu Linux
- Git and GitHub

## 6. Verification Plan

1. Reset verification.
2. FIFO write operation.
3. FIFO full detection.
4. FIFO read operation.
5. FIFO empty detection.
6. Data integrity verification.

## 7. Learning Outcomes

- Understanding asynchronous FIFO architecture.
- Understanding Gray-code pointers.
- Learning clock-domain crossing.
- Implementing synchronizer circuits.
- Developing a self-checking testbench.

## 8. Author

Abishek Kumaran M

Altrion Winter Cohort  
VLSI Track - Advanced
