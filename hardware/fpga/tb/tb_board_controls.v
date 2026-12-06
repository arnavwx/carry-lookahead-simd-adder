`timescale 1ns/1ps

module tb_board_controls;
    reg clk = 0;
    reg reset = 1;
    reg c0_button = 0;
    reg auto_c0 = 0;
    reg simd_mode = 0;
    wire [3:0] cla_s;
    wire cla_c4;
    wire [5:0] cla_pmod;
    wire [7:0] simd_s, simd_pmod;
    wire simd_c4, simd_c8;

    cla_pipeline_board u_cla (
        .clk(clk), .reset(reset), .c0_button(c0_button), .auto_c0(auto_c0),
        .in_a(4'hF), .in_b(4'h0), .out_s(cla_s), .out_c4(cla_c4), .pmod_a(cla_pmod)
    );

    simd_pipeline_board u_simd (
        .clk(clk), .reset(reset), .c0_button(c0_button), .auto_c0(auto_c0), .simd_mode(simd_mode),
        .in_a(8'hFF), .in_b(8'h00), .out_s(simd_s), .out_c4(simd_c4), .out_c8(simd_c8), .pmod_a(simd_pmod)
    );

    always #5 clk = ~clk;

    task wait_edges;
        input integer count;
        begin
            repeat (count) @(posedge clk);
            #1;
        end
    endtask

    initial begin
        wait_edges(4);
        if ({cla_c4, cla_s, simd_c8, simd_c4, simd_s} !== 15'h0000)
            $fatal(1, "Startup reset failed");

        @(negedge clk);
        reset = 0;
        c0_button = 1;
        wait_edges(4);
        if (cla_pmod !== 6'b110000 || simd_pmod !== 8'b10110000)
            $fatal(1, "Manual carry failed in coupled mode");

        @(negedge clk);
        simd_mode = 1;
        wait_edges(2);
        if (simd_pmod !== 8'b11110000)
            $fatal(1, "Mode synchronizer latency failed");
        wait_edges(1);
        if ({simd_c8, simd_c4, simd_s} !== 10'b11_00000000)
            $fatal(1, "Output changed on the mode launch edge");
        wait_edges(1);
        if (simd_pmod !== 8'b11011100 || simd_s !== 8'hF0)
            $fatal(1, "Mode capture or lane isolation failed");

        @(negedge clk);
        auto_c0 = 1;
        wait_edges(2);
        if (cla_pmod[5] !== 1'b0 || simd_pmod[7] !== 1'b0)
            $fatal(1, "Auto mode did not override manual carry");
        wait_edges(49999);
        if (cla_pmod[5] !== 1'b0 || simd_pmod[7] !== 1'b0)
            $fatal(1, "Auto carry toggled early");
        wait_edges(1);
        if (cla_pmod[5] !== 1'b1 || simd_pmod[7] !== 1'b1)
            $fatal(1, "Auto carry rising edge missing");
        wait_edges(2);
        if ({cla_c4, cla_s} !== 5'h10 || {simd_c8, simd_c4, simd_s} !== 10'h1F0)
            $fatal(1, "Auto carry did not reach output pipeline");
        wait_edges(49997);
        if (cla_pmod[5] !== 1'b1 || simd_pmod[7] !== 1'b1)
            $fatal(1, "Auto carry fell early");
        wait_edges(1);
        if (cla_pmod[5] !== 1'b0 || simd_pmod[7] !== 1'b0)
            $fatal(1, "Auto carry falling edge missing");

        @(negedge clk);
        reset = 1;
        auto_c0 = 0;
        wait_edges(2);
        if (cla_s !== 4'hF || simd_s !== 8'hFF)
            $fatal(1, "Reset propagated before its sampling edge");
        wait_edges(1);
        if ({cla_c4, cla_s, simd_c8, simd_c4, simd_s} !== 15'h0000)
            $fatal(1, "Reset during activity failed");

        $display("PASS: board synchronizers, mode launch/capture, auto carry and active reset");
        $finish;
    end
endmodule
