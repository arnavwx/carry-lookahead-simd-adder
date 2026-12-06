`timescale 1ns/1ps

module cla_adder(
    input wire [3:0] a,b,
    input wire c0,
    output wire [3:0] s,
    output wire c4
 );

    wire [3:0] p,g,x;
    wire c1,c2,c3, p10,g10,p21,g21,p32,g32,p30,g30;

    //stage 1
    assign p = a|b;
    assign g = a&b;
    assign x = a^b;

    //stage 2
    assign c1 = g[0] | (p[0] & c0); 
    
    assign p10 = p[1] & p[0];
    assign g10 = g[1] | (p[1] & g[0]);

    assign p21 = p[2] & p[1];
    assign g21 = g[2] | (p[2] & g[1]);

    assign p32 = x[3] & p[2];
    assign g32 = g[3] | (x[3] & g[2]);

    //stage 3
    assign c2 = g10 | (p10 & c0);
    assign c3 = g21 | (p21 & c1);

    assign p30 = p32 & p10;
    assign g30 = g32 | (p32 & g10);

    assign c4 = g30 | (p30 & c0);

    //stage 4
    assign s[0] = x[0] ^ c0;
    assign s[1] = x[1] ^ c1;
    assign s[2] = x[2] ^ c2;
    assign s[3] = x[3] ^ c3;
endmodule


module cla_pipeline(
    input wire clk,
    input wire reset,
    input wire [3:0] in_a, in_b,
    input wire c0,
    output reg [3:0] out_s,
    output reg out_c4
 );

    reg [3:0] a_reg,b_reg; 
    reg c0_reg;
    wire [3:0] s_comb;
    wire c4_comb;

    //launch tspc
    always @(posedge clk) begin
        if(reset) begin
            a_reg <= 4'b0000;
            b_reg <= 4'b0000;
            c0_reg <= 1'b0;
        end else begin
            a_reg <= in_a;
            b_reg <= in_b;
            c0_reg <= c0;
        end
    end

    //combinational adder circuit
    cla_adder cla4 (.a(a_reg),.b(b_reg),.c0(c0_reg),.s(s_comb),.c4(c4_comb));

    //capture tspc
    always @(posedge clk) begin
        if(reset) begin
            out_s <= 4'b0000;
            out_c4 <= 1'b0;
        end else begin
            out_s <= s_comb;
            out_c4 <= c4_comb;
        end
    end
endmodule


