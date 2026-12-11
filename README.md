# FIFO Design and Verification Using SystemVerilog and UVM

**Author:** Preetkumar Kayasth  
**Project:** FIFO (First In First Out)  
**Design Language:** SystemVerilog  
**Verification Methodology:** Universal Verification Methodology (UVM)  
**Simulation Tool:** ModelSim

---

## 1. Project Overview

This project implements and verifies a synchronous FIFO (First In First Out) memory architecture using SystemVerilog and UVM.

A FIFO is a storage structure in which the first data written into the memory is the first data read out. It follows the FIFO data-handling principle and is commonly used in digital systems for temporary data storage, buffering, and communication between different hardware blocks.

The project consists of:
- RTL implementation of a parameterized FIFO.
- SystemVerilog interface for communication between the DUT and verification components.
- UVM-based verification environment.
- Transaction-level stimulus generation.
- Driver and monitor components.
- Scoreboard for checking FIFO data integrity.

The objective is to develop a structured RTL design and verify its read and write operations through a UVM-based testbench.

---

## 2. FIFO Design Specifications

The FIFO design is implemented as a parameterized SystemVerilog module.

| Parameter / Signal | Description |
|---|---|
| WIDTH | Data width (default: 32 bits) |
| DEPTH | FIFO storage depth (default: 16 entries) |
| clk | Clock input |
| reset | Synchronous active-high reset |
| cs | Chip select |
| wr_en | Write enable |
| rd_en | Read enable |
| data_in | Input data |
| data_out | Output data |
| empty | FIFO empty indicator |
| full | FIFO full indicator |

### Default Configuration

- Data Width: 32 bits
- FIFO Depth: 16 entries
- Total Storage Capacity: 512 bits

### FIFO Status Signals

**EMPTY:** Asserted when the FIFO contains no valid entries.

**FULL:** Asserted when the FIFO has reached its maximum storage capacity.

### Write Operation

A write operation is accepted when:
- Chip select (`cs`) is asserted.
- Write enable (`wr_en`) is asserted.
- FIFO is not full.

The input data is stored at the current write pointer location.

### Read Operation

A read operation is accepted when:
- Chip select (`cs`) is asserted.
- Read enable (`rd_en`) is asserted.
- FIFO is not empty.

The data at the current read pointer location is transferred to the output.

### Pointer and Counter Management

The design uses:
- Write pointer to track the next write location.
- Read pointer to track the next read location.
- Occupancy counter to track the number of stored entries.

Both pointers wrap around when they reach the final FIFO location.

The occupancy counter is incremented for write-only operations and decremented for read-only operations. When both operations are accepted together, the occupancy remains unchanged.

---

## 3. RTL Architecture

The FIFO RTL is implemented in:

`fifo.sv`

The main design features include:

- Parameterized data width and FIFO depth.
- Memory array for data storage.
- Independent read and write pointers.
- FIFO full and empty detection.
- Synchronous reset.
- Circular pointer management.
- Simultaneous read and write handling.

The RTL uses SystemVerilog constructs such as:
- `logic`
- `always_ff`
- `localparam`
- `assign`
- Parameterized module declarations.

---

## 4. UVM Verification Architecture

The project uses a modular UVM verification architecture.

The verification environment contains the following components:

### 4.1 Sequence Item

**File:** `fifo_seq_item.sv`

Defines the transaction-level signals required for FIFO operations.

It includes:
- Chip select
- Write enable
- Read enable
- Input data
- Output data
- Full status
- Empty status

The control signals and input data are randomized to generate different FIFO transactions.

A constraint ensures that read and write enables remain inactive when chip select is low.

### 4.2 Sequence

**File:** `fifo_sequence.sv`

Generates FIFO transactions and sends them to the sequencer.

The sequence creates 50 randomized transactions using the sequence item.

### 4.3 Sequencer

**File:** `fifo_sequencer.sv`

Controls the flow of sequence items from the sequence to the driver.

It acts as an intermediary between stimulus generation and signal-level driving.

### 4.4 Driver

**File:** `fifo_driver.sv`

Receives transactions from the sequencer and drives the corresponding signals onto the DUT interface.

It drives:
- Chip select
- Write enable
- Read enable
- Input data

The driver uses a virtual interface and clocking block for signal synchronization.

### 4.5 Monitor

**File:** `fifo_monitor.sv`

Observes the FIFO interface signals and collects transaction information.

It samples:
- Control signals
- Input data
- Output data
- FIFO full status
- FIFO empty status

The collected transactions are broadcast through a UVM analysis port to the scoreboard.

### 4.6 Agent

**File:** `fifo_agent.sv`

Groups the driver, sequencer, and monitor into a single reusable verification component.

The monitor is created independently, while the driver and sequencer are created when the agent is active.

### 4.7 Environment

**File:** `fifo_env.sv`

Instantiates and connects the FIFO agent and scoreboard.

The monitor's analysis port is connected to the scoreboard's analysis export.

### 4.8 Scoreboard

**File:** `fifo_scoreboard.sv`

The scoreboard checks FIFO data integrity using an expected-data queue.

Its main responsibilities are:

- Maintain the expected FIFO data.
- Push accepted write data into the expected queue.
- Pop expected data during valid read operations.
- Compare expected data against actual DUT output.
- Report read mismatches.
- Maintain write, read, and error counters.

At the end of simulation, the scoreboard reports transaction statistics and indicates whether data checking passed or failed.

### 4.9 Test

**File:** `fifo_test.sv`

Creates the UVM environment and starts the FIFO sequence.

The test raises an objection during execution and drops it after the sequence completes and the additional simulation delay expires.

---

## 5. SystemVerilog Interface

**File:** `FIFO_INTF.sv`

The interface provides communication between the DUT and UVM verification components.

It includes:

- FIFO control signals.
- Input and output data signals.
- Full and empty status signals.
- Driver clocking block.
- Output monitor clocking block.
- Driver and monitor modports.

Clocking blocks help synchronize signal driving and sampling with the clock.

---

## 6. Testbench Architecture

**File:** `fifo_tb.sv`

The top-level testbench connects the RTL design with the UVM verification environment.

Its responsibilities include:

1. Generate the clock.
2. Generate the reset sequence.
3. Instantiate the FIFO interface.
4. Instantiate the FIFO DUT.
5. Connect DUT signals to the interface.
6. Configure the virtual interfaces using `uvm_config_db`.
7. Start the UVM test using `run_test()`.

The testbench launches the `FIFO_test` class.

---

## 7. Project File Structure

```text
FIFO/
│
├── fifo.sv
│
├── FIFO_INTF.sv
│
├── fifo_pkg.sv
│
├── fifo_seq_item.sv
├── fifo_sequence.sv
├── fifo_sequencer.sv
│
├── fifo_driver.sv
├── fifo_monitor.sv
│
├── fifo_agent.sv
├── fifo_env.sv
├── fifo_scoreboard.sv
│
├── fifo_test.sv
├── fifo_tb.sv
│
└── fifo_uvm.sv
```

---

## 8. Verification Flow

The overall UVM verification flow is:

1. The top-level testbench initializes the clock and reset.
2. The UVM test creates the verification environment.
3. The environment instantiates the FIFO agent and scoreboard.
4. The sequence generates randomized FIFO transactions.
5. The sequencer forwards transactions to the driver.
6. The driver applies stimulus to the DUT.
7. The FIFO processes the read and write operations.
8. The monitor observes the interface signals.
9. The scoreboard checks the output data against the expected data.
10. The scoreboard reports the final verification statistics.

---

## 9. Tools and Technologies

| Tool / Technology | Purpose |
|---|---|
| SystemVerilog | RTL design and testbench development |
| UVM | Modular verification methodology |
| ModelSim | HDL simulation |
| Git | Version control |
| GitHub | Source code hosting and project portfolio |

---

## 10. Learning Outcomes

This project provides practical experience with:

- Synchronous FIFO design.
- Parameterized RTL development.
- Read and write pointer management.
- FIFO status generation.
- SystemVerilog interfaces and clocking blocks.
- UVM component architecture.
- Transaction-level stimulus generation.
- Virtual interface configuration.
- Analysis ports and analysis exports.
- Scoreboard-based data checking.
- UVM simulation flow.

---

## 11. Future Improvements

Potential enhancements for this project include:

- Add directed test cases for FIFO boundary conditions.
- Verify FIFO full and empty transitions.
- Verify simultaneous read and write operations.
- Add functional coverage.
- Add assertions for FIFO protocol checking.
- Improve randomized stimulus constraints.
- Add more detailed verification reports.
- Extend testing to additional FIFO configurations.

---

## 12. Author

**Preetkumar Kayasth**

This project is part of my learning and practical development in RTL Design and Functional Verification using SystemVerilog and UVM.

**GitHub Repository:** FIFO Design and Verification

---

