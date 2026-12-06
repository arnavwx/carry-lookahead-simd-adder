`timescale 1ns/1ps

module tb_simd_cla8_wave;
    reg clk = 0;
    reg reset = 1;
    reg [7:0] in_a = 0, in_b = 0;
    reg c0 = 0, simd_mode = 0;
    wire [7:0] out_s;
    wire out_c4, out_c8;
    reg [9:0] expected = 0;

    simd_pipeline dut (
        .clk(clk), .reset(reset), .in_a(in_a), .in_b(in_b),
        .c0(c0), .simd_mode(simd_mode), .out_s(out_s),
        .out_c4(out_c4), .out_c8(out_c8)
    );

    always #5 clk = ~clk;

    task apply_vector;
        input [7:0] next_a, next_b;
        input next_c0, next_mode;
        reg [4:0] low_sum, high_sum;
        reg [8:0] full_sum;
        begin
            @(negedge clk);
            reset = 0;
            in_a = next_a;
            in_b = next_b;
            c0 = next_c0;
            simd_mode = next_mode;

            @(posedge clk);
            #1;
            if ({out_c8, out_c4, out_s} !== expected)
                $fatal(1, "At %0t: expected %h, got %h",
                       $time, expected, {out_c8, out_c4, out_s});

            low_sum = {1'b0, in_a[3:0]} + {1'b0, in_b[3:0]} + c0;
            if (simd_mode) begin
                high_sum = {1'b0, in_a[7:4]} + {1'b0, in_b[7:4]};
                expected = {high_sum[4], low_sum[4], high_sum[3:0], low_sum[3:0]};
            end else begin
                full_sum = {1'b0, in_a} + {1'b0, in_b} + c0;
                expected = {full_sum[8], low_sum[4], full_sum[7:0]};
            end
        end
    endtask

    initial begin
        $dumpfile("simd_cla8_wave.vcd");
        $dumpvars(0, tb_simd_cla8_wave);

        @(posedge clk);
        #1;
        if ({out_c8, out_c4, out_s} !== 10'h000)
            $fatal(1, "Reset failed");

        apply_vector(8'hFF, 8'h00, 1'b0, 1'b0);
        apply_vector(8'hFF, 8'h00, 1'b1, 1'b0);
        apply_vector(8'hFF, 8'h00, 1'b0, 1'b1);
        apply_vector(8'hFF, 8'h00, 1'b1, 1'b1);
        apply_vector(8'hF0, 8'h10, 1'b0, 1'b1);
        apply_vector(8'hF0, 8'h10, 1'b1, 1'b1);
        apply_vector(8'h66, 8'h99, 1'b1, 1'b0);
        apply_vector(8'h66, 8'h99, 1'b1, 1'b1);
        apply_vector(8'h95, 8'h86, 1'b1, 1'b1);
        apply_vector(8'h00, 8'h00, 1'b0, 1'b0);
        @(posedge clk);
        #1;
        if ({out_c8, out_c4, out_s} !== expected)
            $fatal(1, "At %0t: expected %h, got %h",
                   $time, expected, {out_c8, out_c4, out_s});

        $display("PASS: tb_simd_cla8_wave");
        $finish;
    end
endmodule
