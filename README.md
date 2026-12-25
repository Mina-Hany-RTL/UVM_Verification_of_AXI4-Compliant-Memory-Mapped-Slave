# AXI4-Compliant Memory-Mapped Slave — UVM Verification

## Introduction & Project Overview

This project provides a complete **Universal Verification Methodology (UVM)** verification environment for an **AMBA AXI4-compliant memory-mapped slave** integrated with an internal synchronous memory block. It demonstrates coverage-driven verification (CDV) across both **block-level** and **system-level** testbenches with reusable verification IP (VIP).

### Design Under Test (DUT)

- **`axi4` (`rtl/axi4.v`):** An AXI4 slave interface implementing the five independent AXI4 channels — Write Address (`AW`), Write Data (`W`), Write Response (`B`), Read Address (`AR`), and Read Data (`R`) — using two-way `VALID`/`READY` handshaking. It performs byte-to-word address translation (`addr >> 2`), 32-bit alignment checks, 4 KB boundary and memory range compliance checks, and generates `OKAY` or `SLVERR` responses.
- **`axi4_memory` (`rtl/axi_memory.v`):** A 4 KB (`1024 × 32-bit`) word-addressable synchronous single-port RAM controlled via `mem_en`, `mem_we`, `mem_addr`, `mem_wdata`, and `mem_rdata`.

### Verification Approach & Scope

- **Block-Level Verification (`mem_test`):** Verifies `axi4_memory` standalone using `mem_agent` configured in **`UVM_ACTIVE`** mode with constrained-random read/write stimulus, a golden memory scoreboard, and functional coverage.
- **System-Level Verification (`axi4_test`, `axi4_delay_test`):** Verifies the full `axi4` slave and integrated memory using an active AXI4 master agent (`axi4_agent`) paired with the same `mem_agent` reused in **`UVM_PASSIVE`** mode to independently monitor and check internal memory transactions.
- **Transaction Scope:** Targets non-burst (single-beat) AXI4 read and write operations (`AWLEN`/`ARLEN = 0`, `AWSIZE`/`ARSIZE = 2` → 4 bytes/beat on a 32-bit data bus and 16-bit byte address bus), exercising valid aligned accesses, unaligned addresses, out-of-range error handling, asynchronous reset behavior, protocol assertions (SVA), and UVM Factory Type Overrides.

---

## UVM Verification Architecture

### System-Level Environment (`axi4_env`)

```mermaid
flowchart LR
    Test["axi4_test / axi4_delay_test"] --> Seq["axi4_reset_seq\naxi4_no_burst_seq"]
    subgraph Env["axi4_env"]
        subgraph AxiAgt["axi4_agent (UVM_ACTIVE)"]
            Sqr["axi4_sqr"] --> Drv["axi4_driver\n(overridden by axi4_delay_driver)"]
            AxiMon["axi4_monitor"]
        end
        subgraph MemAgt["mem_agent (UVM_PASSIVE)"]
            MemMon["mem_monitor"]
        end
        AxiScb["axi4_scoreboard"]
        AxiCov["axi4_coverage"]
        MemScb["mem_scoreboard"]
        MemCov["mem_coverage"]

        AxiMon --> AxiScb
        AxiMon --> AxiCov
        MemMon --> MemScb
        MemMon --> MemCov
    end

    Seq --> Sqr
    Drv --> AxiIf["axi4_if + SVA"]
    AxiIf --> AxiMon
    AxiIf <--> DUT["axi4 (RTL)\n+ axi4_memory (4 KB RAM)"]
    DUT --> MemIf["axi4_mem_if"]
    MemIf --> MemMon
```

### Block-Level Environment (`mem_env`)

The same reusable `mem_agent` is instantiated in **`UVM_ACTIVE`** mode (`mem_sqr` + `mem_driver` + `mem_monitor`) to drive and verify `axi4_memory` standalone via `mem_reset_seq` and `mem_main_seq`.

---

## Key Verification Features

- **Reusable Active/Passive Memory Agent (`tb/agents/mem_agent/`)**
  - Instantiated as `UVM_ACTIVE` in block-level `mem_env` and `UVM_PASSIVE` (monitor only) in system-level `axi4_env`.
  - Updated `mem_agent::build_phase` to explicitly read `uvm_config_db#(uvm_active_passive_enum)::get(this, "", "is_active", is_active)` for proper passive-mode behavior under QuestaSim's UVM-1.1d.
- **Factory Type Override (`axi4_delay_test`)**
  - Calls `axi4_driver::type_id::set_type_override(axi4_delay_driver::get_type())` before `super.build_phase(phase)`.
  - `axi4_delay_driver` extends `axi4_driver` and injects random 1–5 clock idle cycles between transfers without modifying the sequences.
- **SystemVerilog Assertions (`tb/interfaces/axi4_if.sv`)**
  - Asynchronous reset check (`assert_async_reset`).
  - Write data handshake stability assertion (`A_W_STABLE`) and stall cover property (`cp_w_stall`).
  - Valid response encoding (`A_BRESP_VALID_CODE`, `A_RRESP_VALID_CODE`) and `BVALID` deassertion (`A_B_HANDSHAKE_DONE`).
- **Functional Coverage & Golden Reference Scoreboards**
  - Separate AXI4 (`axi4_scoreboard`, `axi4_coverage`) and Memory (`mem_scoreboard`, `mem_coverage`) checkers and covergroups covering boundaries, alignment, invalid out-of-range addresses, `OKAY`/`SLVERR` responses, and data extremes.
- **RTL Fixes Included in `rtl/axi4.v`**
  - 4 KB boundary check updated to use `write_burst_cnt` / `read_burst_cnt`.
  - 32-bit word-alignment check added (`addr[1:0] == 2'b00`).
  - Added `R_WAIT_MEM` state in the read FSM to account for synchronous RAM read latency.

---

## Repository Structure

```text
Verification_AXI4_MemorySlave/
├── rtl/
│   ├── axi4.v                      # AXI4-compliant slave FSM & address checking
│   └── axi_memory.v                # 4 KB synchronous single-port RAM (1024 x 32-bit)
├── tb/
│   ├── interfaces/
│   │   ├── axi4_if.sv              # AXI4 interface, clocking blocks & SVA
│   │   └── axi4_memory_if.sv       # Internal memory interface
│   ├── agents/
│   │   ├── mem_agent/              # Reusable Active/Passive Memory UVM agent & pkg
│   │   │   ├── mem_pkg.sv
│   │   │   ├── mem_seq_item.sv
│   │   │   ├── mem_config.sv
│   │   │   ├── mem_sqr.sv
│   │   │   ├── mem_driver.sv
│   │   │   ├── mem_monitor.sv
│   │   │   ├── mem_agent.sv
│   │   │   ├── mem_scoreboard.sv
│   │   │   └── mem_coverage.sv
│   │   └── axi4_agent/             # Active AXI4 Master UVM agent & delay override
│   │       ├── axi4_seq_item.sv
│   │       ├── axi4_config_item.sv
│   │       ├── axi4_sqr.sv
│   │       ├── axi4_driver.sv
│   │       ├── axi4_delay_driver.sv
│   │       ├── axi4_monitor.sv
│   │       └── axi4_agent.sv
│   ├── block_level/                # Standalone axi4_memory UVM testbench
│   │   ├── mem_tb_pkg.sv
│   │   ├── env/mem_env.sv
│   │   ├── seqs/
│   │   │   ├── mem_reset_seq.sv
│   │   │   └── mem_main_seq.sv
│   │   ├── tests/mem_test.sv
│   │   └── top/mem_tb_top.sv
│   └── system_level/               # Full AXI4 slave + memory UVM testbench
│       ├── axi4_slave_pkg.sv
│       ├── env/
│       │   ├── axi4_env.sv
│       │   ├── axi4_scoreboard.sv
│       │   └── axi4_coverage.sv
│       ├── seqs/
│       │   ├── axi4_reset_seq.sv
│       │   └── axi4_no_burst_seq.sv
│       ├── tests/
│       │   ├── axi4_test.sv
│       │   └── axi4_delay_test.sv
│       └── top/axi4_tb_top.sv
├── sim/
│   ├── block_level/
│   │   ├── files.f
│   │   └── run_mem.do
│   └── system_level/
│       ├── files.f
│       ├── run_axi4.do
│       └── run_axi4_delay.do
├── .gitignore
└── README.md
```

---

## How to Run Simulations (QuestaSim)

Run each script from inside its respective `sim/` directory.

### Block-Level Memory Test (`mem_test`)

```bash
cd sim/block_level
# CLI batch mode
vsim -c -do "do run_mem.do; quit -f"
# GUI mode with waveforms
vsim -do "do run_mem.do"
```

### System-Level Base Test (`axi4_test`)

```bash
cd sim/system_level
# CLI batch mode
vsim -c -do "do run_axi4.do; quit -f"
# GUI mode with waveforms
vsim -do "do run_axi4.do"
```

### System-Level Factory Override Test (`axi4_delay_test`)

```bash
cd sim/system_level
# CLI batch mode
vsim -c -do "do run_axi4_delay.do; quit -f"
# GUI mode with waveforms
vsim -do "do run_axi4_delay.do"
```

Each script saves a `.ucdb` coverage database and generates a detailed `*_coverage_report.txt` inside its simulation directory.

---

## Verified Simulation Results (QuestaSim 2021.1 / UVM-1.1d)

| Target | Test | `axi_agt.drv` | `mem_agt` Mode | AXI4 Scoreboard | Memory Scoreboard | `UVM_ERROR` / `UVM_FATAL` | Covergroup Coverage |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Block-Level | `mem_test` | — | `UVM_ACTIVE` | — | 411 pass / 0 fail | 0 / 0 | 100.00% (17/17 bins) |
| System-Level | `axi4_test` | `axi4_driver` | `UVM_PASSIVE` | 4001 pass / 0 fail | 758 pass / 0 fail | 0 / 0 | 100.00% (2 covergroups) |
| System-Level | `axi4_delay_test` | `axi4_delay_driver` | `UVM_PASSIVE` | 4000 pass / 0 fail | 758 pass / 0 fail | 0 / 0 | 100.00% (2 covergroups) |

**Additional Coverage Notes (`axi4_test`):**
- `axi4_memory`: Branch 100.00% (5/5), Statement 100.00% (7/7), Toggle 70.45% (155/220).
- `axi4`: FSM States 100.00% (8/8), Branch 88.23% (30/34), Statement 89.88% (80/89), FSM Transitions 61.53% (8/13), Expression 57.14% (4/7), Condition 33.33% (7/21), Toggle 64.18% (457/712) — remaining gaps are primarily multi-beat burst paths intentionally outside the non-burst test scope.
- `axi4_if` SVA: **100.00% Assertion Coverage** (5/5, 0 failures) and **100.00% Directive Coverage** (1/1 — `cp_w_stall`, 2000 hits).
