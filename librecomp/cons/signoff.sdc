# Create the primary clock
create_clock -name clk -period 10 [get_ports clk]

# Clock uncertainty
set_clock_uncertainty 0.2 [get_clocks clk]

# Clock transition (optional)
set_clock_transition 0.1 [get_clocks clk]

# Input delays (excluding clock)
set_input_delay 1.0 -clock [get_clocks clk] \
    [get_ports {reset RAM_rst start sw_addr[0] sw_addr[1] sw_addr[2] sw_addr[3] enter_data[0] enter_data[1] enter_data[2] enter_data[3] enter_data[4] enter_data[5] enter_data[6] enter_data[7] load_btn load_btn}]

# Output delays
set_output_delay 1.0 -clock clk [all_outputs]

# Load on outputs
set_load 0.05 [all_outputs]

