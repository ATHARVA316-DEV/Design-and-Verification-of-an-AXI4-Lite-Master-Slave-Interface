# Design and Verification of an AXI4-Lite Master–Slave Interface

[![Protocol](https://img.shields.io/badge/Protocol-AMBA%20AXI4--Lite-0A66C2)](#architecture)
[![Language](https://img.shields.io/badge/HDL-Verilog%20%2F%20SystemVerilog-1F6FEB)](#rtl-design)
[![Simulator](https://img.shields.io/badge/Simulation-Cadence%20Xcelium%2022.09-C62828)](#verification-architecture)
[![Synthesis](https://img.shields.io/badge/Synthesis-Cadence%20Genus%2021.14-8E24AA)](#synthesis--ppa-results)
[![Node](https://img.shields.io/badge/Tech%20Library-SAED%2090nm%20(typ)-2E7D32)](#synthesis--ppa-results)
[![Regression](https://img.shields.io/badge/Regression-30%2F30%20Passed-success)](#verification-results)
[![Coverage](https://img.shields.io/badge/Functional%20Coverage-100%25-success)](#functional-coverage--sva)
[![Timing](https://img.shields.io/badge/Timing%20%40100%20MHz-MET%20(+7.169%20ns)-success)](#timing--qor)
[![License](https://img.shields.io/badge/License-Apache%202.0-blue)](LICENSE)

Parameterized **AMBA AXI4-Lite** master, register-bank slave, and integrated master–slave subsystem designed in Verilog, verified in SystemVerilog using **Cadence Xcelium** (`22.09-s003`), and synthesized using **Cadence Genus** (`21.14-s082_1`) on the **SAED 90 nm** typical cell library.

<img width="1728" height="2304" alt="Gemini_Generated_Image_3a59f9f17947e205" src="https://github.com/user-attachments/assets/0db215e9-2ad1-4671-8c18-3f6ed764eaad" />

---

## Results at a Glance

| Metric | Value | Source |
| :--- | :--- | :--- |
| **Regression** | **30 / 30 runs passed** (10 tests × 3 seeds) | Project summary |
| **Functional Coverage** | **100%** (7 covergroups, 40 coverpoints, 12 crosses) | Project summary / `tb_single.sv` |
| **SVA Checks** | **57** `assert property` + **29** `cover property` directives | `axi_sva` (38) & `cmd_sva` (19) |
| **Target Clock / Slack** | **100 MHz** (10.0 ns period) · **+7.169 ns** setup slack · **0** violations | [reports/qor.rpt](reports/qor.rpt), [reports/timing.rpt](reports/timing.rpt) |
| **Implied Max Frequency** | **~353 MHz** (~2.831 ns min period from setup path) | `10.000 − 7.169 = 2.831 ns` |
| **Total Cell Area** | **36,478.77 µm²** (**1,614** leaf cells: 725 seq, 889 comb) | [reports/area.rpt](reports/area.rpt), [reports/qor.rpt](reports/qor.rpt) |
| **Total Power** | **560.95 µW** (`5.60945e-4 W`: 29.3% leakage, 25.4% internal, 45.3% switching) | [reports/power.rpt](reports/power.rpt) |

---

## Table of Contents

- [Architecture](#architecture)
- [RTL Design](#rtl-design)
  - [Master 5-State FSM (`axi4lite_master`)](#master-5-state-fsm-axi4lite_master)
  - [Slave Register Bank (`axi4lite_1`)](#slave-register-bank-axi4lite_1)
  - [Parameters & Port Summary](#parameters--port-summary)
- [Verification Architecture](#verification-architecture)
  - [Test Suite](#test-suite)
  - [Functional Coverage & SVA](#functional-coverage--sva)
  - [Verification Results](#verification-results)
- [Synthesis & PPA Results](#synthesis--ppa-results)
  - [Timing & QoR](#timing--qor)
  - [Area Breakdown & Cell Mix](#area-breakdown--cell-mix)
  - [Power Breakdown](#power-breakdown)
- [Repository Structure](#repository-structure)
- [How to Run](#how-to-run)
- [Notes & License](#notes--license)

---

## Architecture

The top-level system module `axi_lite` connects a command-driven AXI4-Lite master (`axi4lite_master`) directly to a parameterized AXI4-Lite slave peripheral (`axi4lite_1`) across all five AXI4-Lite channels (`AW`, `W`, `B`, `AR`, `R`).

```mermaid
flowchart LR
    CMD["Command Port<br/>cmd_start, cmd_write<br/>cmd_addr, cmd_wdata, cmd_wstrb<br/>cmd_busy, cmd_done<br/>cmd_rdata, cmd_resp"]

    subgraph TOP["axi_lite (Top-Level System)"]
        direction LR
        M["u_master<br/>axi4lite_master<br/>(5-State FSM)"]
        S["u_slave<br/>axi4lite_1<br/>(16 x 32-bit Reg Bank)"]

        M -- "AW: AWADDR, AWPROT, AWVALID" --> S
        S -. "AWREADY" .-> M
        M -- "W: WDATA, WSTRB, WVALID" --> S
        S -. "WREADY" .-> M
        S -- "B: BRESP, BVALID" --> M
        M -. "BREADY" .-> S
        M -- "AR: ARADDR, ARPROT, ARVALID" --> S
        S -. "ARREADY" .-> M
        S -- "R: RDATA, RRESP, RVALID" --> M
        M -. "RREADY" .-> S
    end

    CMD <--> M
```

---

## RTL Design

Implemented in [rtl/axi4lite.v](rtl/axi4lite.v) (with a legacy-compatible copy in [axi4lite.v](axi4lite.v) using `$display` instead of `$error` for `ncverilog` 15.20 compatibility):

- **`axi4lite_master`** — Single-outstanding, command-driven AXI4-Lite master that latches transaction inputs and holds `VALID`/payload signals stable until `READY` handshake completion.
- **`axi4lite_1`** — Parameterized AXI4-Lite slave peripheral supporting both **32-bit** and **64-bit** data widths, configurable register depth (`C_NUM_REGS`, default `16`), independent `AW`/`W` channel capture in any arrival order, byte-lane write strobes (`WSTRB`), and address/alignment checking.
- **`axi_lite`** — Integration wrapper connecting `u_master` (`axi4lite_master`) to `u_slave` (`axi4lite_1`).

### Master 5-State FSM (`axi4lite_master`)

The master uses a 3-bit state encoding (`ST_IDLE = 0`, `ST_WRITE = 1`, `ST_WRITE_RESP = 2`, `ST_READ_ADDR = 3`, `ST_READ_DATA = 4`) and asserts `cmd_busy` whenever `state != ST_IDLE`. `cmd_done` is generated as a single-cycle pulse on completion.

```mermaid
stateDiagram-v2
    [*] --> ST_IDLE : ARESETN == 0
    ST_IDLE --> ST_WRITE : cmd_start && cmd_write
    ST_IDLE --> ST_READ_ADDR : cmd_start && !cmd_write
    ST_WRITE --> ST_WRITE : aw_hs / w_hs (wait for both)
    ST_WRITE --> ST_WRITE_RESP : (aw_done || aw_hs) && (w_done || w_hs)
    ST_WRITE_RESP --> ST_IDLE : M_AXI_BVALID && M_AXI_BREADY / cmd_done=1
    ST_READ_ADDR --> ST_READ_DATA : M_AXI_ARVALID && M_AXI_ARREADY
    ST_READ_DATA --> ST_IDLE : M_AXI_RVALID && M_AXI_RREADY / cmd_done=1
```

Key protocol guarantees in `axi4lite_master`:
- **Independent AW/W completion:** `AWVALID` and `WVALID` assert together in `ST_WRITE` and deassert independently via `aw_done`/`w_done`, handling arbitrary `AWREADY`/`WREADY` skew.
- **Stable payloads under stall:** `addr_q`, `wdata_q`, and `wstrb_q` are registered on `cmd_start`, keeping `AWADDR`, `WDATA`, `WSTRB`, and `ARADDR` constant while `VALID` is high and `READY` is low.
- **Protection outputs:** `M_AXI_AWPROT` and `M_AXI_ARPROT` are driven to `3'b000`.
- **Default recovery:** Invalid state encoding returns safely to `ST_IDLE`.

### Slave Register Bank (`axi4lite_1`)

- **Default address map:** 16 × 32-bit registers at byte addresses `0x00, 0x04, ..., 0x3C` (word stride `C_BYTES_PER_WORD = C_S_AXI_DATA_WIDTH / 8`; `C_ADDR_LSB = $clog2(C_BYTES_PER_WORD)` → `2` for 32-bit, `3` for 64-bit).
- **Decoupled AW/W buffering:** One-entry holding registers (`awaddr_q`, `wdata_q`, `wstrb_q`) with `aw_pending`/`w_pending` flags accept `AW` before `W`, `W` before `AW`, or both simultaneously. Writes commit only when both channels are received and `!S_AXI_BVALID`.
- **Byte-lane strobes:** `apply_wstrb()` selectively updates byte `k` only when `WSTRB[k] == 1`; disabled bytes retain their prior values.
- **Backpressure & response holding:** `AWREADY = ARESETN && !aw_pending && !BVALID`, `WREADY = ARESETN && !w_pending && !BVALID`, and `ARREADY = ARESETN && !RVALID`. `BVALID`/`BRESP` and `RVALID`/`RDATA`/`RRESP` remain stable until accepted by `BREADY`/`RREADY`.
- **Address/alignment checking:**
  - Aligned and `word_index < C_NUM_REGS` → `OKAY` (`2'b00`); reads return `regs[read_word_index]`.
  - Unaligned (`addr[C_ADDR_LSB-1:0] != 0`) or out-of-range (`word_index >= C_NUM_REGS`) → `SLVERR` (`2'b10`); writes do not modify `regs[]` and reads return `0`.
- **Design-time parameter checks (simulation only, guarded by `` `ifndef SYNTHESIS ``):** Validates `DATA_WIDTH ∈ {32, 64}`, `C_NUM_REGS >= 1`, and `C_S_AXI_ADDR_WIDTH > C_ADDR_LSB`.

### Parameters & Port Summary

| Module | Parameter | Default | Description |
| :--- | :--- | :---: | :--- |
| `axi4lite_1` | `C_S_AXI_DATA_WIDTH` | `32` | Data bus width (`32` or `64` bits) |
| `axi4lite_1` | `C_S_AXI_ADDR_WIDTH` | `32` | Address bus width (bits) |
| `axi4lite_1` | `C_NUM_REGS` | `16` | Number of memory-mapped registers |
| `axi4lite_master` | `C_M_AXI_DATA_WIDTH` | `32` | Data bus width (`32` or `64` bits) |
| `axi4lite_master` | `C_M_AXI_ADDR_WIDTH` | `32` | Address bus width (bits) |
| `axi_lite` | `C_S_AXI_DATA_WIDTH` | `32` | System data bus width |
| `axi_lite` | `C_S_AXI_ADDR_WIDTH` | `32` | System address bus width |
| `axi_lite` | `C_NUM_REGS` | `16` | System slave register count |

| Group | Signals | Width | Direction (from `axi_lite` / Master) |
| :--- | :--- | :---: | :--- |
| Clock & Reset | `ACLK`, `ARESETN` | 1 | Input (active-low async reset) |
| Command Req | `cmd_start`, `cmd_write`, `cmd_addr`, `cmd_wdata`, `cmd_wstrb` | 1, 1, AW, DW, DW/8 | Input |
| Command Rsp | `cmd_busy`, `cmd_done`, `cmd_rdata`, `cmd_resp` | 1, 1, DW, 2 | Output |
| AXI Write Addr | `AWADDR`, `AWPROT`, `AWVALID`, `AWREADY` | AW, 3, 1, 1 | M→S (`AWREADY` S→M) |
| AXI Write Data | `WDATA`, `WSTRB`, `WVALID`, `WREADY` | DW, DW/8, 1, 1 | M→S (`WREADY` S→M) |
| AXI Write Resp | `BRESP`, `BVALID`, `BREADY` | 2, 1, 1 | S→M (`BREADY` M→S) |
| AXI Read Addr | `ARADDR`, `ARPROT`, `ARVALID`, `ARREADY` | AW, 3, 1, 1 | M→S (`ARREADY` S→M) |
| AXI Read Data | `RDATA`, `RRESP`, `RVALID`, `RREADY` | DW, 2, 1, 1 | S→M (`RREADY` M→S) |

---

## Verification Architecture

The SystemVerilog class-based verification environment (in [tb_single.sv](tb_single.sv) / [tb/tb_single.sv](tb/tb_single.sv)) instantiates **three independent verification environments** simultaneously inside `tb_top`, verifying the slave standalone, the integrated master–slave system, and the master against a configurable behavioral slave BFM.

```mermaid
flowchart TB
    GEN["axi_gen + axi_cfg<br/>(Directed & Constrained-Random Tests)"]

    subgraph SLV["SLV Env — axi4lite_1 Standalone"]
        direction LR
        DRV1["axi_driver"] --> DUT1["axi4lite_1<br/>(DUT)"]
        DUT1 --> MON1["axi_monitor"]
        MON1 --> SB1["scoreboard<br/>+ ref_model"]
        MON1 --> COV1["axi_coverage<br/>(cg_write/lane/read/reset)"]
        SVA1["axi_sva (38 checks)"] -.-> DUT1
    end

    subgraph SYS["SYS Env — axi_lite Integrated"]
        direction LR
        DRV2["cmd_driver"] --> DUT2["axi_lite<br/>(RTL M + RTL S)"]
        DUT2 --> MON2["cmd_monitor<br/>+ internal axi_monitor"]
        MON2 --> SB2["scoreboard<br/>+ SYS.link check"]
        MON2 --> COV2["cmd_coverage<br/>(cg_cmd/cmd_reset)"]
        SVA2["axi_sva + cmd_sva"] -.-> DUT2
    end

    subgraph MST["MST Env — axi4lite_master Standalone"]
        direction LR
        DRV3["cmd_driver"] --> DUT3["axi4lite_master<br/>(DUT)"]
        DUT3 <--> BFM3["slave_bfm<br/>(rand READY, latency,<br/>OKAY/SLVERR/DECERR)"]
        DUT3 --> SB3["compat_sb"]
        DUT3 --> COV3["compat_cov<br/>(cg_compat)"]
        SVA3["axi_sva + cmd_sva"] -.-> DUT3
    end

    GEN --> SLV
    GEN --> SYS
    GEN --> MST
```

**Verification components:** `clk_rst_if`, `axi_if`, `cmd_if`, `axi_slv_if`, `axi_mon_if`, `tb_vifs`, `axi_cfg`, `axi_txn`, `axi_event`, `ref_model`, `axi_gen`, `axi_driver`, `cmd_driver`, `axi_monitor`, `cmd_monitor`, `axi_agent`, `cmd_agent`, `slave_bfm`, `scoreboard`, `axi_coverage`, `cmd_coverage`, `compat_sb`, `compat_cov`, `base_env` (`axi_env`, `sys_env`, `mst_env`), `axi_sva`, `cmd_sva`, and 11 test classes.

### Test Suite

| Test | Type | Focus |
| :--- | :--- | :--- |
| `test_reset` | Directed + Random | Reset behavior at idle, mid-AW/W/B/R flight (4×2 state matrix), mid-random traffic, sweep of 16 burst offsets, and queued writes behind held `B` |
| `test_basic` | Directed | Full register bank write/readback with data pattern and inverted pattern (`0..NREGS-1`) |
| `test_directed` | Directed | `AW`-before-`W`, `W`-before-`AW`, same-cycle `AW`/`W`, walking single-byte `WSTRB`, `WSTRB=0`, all `2^(DW/8)` strobes, all `AWPROT`/`ARPROT` encodings (`0..7`), repeated R/W |
| `test_boundary` | Directed | First/mid/last regs, `0x00`/`0xFF`/`0x55`/`0xAA`, walking 1s/0s across all `DW` bits, out-of-range edge (`REG_SPAN`), unaligned offsets, max/aliased upper address bits, address-class × strobe cross |
| `test_random` | Constrained-random | 1,500 random transactions with randomized timing/backpressure and 85% legal / 15% error address mix |
| `test_back2back` | Constrained-random + Directed | 600 concurrent back-to-back transactions, same-register same-cycle R/W (read sees old value), 1-cycle RAW hazard, different-register same-cycle R/W |
| `test_corner` | Directed + Random | Rejected writes must not corrupt register bank, long `B`/`R` backpressure (10–25 cycles), extreme `AW`/`W` skew (12 & 50 cycles), interleaved aligned/unaligned/out-of-range bursts |
| `test_stress` | Stress | 5,000 randomized transactions across 3 traffic profiles (70% wr, 30% wr, 50% wr), high backpressure, and 10% illegal `cmd_start`-while-busy pulses |
| `test_error` | Error injection | 800 100%-illegal/unaligned transactions confirming `SLVERR` and intact bank + 200 cycles with 100% `cmd_start`-while-busy pulses |
| `test_compat` | Compatibility | Master tested against ideal slave (0 wait), slow `READY` (≤8), slow `B`/`R` (≤8), 100% error (`SLVERR`/`DECERR` 50/50), fully random + 20% junk starts (600 txns), and mid-wait reset |
| `test_regression` | Meta-suite | Runs all 10 tests sequentially with resets between tests (default `SCALE=40` when `+SCALE` is omitted) |

### Functional Coverage & SVA

#### Functional Coverage — 7 Covergroups (40 Coverpoints, 12 Crosses)

| Covergroup | Env | Coverpoints | Crosses | Items Sampled |
| :--- | :---: | :---: | :---: | :--- |
| `cg_write` | `SLV` | 11 | 3 | `cp_addr`, `cp_idx`, `cp_off`, `cp_strb`, `cp_data`, `cp_resp`, `cp_prot`, `cp_order`, `cp_skew`, `cp_blat`, `cp_gap`, `x_addr_strb`, `x_addr_resp`, `x_order_blat` |
| `cg_lane` | `SLV` | 1 | 0 | `cp_lane` (individual byte-lane enable coverage) |
| `cg_read` | `SLV` | 10 | 2 | `cp_addr`, `cp_idx`, `cp_off`, `cp_resp`, `cp_prot`, `cp_data`, `cp_rlat`, `cp_gap`, `cp_rawg`, `cp_coll`, `x_addr_resp`, `x_rlat_coll` |
| `cg_reset` | `SLV` | 3 | 1 | `cp_wr`, `cp_rd`, `cp_valid`, `x_wr_rd` |
| `cg_cmd` | `SYS` | 7 | 3 | `cp_kind`, `cp_addr`, `cp_resp`, `cp_strb`, `cp_data`, `cp_gap`, `cp_junk`, `x_kind_addr`, `x_kind_resp`, `x_kind_junk` |
| `cg_cmd_reset` | `SYS` | 1 | 0 | `cp_busy` |
| `cg_compat` | `MST` | 7 | 3 | `cp_kind`, `cp_resp`, `cp_aw_wait`, `cp_w_wait`, `cp_ar_wait`, `cp_order`, `cp_rsp_wait`, `x_kind_resp`, `x_kind_rsp_wait`, `x_aw_w_wait` |

#### SystemVerilog Assertions — 57 `assert property` + 29 `cover property`

| Module | Category | Count | Assertions |
| :--- | :--- | :---: | :--- |
| `axi_sva` | Reset invariants | 4 | `a_rst_slave_valid`, `a_rst_master_valid`, `a_rst_values`, `a_rst_ready` |
| `axi_sva` | Master stability & X-checks | 7 | `a_aw_stable`, `a_w_stable`, `a_ar_stable`, `a_m_ctrl_known`, `a_aw_known`, `a_w_known`, `a_ar_known` |
| `axi_sva` | Slave stability, X-checks & ordering | 7 | `a_b_stable`, `a_r_stable`, `a_s_ctrl_known`, `a_r_known`, `a_b_known`, `a_no_early_b`, `a_no_early_r` |
| `axi_sva` | `axi4lite_1` response, capacity & latency | 15 | `a_bresp_enc`, `a_rresp_enc`, `a_slverr_zero`, `a_one_aw`, `a_one_w`, `a_no_aw_w_during_b`, `a_awready_free`, `a_awready_full`, `a_wready_free`, `a_wready_full`, `a_arready`, `a_b_lat`, `a_r_lat`, `a_b_drop`, `a_r_drop` |
| `axi_sva` | Channel handshake liveness | 5 | `a_aw_live`, `a_w_live`, `a_ar_live`, `a_b_live`, `a_r_live` |
| `cmd_sva` | Command port protocol & liveness | 9 | `a_rst_idle`, `a_start_busy`, `a_stay_idle`, `a_done_pulse`, `a_done_idle`, `a_busy_fall`, `a_done_after_busy`, `a_prot_zero`, `a_done_live` |
| `cmd_sva` | Master internal bus sequencing | 6 | `a_wr_issue`, `a_rd_issue`, `a_no_mix`, `a_one_out_b`, `a_one_out_r`, `a_req_only_busy` |
| `cmd_sva` | Fixed-slave timing & response | 4 | `a_resp_enc`, `a_latency` (`##3 cmd_done`), `a_bready_busy`, `a_rready_busy` |
| **Total** | | **57** | **38** in `axi_sva` + **19** in `cmd_sva` (+ **29** `cover property` directives) |

### Verification Results

From the included Xcelium interactive run log ([xmverilog.log](xmverilog.log) — `xmverilog 22.09-s003`, `test_basic`, `DW=32`, `AW=32`, `NREGS=16`, `SVSEED=1`):

```text
---- scoreboard SLV.sb ----
  writes    : 32 pass, 0 fail    |  reads     : 32 pass, 0 fail
  responses : 64 OKAY, 0 SLVERR  |  requests  : 64 ok, 0 mismatch, 0 extra
  errors    : 0
---- scoreboard SYS.sb ----
  writes    : 32 pass, 0 fail    |  reads     : 32 pass, 0 fail
  responses : 64 OKAY, 0 SLVERR  |  requests  : 64 ok, 0 mismatch, 0 extra
  errors    : 0
---- compatibility SYS.link ----
  commands matched to bus : 64 pass, 0 fail   |  errors : 0
---- compatibility MST.sb ----
  commands matched to bus : 64 pass, 0 fail   |  errors : 0
  tb slave: 32 writes, 32 reads, 8 SLVERR, 3 DECERR returned
========================================
 test_basic: checked SLV=64 SYS=64 (link 64) MST=64
 scoreboard errors 0, compatibility errors 0, assertion errors 0, tb errors 0
 TEST PASSED
========================================
```

> **Note:** In the interactive GUI run recorded in `xmverilog.log`, `-coverage U` was not passed, so in-log covergroup sampling prints `0.00%` (expected). The full regression achieved **30/30 passing runs** and **100% functional coverage** across the merged coverage database.

---

## Synthesis & PPA Results

Synthesized with **Cadence Genus 21.14-s082_1** targeting the **SAED 90 nm typical** library (`saed90nm_typ`, operating conditions `_nominal_`, wireload mode `enclosed`, effort `medium`). Top module: `axi_lite` (`DW=32`, `AW=32`, `NREGS=16`). Full reports are stored in [reports/](reports/) and generated netlist/constraints/SDF in [outputs/](outputs/).

### Timing & QoR

| Metric | Value | Notes |
| :--- | :---: | :--- |
| Clock Constraint (`clk` on `ACLK`) | **10.000 ns (100 MHz)** | From [outputs/axi_lite.sdc](outputs/axi_lite.sdc) |
| Clock Uncertainty / Transition | 200 ps / 100 ps | |
| Input / Output Delay | 2.000 ns (20% of period) | |
| **Worst Setup Slack (WNS)** | **+7,168.9 ps** | **MET** (`0` violating paths, TNS = `0.0`) |
| **Implied Min Clock Period / Fmax** | **~2.831 ns / ~353 MHz** | `10.000 − 7.169 ns` |
| Critical Path | `cmd_start` → `u_master/state_reg[1]/D` | Data path delay: **564 ps** (`INVX0 → NOR4X1 → INVX0 → OA221X1 → NAND2X1 → DFFARX1`) |
| Max / Min / Avg Fanout | 725 (`ACLK`) / 0 (`axi_arprot[0]`) / 3.7 | Terms/net: `5.47`, Terms/inst: `5.75` |
| Synthesis Runtime / Peak Memory | 48.9 s CPU (161 s elapsed) / 1,629.5 MB | Unresolved design checks: **0** ([check_design.rpt](reports/check_design.rpt)) |

> **Timing constraint & lint notes:**
> - The committed [reports/](reports/) and [outputs/axi_lite.sdc](outputs/axi_lite.sdc) were synthesized at **100 MHz (10.0 ns)**. [constraints.sdc](constraints.sdc) was subsequently tightened to `set PERIOD 2.831` (~353 MHz) based on the measured 100 MHz slack.
> - [reports/timing_lint.rpt](reports/timing_lint.rpt) reports **2** minor items: `set_false_path -from [get_ports ARESETN]` has no effect (no synchronous timing arcs from async reset) and `ARESETN` has no clocked external delay (expected for an asynchronous reset).

### Area Breakdown & Cell Mix

From [reports/area.rpt](reports/area.rpt) and [reports/gates.rpt](reports/gates.rpt):

| Instance | Module | Cells | Area (µm²) | Share |
| :--- | :--- | ---: | ---: | ---: |
| `axi_lite` | Top-level | **1,614** | **36,478.77** | **100.0%** |
| ↳ `u_master` | `axi4lite_master` (`DW=32, AW=32`) | 144 | 4,279.91 | 11.7% |
| ↳ `u_slave` | `axi4lite_1` (`DW=32, AW=32, NREGS=16`) | 1,470 | 32,198.86 | 88.3% |

| Cell Category | Instances | Area (µm²) | Area Share |
| :--- | ---: | ---: | ---: |
| Sequential (`SDFFARX1`: 686, `DFFARX1`: 39) | 725 | 27,178.91 | 74.5% |
| Combinational logic (`AO221X1`: 417, `NOR2X0`: 113, `AO22X1`: 99, `OR2X1`: 82, `NAND2X1`: 49, `AO222X1`: 32, others: 59) | 851 | 9,089.74 | 24.9% |
| Inverters (`INVX0`: 38) | 38 | 210.13 | 0.6% |
| **Total** | **1,614** | **36,478.77** | **100.0%** |

*The register bank (`16 × 32 = 512` bits) plus buffering/response registers accounts for the majority of the slave area (`SDFFARX1` = 25,920.92 µm²).*

### Power Breakdown

From [reports/power.rpt](reports/power.rpt) (converted from Watts to µW):

| Category | Leakage (µW) | Internal (µW) | Switching (µW) | Total (µW) | Share |
| :--- | ---: | ---: | ---: | ---: | ---: |
| Logic | 41.92 | 126.56 | 73.82 | **242.30** | 43.20% |
| Register | 122.34 | 16.15 | 39.78 | **178.27** | 31.78% |
| Clock | 0.00 | 0.00 | 140.37 | **140.37** | 25.02% |
| **Total** | **164.26** | **142.71** | **253.98** | **560.95** | **100.00%** |
| **Share** | 29.28% | 25.44% | 45.28% | **100.00%** | |

---

## Repository Structure

```text
.
├── rtl/
│   └── axi4lite.v                # Parameterized AXI4-Lite master, slave & top (SV $error checks)
├── tb/
│   └── tb_single.sv              # Consolidated SystemVerilog testbench, SVA & coverage
├── axi4lite.v                    # Legacy-compatible copy (uses $display for ncverilog 15.20)
├── tb_single.sv                  # Root testbench used by the recorded xmverilog.log run
├── scripts/
│   ├── Makefile                  # Make wrapper (sim, waves, gui, regress, regress64, cov, clean)
│   ├── filelist.f                # Compile list for modular split-file flow
│   ├── run.sh                    # Single-test Xcelium xrun driver
│   ├── regress.sh                # Multi-test × N-seed regression runner
│   ├── cov_report.sh             # IMC coverage merge and report generator
│   └── run.tcl                   # Xcelium batch run + assertion summary script
├── constraints.sdc               # SDC timing constraints (updated to 2.831 ns post-run)
├── genus.tcl                     # Cadence Genus synthesis script (SAED 90 nm)
├── reports/                      # Genus synthesis reports (area, timing, top10, power, gates, qor, datapath, lint)
├── outputs/                      # Synthesized gate-level netlist, SDF delay file & 100 MHz SDC
│   ├── axi_lite_netlist.v
│   ├── axi_lite.sdc
│   └── axi_lite.sdf
├── fv/axi_lite/                  # Genus formal verification mapping artifacts (Conformal LEC)
├── waves.shm/  xcelium.shm/      # SimVision waveform databases
├── dump.vcd                      # VCD waveform dump
├── xmverilog.log  ncverilog.log  # Simulation logs (genus.log / genus.log1 also included)
├── LICENSE                       # Apache License 2.0
└── .gitignore                    # Excludes saed90nm_typ.lib, cshrc_c & Cadence tool caches
```

---

## How to Run

### 1. Simulation (Cadence Xcelium — Consolidated Testbench)

Matches the recorded [xmverilog.log](xmverilog.log) run:

```bash
# Run a single test (batch)
xmverilog -sv tb_single.sv axi4lite.v +access+rw +TEST=test_basic

# Run with SimVision GUI + waveforms
xmverilog -sv tb_single.sv axi4lite.v +access+rw +gui +TEST=test_basic

# Run full 10-test regression suite
xmverilog -sv tb_single.sv axi4lite.v +access+rw +TEST=test_regression

# Enable functional coverage reporting in xrun
xrun -64bit -sv -timescale 1ns/1ps -access +rwc tb_single.sv axi4lite.v \
     -top tb_top -coverage U +TEST=test_regression +SCALE=100 -input scripts/run.tcl
```

Available `+TEST=<name>` values:
`test_reset`, `test_basic`, `test_directed`, `test_boundary`, `test_random`, `test_back2back`, `test_corner`, `test_stress`, `test_error`, `test_compat`, `test_regression`.

### 2. Scripted Regression & Coverage Flow

```bash
chmod +x scripts/*.sh

scripts/run.sh test_compat 5          # single test, seed 5
SCALE=20 scripts/run.sh               # shorter random runs (% of default length)
DW=64 scripts/run.sh                  # 64-bit data width
WAVES=1 scripts/run.sh test_basic     # dump waves.shm -> simvision waves.shm
CODECOV=1 scripts/run.sh              # functional + code coverage

scripts/regress.sh 3                  # 10 tests × 3 seeds + merged coverage
ALL_WIDTHS=1 scripts/regress.sh 3     # run for both DW=32 and DW=64
scripts/cov_report.sh                 # merge cov_work and write logs/cov_*.txt
imc -load cov_work/scope/merged       # open coverage GUI
```

Or via `make`:

```bash
make -f scripts/Makefile sim|waves|gui|regress|regress64|cov|covgui|clean TEST=test_basic SEED=1
```

> **Note:** [scripts/filelist.f](scripts/filelist.f) references `tb/tb_top.sv` (from the modular multi-file layout). Because this repository ships the consolidated single-file testbench (`tb_single.sv`), update `scripts/filelist.f` to point to `tb_single.sv` (or use the direct `xmverilog` / `xrun` command above) before invoking `scripts/run.sh`. Also prefer the root `tb_single.sv` over `tb/tb_single.sv` (which contains one extra `end` near line 3414).

### 3. Logic Synthesis (Cadence Genus)

Provide your own licensed copy of `saed90nm_typ.lib` (excluded from this repo) and adjust `LIB_DIR` / `init_hdl_search_path` in [genus.tcl](genus.tcl):

```bash
genus -f genus.tcl -log genus.log
```

To inspect the synthesized schematic in Genus:

```tcl
gui_show   ;# right-click axi_lite in the hierarchy -> Schematic Viewer
```

---

## Notes & License

- **Excluded files:** For security and licensing compliance, `saed90nm_typ.lib` (Synopsys Educational Design Kit — restricted from redistribution), `cshrc_c` (local environment/license setup), and Cadence build caches (`xcelium.d/`, `INCA_libs/`, `.simvision/`) are excluded via [.gitignore](.gitignore). The license server address in `genus.log` / `genus.log1` is redacted.
- **License:** Distributed under the **Apache License 2.0** — see [LICENSE](LICENSE) for details.
