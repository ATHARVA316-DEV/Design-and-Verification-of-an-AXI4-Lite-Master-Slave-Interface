# timing constraints for axi_lite (master + slave), 100 MHz
set PERIOD 2.831

create_clock -name clk -period $PERIOD [get_ports ACLK]
set_clock_uncertainty 0.2 [get_clocks clk]
set_clock_transition  0.1 [get_clocks clk]

set IN_PORTS [get_ports {cmd_start cmd_write cmd_addr* cmd_wdata* cmd_wstrb*}]
set_input_delay  [expr $PERIOD * 0.2] -clock clk $IN_PORTS
set_output_delay [expr $PERIOD * 0.2] -clock clk [all_outputs]
set_input_transition 0.1 [all_inputs]
set_load 0.05 [all_outputs]

# asynchronous active-low reset
set_false_path -from [get_ports ARESETN]
