`timescale 1ns/1ps

module cla_pipeline_pmod(
    input wire clk,
    input wire reset,
    input wire [3:0] in_a, in_b,
    input wire c0,
    output wire [3:0] out_s,
    output wire out_c4,
    output wire [5:0] pmod_a
 );

    //4-bit cla pipeline
    cla_pipeline u_cla (.clk(clk),.reset(reset),.in_a(in_a),.in_b(in_b),.c0(c0),.out_s(out_s),.out_c4(out_c4));

    //pmod outputs
    assign pmod_a[3:0] = out_s;
    assign pmod_a[4] = out_c4;
    assign pmod_a[5] = c0;
endmodule


module cla_pipeline_board(
    input wire clk,reset,c0_button,auto_c0,
    input wire [3:0] in_a, in_b,
    output wire [3:0] out_s,
    output wire out_c4,
    output wire [5:0] pmod_a
 );

    wire reset_sync,c0;

    //board controls
    fpga_pmod_controls controls (.clk(clk),.reset(reset),.c0_button(c0_button),.auto_c0(auto_c0),.reset_sync(reset_sync),.c0(c0));

    //4-bit cla with pmod outputs
    cla_pipeline_pmod adder (.clk(clk),.reset(reset_sync),.in_a(in_a),.in_b(in_b),.c0(c0),.out_s(out_s),.out_c4(out_c4),.pmod_a(pmod_a));
endmodule


module fpga_pmod_controls(
    input wire clk,reset,
    input wire c0_button,auto_c0,
    output wire reset_sync,c0
 );

    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_pipe = 2'b00;
    (* ASYNC_REG = "TRUE" *) reg [1:0] button_pipe = 2'b00;
    (* ASYNC_REG = "TRUE" *) reg [1:0] auto_pipe = 2'b00;
    reg [15:0] count = 16'd0;
    reg auto_value = 1'b0;

    //button synchronization
    always @(posedge clk) begin
        reset_pipe <= {reset_pipe[0], reset};
        button_pipe <= {button_pipe[0], c0_button};
        auto_pipe <= {auto_pipe[0], auto_c0};
    end

    //carry-in toggle every 50000 clocks
    always @(posedge clk) begin
        if(reset_sync || !auto_pipe[1]) begin
            count <= 16'd0;
            auto_value <= 1'b0;
        end else if(count == 16'd49999) begin
            count <= 16'd0;
            auto_value <= ~auto_value;
        end else begin
            count <= count + 1'b1;
        end
    end

    assign reset_sync = reset_pipe[1];
    assign c0 = auto_pipe[1] ? auto_value : button_pipe[1];
endmodule
