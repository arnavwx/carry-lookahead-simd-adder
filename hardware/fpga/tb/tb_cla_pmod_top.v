`timescale 1ns/1ps

module tb_cla_pmod_top;
    reg clk = 0;
    reg reset = 1;
    reg c0_button = 0;
    reg auto_c0 = 0;
    reg [3:0] in_a = 0, in_b = 0;

    wire [3:0] pmod_out_s, board_out_s;
    wire pmod_out_c4, board_out_c4;
    wire [5:0] pmod_only_a, board_pmod_a;

    cla_pipeline_pmod u_pmod (
        .clk(clk), .reset(reset), .in_a(in_a), .in_b(in_b),
        .c0(c0_button), .out_s(pmod_out_s), .out_c4(pmod_out_c4),
        .pmod_a(pmod_only_a)
    );

    cla_pipeline_board u_board (
        .clk(clk), .reset(reset), .c0_button(c0_button), .auto_c0(auto_c0),
        .in_a(in_a), .in_b(in_b), .out_s(board_out_s), .out_c4(board_out_c4),
        .pmod_a(board_pmod_a)
    );

    always #5 clk = ~clk;

    task check_pmod_case;
        input [3:0] a_val, b_val;
        input c0_val;
        input [3:0] exp_s;
        input exp_c4;
        begin
            @(negedge clk);
            in_a = a_val;
            in_b = b_val;
            c0_button = c0_val;

            repeat (2) @(posedge clk);
            #1;
            if (pmod_out_s !== exp_s || pmod_out_c4 !== exp_c4)
                $fatal(1, "pmod_top mismatch: expected %b_%h, got %b_%h",
                       exp_c4, exp_s, pmod_out_c4, pmod_out_s);
            if (pmod_only_a !== {c0_val, exp_c4, exp_s})
                $fatal(1, "pmod_a mapping mismatch: expected %b, got %b",
                       {c0_val, exp_c4, exp_s}, pmod_only_a);
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        #1;
        if (pmod_out_s !== 4'h0 || board_out_s !== 4'h0)
            $fatal(1, "Reset failed");

        @(negedge clk);
        reset = 0;
        repeat (3) @(posedge clk);

        check_pmod_case(4'h3, 4'h4, 1'b0, 4'h7, 1'b0);
        check_pmod_case(4'h3, 4'h4, 1'b1, 4'h8, 1'b0);
        check_pmod_case(4'hF, 4'h0, 1'b1, 4'h0, 1'b1);
        check_pmod_case(4'hA, 4'h5, 1'b0, 4'hF, 1'b0);

        @(negedge clk);
        in_a = 4'hF;
        in_b = 4'h0;
        c0_button = 1'b1;
        repeat (4) @(posedge clk);
        #1;
        if (board_out_s !== 4'h0 || board_out_c4 !== 1'b1 || board_pmod_a !== 6'b11_0000)
            $fatal(1, "cla_pipeline_board mismatch: s=%h c4=%b pmod=%b",
                   board_out_s, board_out_c4, board_pmod_a);

        $display("PASS: tb_cla_pmod_top");
        $finish;
    end
endmodule
