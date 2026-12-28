# AXI4-Lite-Slave-RAM-Controller

## Overview

This project implements an **AXI4-Lite Slave RAM Controller** using Verilog HDL. The design provides an interface between an AXI4-Lite master and an internal synchronous RAM for memory read and write operations.

The controller uses finite state machines (FSMs) to manage read and write transactions and implements VALID-READY handshaking across all five AXI4-Lite channels.

## Design Specifications

| Parameter | Value |
|---|---|
| Protocol | AXI4-Lite |
| Interface | Slave |
| Data Width | 32 bits |
| Address Width | 10 bits |
| RAM Depth | 1024 locations |
| RAM Capacity | 4 KB |
| Memory Type | Synchronous RAM |
| HDL | Verilog |

## AXI4-Lite Interface

The controller implements all five AXI4-Lite channels:

| Channel | Description |
|---|---|
| AW (Write Address) | Receives the write address from the master. |
| W (Write Data) | Receives the data to be written into RAM. |
| B (Write Response) | Sends the write transaction response to the master. |
| AR (Read Address) | Receives the read address from the master. |
| R (Read Data) | Returns the requested data and read response to the master. |

The controller uses VALID-READY handshaking to coordinate data and address transfers between the master and slave.

## Architecture

The design consists of two main modules:

### 1. RAM Module (`ram_design.v`)

- Implements a 1024 × 32-bit synchronous RAM.
- Supports memory read and write operations.
- Uses a 10-bit address to select one of 1024 memory locations.
- Uses a clocked process for synchronous memory access.

### 2. AXI4-Lite Controller (`axi_top_ram.v`)

- Implements the five AXI4-Lite channels.
- Uses separate finite state machines for read and write control.
- Handles address acceptance and data transfers.
- Generates write and read responses.
- Interfaces with the internal synchronous RAM.

```mermaid
flowchart TB
    M["<b>AXI Master</b><br/>(External device like Processor)<br/>[Initiates read and write requests]"]
    C["<b>AXI4-Lite Slave Controller</b><br/>[Receives requests and controls RAM access]"]
    R["<b>1024 × 32 RAM</b><br/>[Stores and retrieves data]"]

    M -->|AXI requests| C
    C -->|AXI responses| M
    C <--> R

    classDef master fill:#1f2430,stroke:#4a5578,color:#ffffff
    classDef ctrl fill:#1f2b23,stroke:#4a7058,color:#ffffff
    classDef ram fill:#1a1917,stroke:#555555,color:#ffffff
    class M master
    class C ctrl
    class R ram
```

## Verification

A Verilog testbench (`tb_axi_lite_ram.v`) was developed to verify the controller's read and write operations.

The testbench performs the following operations:

1. Generates a 100 MHz clock.
2. Applies an active-low reset.
3. Initiates AXI4-Lite write transactions.
4. Reads back the stored data through AXI4-Lite read transactions.
5. Compares the received data with the expected values.
6. Generates a VCD waveform file for simulation analysis.

### Test Cases

| Test Case | Address | Write Data | Expected Read Data |
|---|---|---|---|
| 1 | `10'h004` | `32'h12345678` | `32'h12345678` |
| 2 | `10'h008` | `32'hA5A5A5A5` | `32'hA5A5A5A5` |
| 3 | `10'h00C` | `32'hCAFEBABE` | `32'hCAFEBABE` |
| 4 | `10'h010` | `32'h55AA55AA` | `32'h55AA55AA` |

All four full-word write and read test cases were successfully verified in simulation.

## Simulation and Waveform Analysis

The design was simulated using a Verilog simulator, and the generated VCD file was inspected using GTKWave.

The waveforms were used to verify:

- AXI address and data handshakes.
- Write response generation.
- Read address acceptance.
- Read data and response generation.
- Correct data retrieval from RAM.

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code

## Project Structure

```text
AXI4-Lite-Slave-RAM-Controller/
│
├── ram_design.v
├── axi_top_ram.v
├── tb_axi_lite_ram.v
├── dump.vcd
└── README.md
```

## Future Improvements

- Implement byte-level write operations using WSTRB.
- Improve handling of simultaneous read and write requests.
- Extend verification with additional corner cases.
- Verify address boundary conditions and response handling.

## Author

**Anubhab Hazra**

M.Tech – VLSI & Embedded Systems  
Indian Institute of Technology Patna
