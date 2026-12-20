# AXI4-Lite Slave Verification Using SystemVerilog and UVM

A UVM 1.2-based, self-checking verification environment for a simple 32-bit AXI4-Lite register-bank slave. The project combines directed transaction stimulus, a byte-enable-aware reference scoreboard, SystemVerilog Assertions (SVA), and functional coverage.

> **Current baseline:** 20 directed write/read transaction pairs, 20 successful read-data scoreboard comparisons, zero scoreboard errors, and 100% reported functional coverage across the bins defined in this coverage model. These are results from the supplied EDA Playground run using Synopsys VCS; they are not a claim of complete AXI4-Lite protocol verification.

## 1. DUT Overview

The DUT is a small memory-mapped AXI4-Lite slave with:

- 32-bit address and data paths.
- 4-bit `WSTRB` for byte-lane write enables.
- 16 32-bit registers.
- AW, W, B, AR, and R channels using VALID/READY handshakes.
- OKAY responses for the implemented accesses.

This repository verifies an **AXI4-Lite** interface, not the full AXI4 protocol.

## 2. Verification Environment

The testbench is organized using UVM components:

```text
axi_sequence -> axi_sequencer -> axi_driver -> AXI4-Lite DUT
                                      |             |
                                      |         SVA assertions
                                      |
                               AXI interface
                                      |
                                  axi_monitor
                                  /         \
                         read analysis   write analysis
                              |                |
                              +----> axi_scoreboard

axi_coverage samples the interface independently.
```

### UVM components

| Component | Responsibility |
|---|---|
| `axi_transaction` | Sequence item containing address, write data, and strobe. |
| `axi_sequence` | Generates the current 20 directed transactions. |
| `axi_sequencer` | Routes sequence items to the driver. |
| `axi_driver` | Drives write transactions and readbacks on the virtual interface. |
| `axi_monitor` | Observes completed bus reads and writes and publishes analysis transactions. |
| `axi_scoreboard` | Maintains a live 16-register reference model and checks read data. |
| `axi_coverage` | Samples channel activity, address/strobe bins, cross coverage, and reset bins. |
| `axi_agent` | Groups sequencer, driver, and monitor. |
| `axi_env` | Instantiates and connects the agent, scoreboard, and coverage. |
| `axi_test` | Builds the environment and starts the directed sequence. |

The monitor sends completed writes and reads to the scoreboard through separate UVM analysis paths. The scoreboard applies each observed write's `WSTRB` byte enables to its expected register model and compares each subsequent read against the expected value.

## 3. Features Implemented

- UVM 1.2 sequence, sequencer, driver, monitor, agent, environment, and test.
- Virtual interface distribution using `uvm_config_db`.
- UVM TLM analysis communication from monitor to scoreboard.
- Live byte-lane-aware reference model for `WSTRB` updates.
- Read-after-write data-integrity checking.
- SVA checks for selected VALID/READY stability, response, reset, and sequencing conditions.
- Functional coverage for AW, W, B, AR, and R channels.
- AW-address/W-strobe cross coverage and reset coverage.
- Directed stimulus covering multiple register addresses, full and partial strobes, and selected data patterns.

## 4. Current Simulation Results

The following values are from the EDA Playground console output supplied for this project. Simulator reported in that run: **Synopsys VCS X-2025.06-SP1**, with **UVM 1.2**.

| Metric | Reported result |
|---|---:|
| Directed write/read transaction pairs | 20 |
| Scoreboard read-data comparisons | 20 |
| Scoreboard errors | 0 |
| UVM errors | 0 |
| UVM warnings | 0 |
| UVM fatals | 0 |
| AW channel coverage | 100.0% |
| W channel coverage | 100.0% |
| B channel coverage | 100.0% |
| AR channel coverage | 100.0% |
| R channel coverage | 100.0% |
| AW x W cross coverage | 100.0% |
| Reset coverage | 100.0% |
| Total reported functional coverage | 100.0% |

**How to interpret these numbers:** `20 checked` refers to 20 read-data comparisons performed by the scoreboard; each directed sequence item drives a write followed by a readback. The 100% figure is the coverage model's reported coverage over its currently defined bins. It does not mean every AXI4-Lite corner case or every legal timing combination has been tested.

The console output also included assertion-report summaries. Their attempt/match counts are not presented here as a simple number of assertions passed: assertion and cover-property reporting semantics differ, and the exact per-property report should be inspected before making a pass-rate claim. No explicit SVA `$error` failure was visible in the supplied console excerpt.

## 5. Functional Coverage Model

The coverage component defines covergroups for:

- AW handshake, address region, and word offset.
- W handshake, strobe categories, and data ranges.
- B handshake and response.
- AR handshake, address region, and word offset.
- R handshake, response, and data ranges.
- AW address region crossed with W strobe category.
- Reset assertion/deassertion and valid-signal behavior during reset.

**Address terminology:** the AW/AR word-offset coverpoints sample `address[3:2]`. These bits select a word position within a 16-byte address region. They are not the byte-alignment bits. For this 32-bit interface, actual word-alignment checking would examine `address[1:0]`.

## 6. Current Test Scope and Limitations

The present sequence is **directed**, not constrained-random. The driver sends AWVALID and WVALID together, performs one write followed by one readback, and does not currently implement a systematic randomized READY/backpressure strategy. The current baseline therefore does not establish coverage of:

- Independent/randomized AW and W channel launch timing.
- Sustained or randomized BREADY/RREADY backpressure.
- Multiple outstanding or overlapping transactions.
- Reset assertion in the middle of an active transaction.
- Broad constrained-random address/data/strobe combinations across multiple seeds.

These are planned extensions, not completed features. The existing baseline should remain reproducible before those enhancements are added.

## 7. Running the Test

The project was run on **EDA Playground with Synopsys VCS X-2025.06-SP1 and UVM 1.2** in the supplied run.

To reproduce it:

1. Create an EDA Playground SystemVerilog/UVM 1.2 workspace.
2. Add the repository's SystemVerilog source files.
3. Use `testbench.sv` as the top-level include file and ensure the DUT-side and UVM package include files are available to the compiler.
4. Select Synopsys VCS and enable UVM 1.2.
5. Run the simulation and inspect the console report and waveform output.

EDA Playground's exact compile-file setup can vary with the selected simulator. Use the include order in `design.sv`, `axi_pkg.sv`, and `testbench.sv` as the source of truth when configuring the playground.

## 8. Repository Structure

```text
axi4-lite-uvm-verification/
├── README.md
├── .gitignore
├── axi_if.sv
├── axi_slave.sv
├── axi_assertions.sv
├── axi_transaction.sv
├── axi_read_txn.sv
├── axi_write_txn.sv
├── axi_sequence.sv
├── axi_sequencer.sv
├── axi_driver.sv
├── axi_monitor.sv
├── axi_coverage.sv
├── axi_scoreboard.sv
├── axi_agent.sv
├── axi_env.sv
├── axi_test.sv
├── axi_pkg.sv
├── tb_top.sv
├── testbench.sv
└── design.sv
```

## 9. Next Development Milestones

1. Add configurable randomized delays on BREADY and RREADY to exercise response backpressure.
2. Randomize AW and W launch timing independently while preserving payload stability until handshake.
3. Add constrained-random addresses, data, and legal `WSTRB` patterns with reproducible seeds.
4. Add reset-during-traffic scenarios and define expected scoreboard reset behavior.
5. Expand coverage to include backpressure duration, channel ordering, and reset interruption scenarios.
6. Run multi-seed regressions and publish the actual per-seed summary and assertion results.

## 10. Tools

- SystemVerilog
- UVM 1.2
- Synopsys VCS X-2025.06-SP1 (reported simulator for the supplied run)
- EDA Playground

---

**Project status:** directed UVM baseline implemented; constrained-random and broader stress verification remain future work.