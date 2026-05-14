module if_stage (
    input  wire        clk,
    input  wire        rst,
    input  wire        stall,
    input  wire        branch_taken,
    input  wire [31:0] branch_target,
    output reg  [31:0] pc_out,
    output wire [31:0] instr_out
);

    reg [31:0] imem [0:255];

    initial begin
        imem[0]  = 32'h00300093; // addi x1,  x0, 3
        imem[1]  = 32'h00b00113; // addi x2,  x0, 11
        imem[2]  = 32'h00c00193; // addi x3,  x0, 12
        imem[3]  = 32'h01600213; // addi x4,  x0, 22
        imem[4]  = 32'h01900293; // addi x5,  x0, 25
        imem[5]  = 32'h02d00313; // addi x6,  x0, 45
        imem[6]  = 32'h04000393; // addi x7,  x0, 64
        imem[7]  = 32'h05a00413; // addi x8,  x0, 90
        imem[8]  = 32'h00000493; // addi x9,  x0, 0
        imem[9]  = 32'h0014a023; // sw   x1,  0(x9)
        imem[10] = 32'h0024a223; // sw   x2,  4(x9)
        imem[11] = 32'h0034a423; // sw   x3,  8(x9)
        imem[12] = 32'h0044a623; // sw   x4,  12(x9)
        imem[13] = 32'h0054a823; // sw   x5,  16(x9)
        imem[14] = 32'h0064aa23; // sw   x6,  20(x9)
        imem[15] = 32'h0074ac23; // sw   x7,  24(x9)
        imem[16] = 32'h0084ae23; // sw   x8,  28(x9)
        imem[17] = 32'h00000063; // beq  x0,  x0, 0 (halt)
    end

    reg [31:0] pc;

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 32'h0000_0000;
        else if (branch_taken)
            pc <= branch_target;
        else if (!stall)
            pc <= pc + 4;
    end

    assign instr_out = imem[pc[9:2]];
    always @(*) pc_out = pc;

endmodule