`timescale 1ns/1ps

module simd_cla8(
    input wire [7:0] a, b,
    input wire c0,simd_mode,
    output wire [7:0] s,
    output wire c4,c8
 );

    wire cin1;

    //lower 4-bit cla
    cla_adder cla_low (.a(a[3:0]),.b(b[3:0]),.c0(c0),.s(s[3:0]),.c4(c4));

    //carry gating
    assign cin1 = c4 & ~simd_mode;

    //upper 4-bit cla
    cla_adder cla_high (.a(a[7:4]),.b(b[7:4]),.c0(cin1),.s(s[7:4]),.c4(c8));
endmodule


module simd_pipeline(
    input wire clk,reset,
    input wire [7:0] in_a, in_b,
    input wire c0,simd_mode,
    output reg [7:0] out_s,
    output reg out_c4,out_c8
 );

    reg [7:0] a_reg, b_reg;
    reg c0_reg, mode_reg;
    wire [7:0] s_comb;
    wire c4_comb, c8_comb;

    //launch tspc
    always @(posedge clk) begin
        if(reset) begin
            a_reg <= 8'b00000000;
            b_reg <= 8'b00000000;
            c0_reg <= 1'b0;
            mode_reg <= 1'b0;
        end else begin
            a_reg <= in_a;
            b_reg <= in_b;
            c0_reg <= c0;
            mode_reg <= simd_mode;
        end
    end

    //combinational simd adder circuit
    simd_cla8 u_simd (.a(a_reg),.b(b_reg),.c0(c0_reg),.simd_mode(mode_reg),.s(s_comb),.c4(c4_comb),.c8(c8_comb));

    //capture tspc
    always @(posedge clk) begin
        if(reset) begin
            out_s <= 8'b00000000;
            out_c4 <= 1'b0;
            out_c8 <= 1'b0;
        end else begin
            out_s <= s_comb;
            out_c4 <= c4_comb;
            out_c8 <= c8_comb;
        end
    end
endmodule
