#!/bin/bash
# every test x N seeds, then merged coverage report
#   scripts/regress.sh [seeds]      env: SCALE, ALL_WIDTHS=1 (also DW=64)
NSEEDS=${1:-3}
TESTS="test_reset test_basic test_directed test_boundary test_random test_back2back test_corner test_stress test_error test_compat"
WIDTHS=32
[ "${ALL_WIDTHS:-0}" = "1" ] && WIDTHS="32 64"
mkdir -p logs
: > logs/regress_summary.txt
pass=0; fail=0
for dw in $WIDTHS; do
  for t in $TESTS; do
    for s in $(seq 1 $NSEEDS); do
      if DW=$dw scripts/run.sh $t $s > /dev/null 2>&1; then
        echo "PASS  $t  dw=$dw seed=$s" | tee -a logs/regress_summary.txt; pass=$((pass+1))
      else
        echo "FAIL  $t  dw=$dw seed=$s  logs/${t}_dw${dw}_s${s}.log" | tee -a logs/regress_summary.txt; fail=$((fail+1))
      fi
    done
  done
done
echo "REGRESSION: $pass passed, $fail failed" | tee -a logs/regress_summary.txt
scripts/cov_report.sh
[ $fail -eq 0 ]
