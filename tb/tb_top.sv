`timescale 1ns/1ps

module tb_top;

    reg clk, rst;

    top DUT (.clk(clk), .rst(rst));

    always #5 clk = ~clk;

    task load_program;
        $display("Program hardcoded in if_stage - no hex file needed");
    endtask

    task load_data;
        DUT.MEM.dmem[0] = 32'd0;
        DUT.MEM.dmem[1] = 32'd0;
        DUT.MEM.dmem[2] = 32'd0;
        DUT.MEM.dmem[3] = 32'd0;
        DUT.MEM.dmem[4] = 32'd0;
        DUT.MEM.dmem[5] = 32'd0;
        DUT.MEM.dmem[6] = 32'd0;
        DUT.MEM.dmem[7] = 32'd0;
    endtask

    integer pass;

    task check_result;
        integer k;
        reg [31:0] expected [0:7];
        begin
            expected[0] = 32'd3;
            expected[1] = 32'd11;
            expected[2] = 32'd12;
            expected[3] = 32'd22;
            expected[4] = 32'd25;
            expected[5] = 32'd45;
            expected[6] = 32'd64;
            expected[7] = 32'd90;
            pass = 1;
            $display("\n── Memory output ──");
            for (k = 0; k < 8; k = k+1) begin
                $display("  dmem[%0d] = %0d (expected %0d)",
                          k, DUT.MEM.dmem[k], expected[k]);
                if (DUT.MEM.dmem[k] != expected[k]) pass = 0;
            end
            if (pass) $display("\n  PASS - CPU correctly wrote all values");
            else       $display("\n  FAIL - mismatch detected");
        end
    endtask

    initial begin
        clk = 0; rst = 1;
        @(posedge clk); @(posedge clk);
        rst = 0;

        load_program;
        load_data;

        repeat(80) @(posedge clk);

        check_result;
        $finish;
    end

    integer cycle_count;
    initial cycle_count = 0;

    always @(posedge clk) begin
        if (!rst) begin
            cycle_count <= cycle_count + 1;
            if (cycle_count > 500) begin
                $display("WATCHDOG: exceeded 500 cycles");
                $finish;
            end
        end else
            cycle_count <= 0;
    end

endmodule