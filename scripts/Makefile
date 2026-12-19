# make -f scripts/Makefile <target>   (from the project root)
TEST  ?= test_regression
SEED  ?= 1
SCALE ?= 100
DW    ?= 32

sim:      ; SCALE=$(SCALE) DW=$(DW) scripts/run.sh $(TEST) $(SEED)
waves:    ; WAVES=1 SCALE=$(SCALE) DW=$(DW) scripts/run.sh $(TEST) $(SEED)
gui:      ; GUI=1 SCALE=$(SCALE) DW=$(DW) scripts/run.sh $(TEST) $(SEED)
regress:  ; SCALE=$(SCALE) scripts/regress.sh 3
regress64:; ALL_WIDTHS=1 SCALE=$(SCALE) scripts/regress.sh 3
cov:      ; scripts/cov_report.sh
covgui:   ; imc -load cov_work/scope/merged
clean:    ; rm -rf xcelium.d* cov_work logs waves.shm dump.vcd *.log *.history *.key .simvision

.PHONY: sim waves gui regress regress64 cov covgui clean
