module cpu_top (
    input clk,
    input reset,
    input RAM_rst,
    input start,

    input [3:0] sw_addr,
    input [7:0] enter_data,
    input load_btn,
    input inp_loaded,
    output inp_req,
    output [3:0] pc_disp,//PC output
    output [7:0] out_display,
    output halt
);

    // ============================
    // Interconnect wires
    // ============================
    reg [7:0] sw_data;
    reg [7:0] inp_data;
    wire [3:0] ram_addr;
    wire [7:0] ram_data_in;
    wire [7:0] ram_data_out;
    wire ram_in_en;

    // ============================
    // Instantiate CPU core
    // ============================

    cpu_core CPU (
        .clk(clk),
        .reset(reset),
        .start(start),
        .pc_disp(pc_disp),
        .out_display(out_display),
        .inp_req(inp_req),   
        .inp_loaded(inp_loaded), // inp by me 
        .inp_data(inp_data),   //inp reg data
        .ram_data_in(ram_data_in),
        .ram_data_out(ram_data_out),
        .ram_addr(ram_addr),
        .ram_in_en(ram_in_en),
        .halt(halt)
    );

    // ============================
    // Instantiate RAM (external)
    // ============================

    RAM RAM_inst (
        .clk(clk),
        .reset(RAM_rst),
        .ram_in_en(ram_in_en),
        .ram_in_addr(ram_addr),
        .bus_in(ram_data_out),
        .bus_out(ram_data_in),

        .start(start),
        .sw_addr(sw_addr),
        .sw_data(sw_data),
        .load_btn(load_btn)
    );
    
        
    always @(*)begin
        inp_data = 8'b0;
        sw_data = 8'b0;
        if(inp_req)
            inp_data = enter_data;
        else 
            sw_data = enter_data;
    end
    

endmodule
