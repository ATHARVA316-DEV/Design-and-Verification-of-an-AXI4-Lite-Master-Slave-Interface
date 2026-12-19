#!/bin/bash
# merge every run in cov_work and write text reports to logs/
# open the merged result in the GUI with:  imc -load cov_work/scope/merged
mkdir -p logs
cat > logs/cov_report.tcl <<'TCL'
merge cov_work/scope/* -out merged -overwrite
load -run cov_work/scope/merged
report -summary -out logs/cov_summary.txt
report -detail -metrics covergroup -all -out logs/cov_covergroups.txt
report -detail -metrics assertion -all -out logs/cov_assertions.txt
exit
TCL
imc -exec logs/cov_report.tcl && \
  echo "coverage: logs/cov_summary.txt, logs/cov_covergroups.txt, logs/cov_assertions.txt"
