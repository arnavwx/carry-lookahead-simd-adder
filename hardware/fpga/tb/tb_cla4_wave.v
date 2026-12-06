`timescale 1ns/1ps

module tb_cla4_wave;
    reg clk = 0;
    reg reset = 1;
    reg [3:0] in_a = 0, in_b = 0;
    reg c0 = 0;
    wire [3:0] out_s;
    wire out_c4;
    reg [4:0] expected = 0;

    cla_pipeline dut (
        .clk(clk), .reset(reset), .in_a(in_a), .in_b(in_b),
        .c0(c0), .out_s(out_s), .out_c4(out_c4)
    );

    always #5 clk = ~clk;

    task apply_vector;
        input [3:0] next_a, next_b;
        input next_c0;
        begin
            @(negedge clk);
            reset = 0;
            in_a = next_a;
            in_b = next_b;
            c0 = next_c0;

            @(posedge clk);
            #1;
            if ({out_c4, out_s} !== expected)
                $fatal(1, "At %0t: expected %h, got %h",
                       $time, expected, {out_c4, out_s});
            expected = {1'b0, in_a} + {1'b0, in_b} + c0;
        end
    endtask

    initial begin
        $dumpfile("cla4_wave.vcd");
        $dumpvars(0, tb_cla4_wave);

        @(posedge clk);
        #1;
        if ({out_c4, out_s} !== 5'h00)
            $fatal(1, "Reset failed");

        apply_vector(4'h3, 4'h4, 1'b0);
        apply_vector(4'h3, 4'h4, 1'b1);
        apply_vector(4'h6, 4'h9, 1'b0);
        apply_vector(4'h6, 4'h9, 1'b1);
        apply_vector(4'hF, 4'h0, 1'b0);
        apply_vector(4'hF, 4'h0, 1'b1);
        apply_vector(4'h5, 4'h0, 1'b0);
        apply_vector(4'h5, 4'h0, 1'b1);
        apply_vector(4'hB, 4'h5, 1'b0);
        apply_vector(4'hB, 4'h5, 1'b1);
        apply_vector(4'h0, 4'h0, 1'b0);
        @(posedge clk);
        #1;
        if ({out_c4, out_s} !== expected)
            $fatal(1, "At %0t: expected %h, got %h",
                   $time, expected, {out_c4, out_s});

        $display("PASS: tb_cla4_wave");
        $finish;
    end
endmodule
