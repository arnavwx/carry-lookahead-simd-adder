`timescale 1ns/1ps

module tb_cla4;
    reg clk = 0;
    reg reset = 1;
    reg [3:0] in_a = 0, in_b = 0;
    reg c0 = 0;
    wire [3:0] out_s;
    wire out_c4;
    reg [4:0] expected = 0;
    integer a, b, carry;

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
        @(posedge clk);
        #1;
        if ({out_c4, out_s} !== 5'h00)
            $fatal(1, "Reset failed");

        apply_vector(4'hF, 4'h0, 1'b0);
        apply_vector(4'hF, 4'h0, 1'b1);
        apply_vector(4'hF, 4'h0, 1'b0);
        apply_vector(4'h3, 4'h5, 1'b0);

        for (a = 0; a < 16; a = a + 1)
            for (b = 0; b < 16; b = b + 1)
                for (carry = 0; carry < 2; carry = carry + 1)
                    apply_vector(a[3:0], b[3:0], carry[0]);

        apply_vector(4'h0, 4'h0, 1'b0);
        $display("PASS: tb_cla4, directed cases and 512 exhaustive vectors");
        $finish;
    end
endmodule
