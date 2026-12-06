`timescale 1ns/1ps

module tb_simd_pmod_top;
    reg clk = 0;
    reg reset = 1;
    reg c0_button = 0;
    reg auto_c0 = 0;
    reg simd_mode = 0;
    reg [7:0] in_a = 0, in_b = 0;

    wire [7:0] pmod_out_s, board_out_s;
    wire pmod_out_c4, pmod_out_c8;
    wire board_out_c4, board_out_c8;
    wire [7:0] pmod_only_a, board_pmod_a;

    simd_pipeline_pmod u_pmod (
        .clk(clk), .reset(reset), .in_a(in_a), .in_b(in_b),
        .c0(c0_button), .simd_mode(simd_mode),
        .out_s(pmod_out_s), .out_c4(pmod_out_c4), .out_c8(pmod_out_c8),
        .pmod_a(pmod_only_a)
    );

    simd_pipeline_board u_board (
        .clk(clk), .reset(reset), .c0_button(c0_button), .auto_c0(auto_c0),
        .simd_mode(simd_mode), .in_a(in_a), .in_b(in_b),
        .out_s(board_out_s), .out_c4(board_out_c4), .out_c8(board_out_c8),
        .pmod_a(board_pmod_a)
    );

    always #5 clk = ~clk;

    task check_simd_case;
        input [7:0] a_val, b_val;
        input c0_val, mode_val;
        input [7:0] exp_s;
        input exp_c4, exp_c8;
        reg [7:0] exp_pmod;
        begin
            @(negedge clk);
            in_a = a_val;
            in_b = b_val;
            c0_button = c0_val;
            simd_mode = mode_val;

            repeat (2) @(posedge clk);
            #1;
            if (pmod_out_s !== exp_s || pmod_out_c4 !== exp_c4 || pmod_out_c8 !== exp_c8)
                $fatal(1, "simd_pmod mismatch: expected %b_%b_%h, got %b_%b_%h",
                       exp_c8, exp_c4, exp_s, pmod_out_c8, pmod_out_c4, pmod_out_s);

            exp_pmod = {c0_val, mode_val, exp_c8, exp_c4, exp_s[7], exp_s[4], exp_s[3], exp_s[0]};
            if (pmod_only_a !== exp_pmod)
                $fatal(1, "simd pmod_a mapping mismatch: expected %b, got %b",
                       exp_pmod, pmod_only_a);
        end
    endtask

    initial begin
        repeat (3) @(posedge clk);
        #1;
        if (pmod_out_s !== 8'h00 || board_out_s !== 8'h00)
            $fatal(1, "Reset failed");

        @(negedge clk);
        reset = 0;
        repeat (3) @(posedge clk);

        check_simd_case(8'hFF, 8'h00, 1'b0, 1'b0, 8'hFF, 1'b0, 1'b0);
        check_simd_case(8'hFF, 8'h00, 1'b1, 1'b0, 8'h00, 1'b1, 1'b1);

        check_simd_case(8'hFF, 8'h00, 1'b1, 1'b1, 8'hF0, 1'b1, 1'b0);
        check_simd_case(8'h95, 8'h86, 1'b1, 1'b1, 8'h1C, 1'b0, 1'b1);

        @(negedge clk);
        in_a = 8'hFF;
        in_b = 8'h00;
        c0_button = 1'b1;
        simd_mode = 1'b1;
        repeat (4) @(posedge clk);
        #1;
        if (board_out_s !== 8'hF0 || board_out_c4 !== 1'b1 || board_out_c8 !== 1'b0)
            $fatal(1, "simd_pipeline_board mismatch: s=%h c4=%b c8=%b",
                   board_out_s, board_out_c4, board_out_c8);

        $display("PASS: tb_simd_pmod_top");
        $finish;
    end
endmodule
