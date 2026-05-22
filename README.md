# FPGA Verilog Lab 🔌

A collection of digital logic circuits implemented in Verilog and synthesized on the **Basys 3 FPGA** (Artix-7) using **Xilinx Vivado**.

These are lab experiments from my ECE coursework at **IIT Bhubaneswar**, covering foundational digital design concepts — from basic sequential elements to finite state machines and clock design.

---

## 📁 Repository Structure
```
FPGA-Verilog-Lab/
├── Flip-Flops/                    # D, T, JK flip-flop implementations
├── Counters/                      # Synchronous and asynchronous counters
├── Registers/
│   └── Bidirectional_Shift_Register/   # Left/right shift register
├── FSM/                           # Finite State Machine designs (Mealy & Moore)
├── Combinational-Circuits/
│   └── serial_2_comp/             # Serial 2's complement circuit
└── Clock/
    └── clock_divider/             # Clock frequency divider
```

## 🛠️ Tools & Hardware

| Component | Details |
|---|---|
| FPGA Board | Digilent Basys 3 (Artix-7) |
| HDL | Verilog |
| IDE | Xilinx Vivado |
| Peripherals | 7-segment display, switches, LEDs |

---

## 📂 Module Descriptions

### Flip-Flops
Basic sequential storage elements — the building blocks of all synchronous digital design.

### Counters
Synchronous and asynchronous counter designs using flip-flop chains and clock enable logic.

### Registers — Bidirectional Shift Register
An N-bit shift register capable of shifting data left or right based on a control signal.

### FSM — Finite State Machines
Mealy and Moore machine implementations demonstrating state-based control logic.

### Combinational Circuits — Serial 2's Complement
A serial circuit that computes the 2's complement of a binary number bit-by-bit.

### Clock — Clock Divider
Divides the Basys 3's 100 MHz onboard clock down to lower frequencies for use in other modules.

---

## 🚀 How to Use

1. Clone the repository:
```bash
   git clone https://github.com/Saswat-Mallick/FPGA-Verilog-Lab.git
```
2. Open Xilinx Vivado and create a new project.
3. Add the `.v` source files and `.xdc` constraints file from the desired module folder.
4. Run Synthesis → Implementation → Generate Bitstream.
5. Program the Basys 3 via USB.

---

## 🔗 Related Projects

- [Digital Clock on FPGA](https://github.com/Saswat-Mallick/Digital-clock-dec-project) — Multi-mode digital clock (Clock, Alarm, Timer, Stopwatch) with multiplexed 7-segment display.
