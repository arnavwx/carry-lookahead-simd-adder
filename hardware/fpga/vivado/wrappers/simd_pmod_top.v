`timescale 1ns/1ps

module simd_pipeline_pmod(
    input wire clk,reset,
    input wire [7:0] in_a, in_b,
    input wire c0,simd_mode,
    output wire [7:0] out_s,
    output wire out_c4,out_c8,
    output wire [7:0] pmod_a
 );

    //simd cla pipeline
    simd_pipeline u_simd (.clk(clk),.reset(reset),.in_a(in_a),.in_b(in_b),.c0(c0),.simd_mode(simd_mode),.out_s(out_s),.out_c4(out_c4),.out_c8(out_c8));

    //pmod outputs
    assign pmod_a[0] = out_s[0];
    assign pmod_a[1] = out_s[3];
    assign pmod_a[2] = out_s[4];
    assign pmod_a[3] = out_s[7];
    assign pmod_a[4] = out_c4;
    assign pmod_a[5] = out_c8;
    assign pmod_a[6] = simd_mode;
    assign pmod_a[7] = c0;
endmodule


module simd_pipeline_board(
    input wire clk,reset,c0_button,auto_c0,simd_mode,
    input wire [7:0] in_a, in_b,
    output wire [7:0] out_s,
    output wire out_c4,out_c8,
    output wire [7:0] pmod_a
 );

    wire reset_sync,c0;
    (* ASYNC_REG = "TRUE" *) reg [1:0] mode_pipe = 2'b00;

    //mode button synchronization
    always @(posedge clk) begin
        mode_pipe <= {mode_pipe[0], simd_mode};
    end

    //board controls
    fpga_pmod_controls controls (.clk(clk),.reset(reset),.c0_button(c0_button),.auto_c0(auto_c0),.reset_sync(reset_sync),.c0(c0));

    //simd cla with pmod outputs
    simd_pipeline_pmod adder (.clk(clk),.reset(reset_sync),.in_a(in_a),.in_b(in_b),.c0(c0),.simd_mode(mode_pipe[1]),.out_s(out_s),.out_c4(out_c4),.out_c8(out_c8),.pmod_a(pmod_a));
endmodule
