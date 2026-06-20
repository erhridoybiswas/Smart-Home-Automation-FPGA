# Smart Home Automation Controller on FPGA

![Vivado](https://img.shields.io/badge/Vivado-2022.2-blue)
![Language](https://img.shields.io/badge/Verilog-SystemVerilog-green)
![License](https://img.shields.io/badge/License-MIT-yellow)
![Platform](https://img.shields.io/badge/FPGA-Basys3%20%7C%20Simulation-orange)

A multi-sensor smart home automation controller implemented in Verilog for FPGA. It processes motion, light, temperature, and door sensors to control lights, fans, AC, and alarms with manual override and energy-saving capabilities. Designed as a VLSI course project with complete simulation, synthesis, and an interactive web dashboard.

## Problem Statement
Modern homes require intelligent control to save energy, enhance security, and provide convenience. This project demonstrates a hardware-based automation controller that makes real‑time decisions without a microprocessor, showcasing FPGA parallel processing and deterministic response.

## VLSI Concepts Used
- **Finite State Machines (FSM)** – operating modes (Normal, Alarm, Save)
- **Combinational & Sequential Logic** – priority encoder, timer counters
- **Clock/Reset management**
- **Testbench & Waveform Verification**
- **FPGA Synthesis & Implementation**

## Architecture
Sensors → [FSM + Priority Logic] → Appliance Outputs
↑ Manual Override
↑ Energy-save Timer

Detailed block diagram in `images/architecture.png`.

## Control Logic
| Condition | Output | Priority |
|-----------|--------|----------|
| Manual override | Respect manual setting | Highest |
| Security mode & door open | Alarm ON | High |
| Motion + low light | Light ON | Medium |
| Temperature high | Fan & AC ON | Medium |
| No motion for T cycles (energy save) | All OFF (unless manual) | Lowest |

See `docs/` for full control table.

## Tools Used
- **Xilinx Vivado** – synthesis, simulation, implementation
- **ModelSim / EDA Playground** – alternative simulation
- **Verilog/SystemVerilog**
- **Chart.js** – web dashboard
- **Git** – version control

## Folder Structure
├── rtl/ # Controller RTL
├── tb/ # Testbench
├── constraints/ # FPGA pin constraints (XDC)
├── simulation/ # Wave scripts, logs
├── waveforms/ # Screenshots
├── reports/ # Synthesis reports
├── images/ # Diagrams
├── docs/ # Project report (PDF)
├── web-dashboard/ # Interactive HTML simulator
└── README.md


## How to Simulate
1. Open the RTL and testbench in your simulator (Vivado, ModelSim, or EDA Playground).
2. Run the testbench; it self‑checks all scenarios.
3. Observe the waveform: light, fan, AC, alarm, and energy-save status changes.
4. Console should print `ALL TESTS PASSED`.

## Sample Waveform
![Waveform](waveforms/normal_operation.png)

## Screenshots
- RTL code, testbench, simulation waveforms, synthesis report, web dashboard.

## Web Dashboard
Open `web-dashboard/index.html` in a browser to interact with the same controller logic visually. Toggle sensors, see LED outputs, and watch a real‑time motion chart.

## Future Improvements
- Add UART interface for remote monitoring
- Integrate real PIR/temperature sensors
- Implement PID control for temperature
- Extend to multi‑room coordination

## Learning Outcomes
- Hands‑on FPGA design flow from RTL to bitstream
- Priority‑based control logic design
- FSM implementation and verification
- Testbench automation
- Documentation and GitHub portfolio building

---
**Author**: HRIDOY BISWAS | **Course**: VLSI Design Project