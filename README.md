# 🏢 FPGA-Based 5-Floor Intelligent Elevator Controller

[![Verilog HDL](https://img.shields.io/badge/Language-Verilog_HDL-blue.svg)](https://en.wikipedia.org/wiki/Verilog)
[![Xilinx Vivado](https://img.shields.io/badge/Tools-Xilinx_Vivado_2024.1+-red.svg)](https://www.xilinx.com/products/design-tools/vivado.html)
[![Target Platform](https://img.shields.io/badge/Platform-FPGA-orange.svg)](https://www.xilinx.com)
[![Design Style](https://img.shields.io/badge/Architecture-RTL_Synchronous_FSM-green.svg)](#system-architecture)
[![License](https://img.shields.io/badge/License-MIT-brightgreen.svg)](LICENSE)

An intelligent, synchronous **5-Floor Elevator Controller** designed and implemented in **Verilog HDL** for FPGA deployment using **Xilinx Vivado**. The controller features bidirectional travel logic, internal and external request processing, dynamic priority scheduling (SCAN/Elevator algorithm), button debouncing/edge-detection, an emergency stop mechanism with state preservation, and real-time floor status tracking.

---

## 📑 Table of Contents
- [Project Overview](#-project-overview)
- [Key Features](#-key-features)
- [System Architecture](#-system-architecture)
  - [Top-Level Block Diagram](#top-level-block-diagram)
  - [Module Hierarchy](#module-hierarchy)
- [Finite State Machine (FSM) Design](#-finite-state-machine-fsm-design)
- [Priority Scheduling Algorithm](#-priority-scheduling-algorithm)
- [I/O Port Specifications](#-io-port-specifications)
- [Detailed Module Breakdown](#-detailed-module-breakdown)
- [Simulation & Verification](#-simulation--verification)
- [Repository Structure](#-repository-structure)
- [Getting Started with Vivado](#-getting-started-with-vivado)
- [Future Enhancements](#-future-enhancements)
- [License](#-license)

---

## 🌟 Project Overview

Modern elevator controllers require deterministic, fail-safe, and low-latency scheduling to handle concurrent user requests efficiently. This project models and implements a fully hardware-accelerated 5-floor (Floors 0 to 4) elevator management system suitable for deployment on AMD Xilinx FPGAs (e.g., Basys 3, Nexys A7, Spartan-7, or Artix-7 series).

The architecture separates concerns into specialized hardware units:
1. **Input Conditioning Unit**: Dual-stage flip-flop synchronization and Moore-type single-pulse edge detection for human push-button inputs.
2. **Request Registration Unit**: Latches concurrent internal car requests and external hall call requests into a unified request bitmask, with automatic request clearing upon floor arrival.
3. **Directional Priority Scheduler**: Evaluates current direction, current position, and pending requests to determine the optimal next target floor using the elevator SCAN algorithm.
4. **Control Unit (FSM)**: Master state machine directing movement (`UP`, `DOWN`), door operation (`OPEN_DOOR`), resting (`IDLE`), and emergency override (`STOP`).
5. **Position & Timing Units**: Tracks real-time floor position and enforces calibrated time delays for travel transit and door intervals.

---

## ✨ Key Features

- **5-Floor Service Range**: Full support for floors `0` (Ground) through `4`.
- **Dual Request Inputs**: Distinct external hall call inputs (`i_reg_ext[4:0]`) and internal car destination buttons (`i_reg_inter[4:0]`).
- **Asynchronous Input Conditioning**: 2-stage D Flip-Flop metastabilty filtering + 1-clock-cycle pulse generation (`Level_to_pulse`) on every button press.
- **Directional SCAN Scheduling**: Prioritizes calls along the current trajectory before reversing direction, maximizing transport efficiency and minimizing passenger wait times.
- **Fail-Safe Emergency Stop**: Dedicated `i_stop` input halts the elevator, immediately disabling motor and door signals, saving the current state, and resuming normal operation once released.
- **Automated Service Clearing**: Active floor request bits are automatically cleared from the request register once the door opens at the destination floor.
- **Synchronous Reset & Clean RTL**: Clean, fully synthesizable Verilog HDL following standard synchronous register-transfer level (RTL) design principles.

---

## 🏛 System Architecture

### Top-Level Block Diagram

```mermaid
graph TD
    subgraph Inputs ["Inputs (Human Interface)"]
        EXT["External Hall Calls (i_reg_ext[4:0])"]
        INT["Internal Car Requests (i_reg_inter[4:0])"]
        STP["Emergency Stop (i_stop)"]
        CLK["50 MHz Clock (i_clk)"]
        RST["Active-Low Reset (i_rst_n)"]
    end

    subgraph Conditioning ["Input Conditioning & Debouncing"]
        LTP_EXT["Level_to_pulse (External)"]
        LTP_INT["Level_to_pulse (Internal)"]
        LTP_STP["Level_to_pulse (Stop)"]
    end

    subgraph Memory ["Request Memory & Priority Scheduling"]
        REQ_REG["Request Register (req_reg)\nLatches & Clears Requests"]
        PRIO_CTRL["Priority Controller (priority_ctrl)\nSCAN Scheduling Logic"]
    end

    subgraph Control ["Master FSM & Status Tracking"]
        CTRL_UNIT["Control Unit (control_unit)\n6-State Master FSM"]
        FLOOR_STS["Floor Status (floor_status)\nCurrent Floor Tracker"]
        TIME_UNIT["Timing Unit (timing_unit)\nDoor & Transit Timers"]
    end

    subgraph Outputs ["System Outputs (Actuators & Display)"]
        OUT_FLR["o_current_floor[2:0]"]
        OUT_UP["o_up (Motor UP)"]
        OUT_DN["o_down (Motor DOWN)"]
        OUT_DR["o_door (Door Open)"]
    end

    EXT --> LTP_EXT
    INT --> LTP_INT
    STP --> LTP_STP

    LTP_EXT --> REQ_REG
    LTP_INT --> REQ_REG
    
    REQ_REG -->|combined_req| PRIO_CTRL
    FLOOR_STS -->|current_floor| PRIO_CTRL
    FLOOR_STS -->|current_floor| CTRL_UNIT
    FLOOR_STS -->|serviced_floor| REQ_REG

    PRIO_CTRL -->|o_next_floor, next_direction| CTRL_UNIT
    CTRL_UNIT -->|o_idle| PRIO_CTRL

    LTP_STP -->|i_stop_pulse| CTRL_UNIT
    TIME_UNIT -->|o_door_close| CTRL_UNIT
    TIME_UNIT -->|floor_reached| FLOOR_STS

    CTRL_UNIT -->|o_up| OUT_UP
    CTRL_UNIT -->|o_down| OUT_DN
    CTRL_UNIT -->|o_door / o_open_door| OUT_DR
    CTRL_UNIT -->|o_up, o_down, o_door| TIME_UNIT
    CTRL_UNIT -->|o_door| REQ_REG
    FLOOR_STS --> OUT_FLR
```

### Module Hierarchy

```
elovator_design (Top Module)
 ├── Level_to_pulse (ltp0 - External Requests)
 │    ├── Dff (Synchronizer Stage 1)
 │    ├── Dff (Synchronizer Stage 2)
 │    └── Edge_detector (Moore FSM Pulse Generator)
 ├── Level_to_pulse (ltp1 - Internal Requests)
 │    ├── Dff
 │    ├── Dff
 │    └── Edge_detector
 ├── Level_to_pulse (ltp2 - Emergency Stop)
 │    ├── Dff
 │    ├── Dff
 │    └── Edge_detector
 ├── req_reg (Request Register & Auto-Clear)
 ├── priority_ctrl (Priority Subsystem)
 │    ├── priority_unit (SCAN Directional Next-Floor Selector)
 │    ├── priority_reg (Floor & Order Register)
 │    └── jk_ff (Idle Tracking Flip-Flop)
 ├── control_unit (Master Elevator FSM)
 ├── floor_status (Floor Counter & Tracker)
 └── timing_unit (Transit & Door Open Timing Generator)
```

---

## 🔄 Finite State Machine (FSM) Design

The elevator's operation is governed by a robust 6-state Moore/Mealy hybrid FSM inside [`control_unit.v`](Elovator_ctrl.srcs/sources_1/new/control_unit.v).

<p align="center">
  <img src="controller_flowchart.png" alt="Elevator Controller Flowchart" width="80%">
</p>

```mermaid
stateDiagram-v2
    [*] --> idle: i_rst_n = 0
    
    idle --> move: (Greater | Less) & ~i_stop
    idle --> idle: ~Greater & ~Less & ~i_stop
    idle --> stop: i_stop
    
    move --> up: ~Equal & i_direction & ~i_stop
    move --> down: ~Equal & ~i_direction & ~i_stop
    move --> idle: Equal & ~i_stop
    move --> stop: i_stop
    
    up --> open_door: Equal & ~i_stop
    up --> up: ~Equal & ~i_stop
    up --> stop: i_stop
    
    down --> open_door: Equal & ~i_stop
    down --> down: ~Equal & ~i_stop
    down --> stop: i_stop
    
    open_door --> move: o_door_close & ~i_stop
    open_door --> open_door: ~o_door_close & ~i_stop
    open_door --> stop: i_stop
    
    stop --> idle: Release Stop (if saved in idle)
    stop --> move: Release Stop (if saved in move)
    stop --> up: Release Stop (if saved in up)
    stop --> down: Release Stop (if saved in down)
    stop --> open_door: Release Stop (if saved in open_door)
```

### State Descriptions

| State | State Code | Description | Active Outputs |
| :--- | :---: | :--- | :--- |
| **`idle`** | `3'b000` (`0`) | Elevator is stationary with no pending calls. | `o_idle = 1` |
| **`move`** | `3'b001` (`1`) | Evaluates comparator flags ($G, L, E$) and branches to directional motion. | None |
| **`up`** | `3'b010` (`2`) | Elevator is moving upwards towards a target floor. | `o_up = 1` |
| **`down`** | `3'b011` (`3`) | Elevator is moving downwards towards a target floor. | `o_down = 1` |
| **`open_door`**| `3'b100` (`4`) | Elevator has reached destination; doors open for passenger entry/exit. | `o_open_door = 1` |
| **`stop`** | `3'b101` (`5`) | Emergency halt active; freezes actuators and stores current state. | All outputs = `0` |

---

## 🎯 Priority Scheduling Algorithm

The system employs an optimized directional priority resolving scheme located in [`priority_unit.v`](Elovator_ctrl.srcs/sources_1/new/priority_unit.v):

1. **Idle / First-Order Mode**:
   - When the elevator is stationary (`idle` or `idle_flag`), requests are evaluated via a 5-to-3 priority encoder.
   - The initial direction (`next_direction`) is set to `1` (UP) if `next_floor > current_floor`, or `0` (DOWN) if `next_floor < current_floor`.

2. **Moving UP (`i_direction = 1`)**:
   - The controller services all requests **above or at** the current floor first in ascending order.
   - Once all upward requests are satisfied, it reverses direction to service pending lower-floor calls.

3. **Moving DOWN (`i_direction = 0`)**:
   - The controller services all requests **below or at** the current floor first in descending order.
   - Once all downward requests are satisfied, it reverses direction to service pending upper-floor calls.

4. **Auto Request Clearance**:
   - As the elevator arrives at `servied_floor` and asserts `o_door`, the corresponding bit in the request register is automatically masked to zero:
     $$\text{Q\_next}[\text{servied\_floor}] = 0$$

---

## 🔌 I/O Port Specifications

### Top Module: `elovator_design`

| Port Name | Direction | Bit Width | Description |
| :--- | :---: | :---: | :--- |
| `i_clk` | Input | 1 | Master 50 MHz system clock |
| `i_rst_n` | Input | 1 | Asynchronous active-low system reset |
| `i_stop` | Input | 1 | Emergency stop button (active high) |
| `i_reg_ext` | Input | 5 | External floor call buttons `[Floor4, Floor3, Floor2, Floor1, Floor0]` |
| `i_reg_inter` | Input | 5 | Internal car destination buttons `[Floor4, Floor3, Floor2, Floor1, Floor0]` |
| `o_current_floor` | Output | 3 | Current floor position index (`3'd0` to `3'd4`) |
| `o_up` | Output | 1 | Motor UP drive signal (active high) |
| `o_down` | Output | 1 | Motor DOWN drive signal (active high) |
| `o_door` | Output | 1 | Door open actuator signal (active high) |

---

## 📦 Detailed Module Breakdown

| Module File | Role & Implementation Details |
| :--- | :--- |
| [`elovator_design.v`](Elovator_ctrl.srcs/sources_1/new/elovator_design.v) | **Top-Level Module**: Connects synchronizers, request registers, priority controller, FSM, floor tracking, and timing circuits. |
| [`control_unit.v`](Elovator_ctrl.srcs/sources_1/new/control_unit.v) | **Master Controller**: Implements comparator ($G, L, E$), 6-state FSM, state saving for emergency stop, and output decoding. |
| [`priority_ctrl.v`](Elovator_ctrl.srcs/sources_1/new/priority_ctrl.v) | **Priority Subsystem Wrapper**: Combines `priority_unit`, `priority_reg`, and `jk_ff` for directional request routing. |
| [`priority_unit.v`](Elovator_ctrl.srcs/sources_1/new/priority_unit.v) | **SCAN Algorithm Core**: Combinational priority encoder and directional lookup table for selecting the next optimal floor. |
| [`priority_reg.v`](Elovator_ctrl.srcs/sources_1/new/priority_reg.v) | **Target Floor Latch**: Registers target floor and manages `first_order_flag` on system clock. |
| [`req_reg.v`](Elovator_ctrl.srcs/sources_1/new/req_reg.v) | **Request Bitmask Register**: OR-combines internal and external requests and clears serviced floor bits upon door opening. |
| [`floor_status.v`](Elovator_ctrl.srcs/sources_1/new/floor_status.v) | **Floor Tracker**: Synchronous up/down counter tracking current floor (`0` to `4`) based on motor direction and `i_floor_reached`. |
| [`timing_unit.v`](Elovator_ctrl.srcs/sources_1/new/timer_unit.v) | **Time & Pulse Generator**: Generates calibrated pulses for floor transition delays (`o_floor_reached`) and door hold duration (`o_door_close`). |
| [`Level_to_pulse.v`](Elovator_ctrl.srcs/sources_1/new/Level_to_pulse.v) | **Input Conditioner**: Multi-bit wrapper creating clean single-cycle pulses from asynchronous button presses. |
| [`Edge_detector.v`](Elovator_ctrl.srcs/sources_1/new/Edge_detector.v) | **Edge Detector**: 3-state Moore FSM generating an exact 1-clock-cycle pulse on the rising edge of the input. |
| [`Dff.v`](Elovator_ctrl.srcs/sources_1/new/Dff.v) | **D Flip-Flop Register**: Parameterized multi-bit D-FF for CDC synchronization and metastabilty mitigation. |
| [`jk_ff.v`](Elovator_ctrl.srcs/sources_1/new/jk_ff.v) | **JK Flip-Flop**: Used in priority logic to maintain and toggle the elevator's idle state flag. |

---

## 🧪 Simulation & Verification

The repository includes dedicated simulation testbenches under `Elovator_ctrl.srcs/sim_1/new/`:

### 1. Full System Testbench ([`elvator_tb.v`](Elovator_ctrl.srcs/sim_1/new/elvator_tb.v))
- Verifies comprehensive multi-floor journeys, simultaneous requests, and door operations.
- **Test Scenarios**:
  - Reset initialization to Floor 0.
  - External call to Floor 1 (`i_reg_ext = 5'b00010`).
  - Concurrent internal call to Floor 3 and Floor 0 (`i_reg_inter = 5'b01001`).
  - Emergency stop assertion during motion (`i_stop = 1`) and subsequent recovery.
  - Simultaneous multi-floor calls at Floors 1 and 2 while traveling.

### 2. Priority Unit Testbench ([`priority_unit_tb.v`](Elovator_ctrl.srcs/sim_1/new/priority_unit_tb.v))
- Verifies directional priority decisions across different current floor positions and request combinations for both UP and DOWN movement directions.

### 3. Edge Detector Testbench ([`level_to_edge_tb.v`](Elovator_ctrl.srcs/sim_1/new/level_to_edge_tb.v))
- Validates that sustained button presses are cleanly transformed into exactly 1-clock-cycle pulses without spurious re-triggering.

---

## 📂 Repository Structure

```
.
├── Elovator_ctrl.srcs/
│   ├── sources_1/new/              # RTL Verilog Source Files
│   │   ├── Dff.v                   # Parameterized D Flip-Flop
│   │   ├── Edge_detector.v         # Rising-edge pulse generator FSM
│   │   ├── Level_to_pulse.v        # Input synchronizer & pulse generator
│   │   ├── control_unit.v          # Master 6-state FSM controller
│   │   ├── elovator_design.v       # Top-level integration module
│   │   ├── floor_status.v          # Floor position tracking counter
│   │   ├── jk_ff.v                 # JK Flip-Flop module
│   │   ├── priority_ctrl.v         # Priority controller wrapper
│   │   ├── priority_reg.v          # Priority target floor register
│   │   ├── priority_unit.v         # SCAN priority algorithm logic
│   │   ├── req_reg.v               # Request storage & clearing register
│   │   └── timer_unit.v            # Timing delay & pulse generator
│   └── sim_1/new/                  # Verilog Simulation Testbenches
│       ├── elvator_tb.v            # Full elevator system testbench
│       ├── level_to_edge_tb.v      # Pulse conditioning testbench
│       └── priority_unit_tb.v      # Priority logic testbench
├── Elovator_ctrl.xpr               # Vivado Project File
├── main_schematic.pdf              # RTL Synthesized Schematic Diagram
├── schematic.pdf                   # Elaborated Gate-Level Schematic
├── schematic_vf.pdf                # Visual Block Diagram Reference
└── README.md                       # Comprehensive Project Documentation
```

---

## 🚀 Getting Started with Vivado

### Prerequisites
- **AMD Xilinx Vivado ML Standard / Enterprise** (Version 2020.1 or later recommended, created with Vivado 2024.1).
- Compatible FPGA Development Board (e.g., Basys 3, Nexys A7, Arty A7, Zybo).

### Steps to Run

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/<your-username>/Elevator-Controller-.git
   cd Elevator-Controller-
   ```

2. **Open the Project in Vivado**:
   - Launch Vivado.
   - Click **Open Project** and browse to `Elovator_ctrl.xpr`.

3. **Run Behavioral Simulation**:
   - In the *Flow Navigator*, click **Run Simulation** $\rightarrow$ **Run Behavioral Simulation**.
   - Select `elvator_tb` as the top simulation module.
   - Run the simulation for `1000ns` (or full run) to observe floor transitions, motor signals (`o_up`, `o_down`), and door timing (`o_door`).

4. **Run Synthesis & Implementation**:
   - Click **Run Synthesis** to check for syntax and RTL synthesizability.
   - Click **Run Implementation** to map the design to your target FPGA device.
   - Generate the **RTL Schematic** under *Open Synthesized Design* $\rightarrow$ *Schematic*.

5. **FPGA Bitstream Generation (Optional)**:
   - Add your board-specific `.xdc` constraint file (mapping `i_clk`, `i_rst_n`, `i_stop`, `i_reg_ext`, `i_reg_inter`, `o_current_floor`, `o_up`, `o_down`, `o_door` to onboard LEDs, switches, and push buttons).
   - Click **Generate Bitstream** and program your device using the **Hardware Manager**.

---

## 💡 Future Enhancements

- [ ] **7-Segment Display Driver**: Add BCD / 7-segment display decoder to visualize the current floor and directional arrows on FPGA 7-segment displays.
- [ ] **Door Obstacle Sensor**: Add infrared/optical sensor simulation to reopen doors if blocked.
- [ ] **Overload Alarm**: Add weight load cell interface / alarm indicator when maximum capacity is exceeded.
- [ ] **Multi-Car Group Dispatcher**: Extend scheduling logic to coordinate two or more elevator cars in a high-rise configuration.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE) - open for educational, academic, and personal use.
