#!/bin/bash
# single test with Xcelium
#   scripts/run.sh [test] [seed]
#   env: SCALE=<%>  WAVES=1  WAVE_NS=<ns>  GUI=1  DW=32|64  CODECOV=1
# run from the project root (the folder with rtl/ tb/ scripts/)
TEST=${1:-test_regression}
SEED=${2:-1}
SCALE=${SCALE:-100}
DW=${DW:-32}
TAG=${TEST}_dw${DW}_s${SEED}
mkdir -p logs

SYS=axi_lite
grep -q "module axi4lite_demo" rtl/axi4lite.v && SYS=axi4lite_demo
grep -q "module axi_lite\b" rtl/axi4lite.v && SYS=axi_lite

COV="U"
[ "${CODECOV:-0}" = "1" ] && COV="all"

ARGS=(
  -64bit -sv -timescale 1ns/1ps -access +rwc
  -f scripts/filelist.f -top tb_top
  -define SYS_DUT=$SYS -define DATA_W=$DW -define USE_SHM
  -xmlibdirname xcelium.d_dw${DW}
  -coverage $COV -covoverwrite -covworkdir cov_work -covtest $TAG
  -svseed $SEED
  +TEST=$TEST +SCALE=$SCALE
  -l logs/$TAG.log
)
[ "${WAVES:-0}" = "1" ] && ARGS+=( +WAVES +WAVE_NS=${WAVE_NS:-0} )
if [ "${GUI:-0}" = "1" ]; then
  ARGS+=( -gui -linedebug +WAVES )
else
  ARGS+=( -input scripts/run.tcl )
fi

xrun "${ARGS[@]}"

if grep -q "^ TEST PASSED" logs/$TAG.log; then
  echo "RESULT $TAG: PASS"
else
  echo "RESULT $TAG: FAIL (see logs/$TAG.log)"
  exit 1
fi
