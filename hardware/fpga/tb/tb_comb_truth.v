`timescale 1ns/1ps

module tb_comb_truth;
    reg [7:0] a = 0, b = 0;
    reg c0 = 0, simd_mode = 0;
    wire [3:0] s4;
    wire c4;
    wire [7:0] s8;
    wire c4_simd,c8_simd;
    reg [4:0] low_sum, high_sum;
    reg [8:0] full_sum;
    reg [9:0] expected;
    integer ia, ib, carry, mode;

    cla_adder u_cla (.a(a[3:0]),.b(b[3:0]),.c0(c0),.s(s4),.c4(c4));
    simd_cla8 u_simd (.a(a),.b(b),.c0(c0),.simd_mode(simd_mode),.s(s8),.c4(c4_simd),.c8(c8_simd));

    initial begin
        for (ia = 0; ia < 16; ia = ia + 1)
            for (ib = 0; ib < 16; ib = ib + 1)
                for (carry = 0; carry < 2; carry = carry + 1) begin
                    a = ia[7:0];
                    b = ib[7:0];
                    c0 = carry[0];
                    #1;
                    low_sum = {1'b0, a[3:0]} + {1'b0, b[3:0]} + c0;
                    if ({c4, s4} !== low_sum)
                        $fatal(1, "CLA a=%h b=%h c0=%b: expected %h, got %h",
                               a, b, c0, low_sum, {c4, s4});
                end
        $display("PASS: standalone cla_adder, 512 exhaustive vectors");

        for (mode = 0; mode < 2; mode = mode + 1)
            for (ia = 0; ia < 256; ia = ia + 1)
                for (ib = 0; ib < 256; ib = ib + 1)
                    for (carry = 0; carry < 2; carry = carry + 1) begin
                        a = ia[7:0];
                        b = ib[7:0];
                        c0 = carry[0];
                        simd_mode = mode[0];
                        #1;
                        low_sum = {1'b0, a[3:0]} + {1'b0, b[3:0]} + c0;
                        if (simd_mode) begin
                            high_sum = {1'b0, a[7:4]} + {1'b0, b[7:4]};
                            expected = {high_sum[4], low_sum[4], high_sum[3:0], low_sum[3:0]};
                        end else begin
                            full_sum = {1'b0, a} + {1'b0, b} + c0;
                            expected = {full_sum[8], low_sum[4], full_sum[7:0]};
                        end
                        if ({c8_simd, c4_simd, s8} !== expected)
                            $fatal(1, "SIMD a=%h b=%h c0=%b mode=%b: expected %h, got %h",
                                   a, b, c0, simd_mode, expected, {c8_simd, c4_simd, s8});
                    end
        $display("PASS: standalone simd_cla8, 262144 exhaustive vectors");
        $finish;
    end
endmodule
