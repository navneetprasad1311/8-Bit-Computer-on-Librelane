###############################################################################
# Created by write_sdc
###############################################################################
current_design cpu_top
###############################################################################
# Timing Constraints
###############################################################################
create_clock -name clk -period 10.0000 [get_ports {clk}]
set_clock_transition 0.1000 [get_clocks {clk}]
set_clock_uncertainty 0.2000 clk
set_propagated_clock [get_clocks {clk}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {RAM_rst}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {enter_data[0]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {enter_data[1]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {enter_data[2]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {enter_data[3]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {enter_data[4]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {enter_data[5]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {enter_data[6]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {enter_data[7]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {load_btn}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {reset}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {start}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {sw_addr[0]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {sw_addr[1]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {sw_addr[2]}]
set_input_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {sw_addr[3]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {halt}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {inp_req}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {out_display[0]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {out_display[1]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {out_display[2]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {out_display[3]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {out_display[4]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {out_display[5]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {out_display[6]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {out_display[7]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {pc_disp[0]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {pc_disp[1]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {pc_disp[2]}]
set_output_delay 1.0000 -clock [get_clocks {clk}] -add_delay [get_ports {pc_disp[3]}]
###############################################################################
# Environment
###############################################################################
set_load -pin_load 0.0500 [get_ports {halt}]
set_load -pin_load 0.0500 [get_ports {inp_req}]
set_load -pin_load 0.0500 [get_ports {out_display[7]}]
set_load -pin_load 0.0500 [get_ports {out_display[6]}]
set_load -pin_load 0.0500 [get_ports {out_display[5]}]
set_load -pin_load 0.0500 [get_ports {out_display[4]}]
set_load -pin_load 0.0500 [get_ports {out_display[3]}]
set_load -pin_load 0.0500 [get_ports {out_display[2]}]
set_load -pin_load 0.0500 [get_ports {out_display[1]}]
set_load -pin_load 0.0500 [get_ports {out_display[0]}]
set_load -pin_load 0.0500 [get_ports {pc_disp[3]}]
set_load -pin_load 0.0500 [get_ports {pc_disp[2]}]
set_load -pin_load 0.0500 [get_ports {pc_disp[1]}]
set_load -pin_load 0.0500 [get_ports {pc_disp[0]}]
###############################################################################
# Design Rules
###############################################################################
