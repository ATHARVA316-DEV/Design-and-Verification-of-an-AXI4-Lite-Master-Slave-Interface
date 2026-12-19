# Cadence Genus synthesis with SAED 90nm
#   cd synth
#   genus -f genus.tcl -log logs/genus.log
# set LIB_DIR / LIB_FILE to where SAED 90nm is installed on your machine

set LIB_DIR  /home/cmos/axi_cadence
set LIB_FILE saed90nm_typ.lib
set TOP      axi_lite                ;# axi4lite_demo if that is the name in your RTL

file mkdir reports outputs logs

set_db init_lib_search_path $LIB_DIR
set_db init_hdl_search_path ../rtl
set_db library $LIB_FILE
set_db information_level 7

read_hdl -sv -define SYNTHESIS axi4lite.v
elaborate $TOP
check_design -unresolved > reports/check_design.rpt

read_sdc constraints.sdc
report_timing -lint > reports/timing_lint.rpt

set_db syn_generic_effort medium
set_db syn_map_effort     medium
set_db syn_opt_effort     medium

syn_generic
syn_map
syn_opt

report_area   > reports/area.rpt
report_timing > reports/timing.rpt
report_timing -max_paths 10 -nworst 1 > reports/timing_top10.rpt
report_power  > reports/power.rpt
report_gates  > reports/gates.rpt
report_qor    > reports/qor.rpt
report_dp     > reports/datapath.rpt

write_hdl                > outputs/${TOP}_netlist.v
write_sdc                > outputs/${TOP}.sdc
write_sdf -timescale ns  > outputs/${TOP}.sdf

puts "\n==== reports in synth/reports, netlist + sdf in synth/outputs ===="
puts "schematic: run 'gui_show', then right-click the design in the hierarchy -> Schematic Viewer"
