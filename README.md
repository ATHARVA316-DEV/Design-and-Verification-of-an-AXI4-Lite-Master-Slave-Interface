# Design-and-Verification-of-an-AXI4-Lite-Master-Slave-Interface
Designed an AXI4-Lite master–slave interface with a 5-state master FSM and 16×32-bit register slave. Verified via SystemVerilog in Xcelium (30/30 runs passed, 100% functional coverage, 57 SVA properties) and synthesized in Genus (SAED 90 nm) at 100 MHz, 36,478.8 µm², and 560.9 µW.

---

# AXI4-Lite verification - Cadence Xcelium

Run every command from this folder (the one with `rtl/`, `tb/`, `scripts/`).

## Layout
```
rtl/axi4lite.v        design: axi4lite_1, axi4lite_master, axi_lite (or axi4lite_demo)
tb/tb_top.sv          top: DUTs, interfaces, assertion checkers, test start
tb/axi_tb_pkg.sv      package, includes every class file below
tb/*_if.sv            interfaces          tb/axi_assertions.sv  SVA checkers
tb/axi_cfg.sv  axi_txn.sv  axi_gen.sv  axi_driver.sv  cmd_driver.sv  slave_bfm.sv
tb/axi_monitor.sv  cmd_monitor.sv  agents.sv  ref_model.sv  scoreboard.sv
tb/compat.sv  coverage.sv  env.sv  tests.sv
scripts/              run.sh  regress.sh  cov_report.sh  Makefile  filelist.f  run.tcl
```

## What is verified
| Env | DUT | Checking |
|-----|-----|----------|
| SLV | axi4lite_1, TB is the AXI master | scoreboard + reference model, cg_write/cg_lane/cg_read/cg_reset |
| SYS | axi_lite (RTL master + RTL slave) via command port | scoreboard, link check of the internal bus, cg_cmd/cg_cmd_reset |
| MST | axi4lite_master alone, TB slave with random READY delay, latency, OKAY/SLVERR/DECERR | compatibility check, cg_compat |

Assertions: `axi_sva` on all three AXI buses, `cmd_sva` on both command ports.

## Running
```bash
chmod +x scripts/*.sh

scripts/run.sh                         # test_regression, seed 1
scripts/run.sh test_compat 5           # one test, seed 5
SCALE=20 scripts/run.sh                # shorter random runs (% of full length)
WAVES=1 scripts/run.sh test_basic      # waves.shm -> simvision waves.shm
GUI=1 scripts/run.sh test_basic        # SimVision interactive
DW=64 scripts/run.sh                   # 64-bit data configuration
CODECOV=1 scripts/run.sh               # functional + code coverage

scripts/regress.sh 3                   # 10 tests x 3 seeds + merged coverage
ALL_WIDTHS=1 scripts/regress.sh 3      # same for DW=32 and DW=64
scripts/cov_report.sh                  # merge cov_work and write logs/cov_*.txt
imc -load cov_work/scope/merged        # coverage GUI
```
or `make -f scripts/Makefile sim|waves|gui|regress|regress64|cov|covgui|clean TEST=... SEED=...`

Tests: test_reset test_basic test_directed test_boundary test_random test_back2back
test_corner test_stress test_error test_compat test_regression

## Output
- `logs/<test>_dw<w>_s<seed>.log` - full log: per-test PASS/FAIL, scoreboards, compatibility,
  coverage per covergroup/coverpoint, assertion summary, `TEST PASSED` / `TEST FAILED`
- `logs/regress_summary.txt`, `logs/cov_summary.txt`, `logs/cov_covergroups.txt`, `logs/cov_assertions.txt`
- `waves.shm` (SimVision) when WAVES=1 or GUI=1

The IMC `report` options can differ slightly between Xcelium versions; if `cov_report.sh`
complains, run `imc`, type `help report`, and adjust `logs/cov_report.tcl`.
