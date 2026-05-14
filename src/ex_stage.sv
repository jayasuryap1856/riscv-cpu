`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.05.2026 15:59:23
// Design Name: 
// Module Name: ex_stage
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


// EX Stage - ALU execution + branch resolution
// Computes ALU result. Resolves branch condition and target.
// Forwarded values from MEM/WB replace stale rs1/rs2 when needed.

module ex_stage (
    // From ID/EX register
    input  wire [31:0] rs1_data, rs2_data,
    input  wire [31:0] imm,
    input  wire [31:0] pc,
    input  wire [4:0]  rs1, rs2, rd,
    input  wire [3:0]  alu_op,
    input  wire        alu_src,
    input  wire        branch,
    input  wire        jump,
    input  wire [2:0]  funct3,
    // Forwarded values (from forwarding unit)
    input  wire [31:0] fwd_mem_val,   // EX/MEM ALU result
    input  wire [31:0] fwd_wb_val,    // MEM/WB write data
    input  wire [1:0]  fwd_a_sel,     // 00=ID 01=MEM 10=WB
    input  wire [1:0]  fwd_b_sel,
    // Outputs → EX/MEM register
    output reg  [31:0] alu_result,
    output reg  [31:0] rs2_out,       // forwarded rs2 for stores
    output wire        branch_taken,
    output wire [31:0] branch_target
);

    // Forwarding MUXes
    reg [31:0] op_a, op_b_reg, op_b;

    always @(*) begin
        case (fwd_a_sel)
            2'b01:   op_a = fwd_mem_val;
            2'b10:   op_a = fwd_wb_val;
            default: op_a = rs1_data;
        endcase
        case (fwd_b_sel)
            2'b01:   op_b_reg = fwd_mem_val;
            2'b10:   op_b_reg = fwd_wb_val;
            default: op_b_reg = rs2_data;
        endcase
        op_b     = alu_src ? imm : op_b_reg;
        rs2_out  = op_b_reg; // raw rs2 (for SW)
    end

    // ALU
    always @(*) begin
        case (alu_op)
            4'd0:  alu_result = op_a + op_b;                         // ADD
            4'd1:  alu_result = op_a - op_b;                         // SUB
            4'd2:  alu_result = op_a & op_b;                         // AND
            4'd3:  alu_result = op_a | op_b;                         // OR
            4'd4:  alu_result = op_a ^ op_b;                         // XOR
            4'd5:  alu_result = op_a << op_b[4:0];                   // SLL
            4'd6:  alu_result = op_a >> op_b[4:0];                   // SRL
            4'd7:  alu_result = $signed(op_a) >>> op_b[4:0];         // SRA
            4'd8:  alu_result = ($signed(op_a) < $signed(op_b)) ? 1 : 0; // SLT
            4'd9:  alu_result = (op_a < op_b) ? 1 : 0;              // SLTU
            4'd10: alu_result = op_b;                                 // LUI pass-through
            default: alu_result = 32'b0;
        endcase
    end

    // Branch condition
    reg branch_cond;
    always @(*) begin
        case (funct3)
            3'b000: branch_cond = (op_a == op_b_reg);                        // BEQ
            3'b001: branch_cond = (op_a != op_b_reg);                        // BNE
            3'b100: branch_cond = ($signed(op_a) < $signed(op_b_reg));       // BLT
            3'b101: branch_cond = ($signed(op_a) >= $signed(op_b_reg));      // BGE
            3'b110: branch_cond = (op_a < op_b_reg);                         // BLTU
            3'b111: branch_cond = (op_a >= op_b_reg);                        // BGEU
            default: branch_cond = 1'b0;
        endcase
    end

    assign branch_taken  = (branch & branch_cond) | jump;
    assign branch_target = jump ? alu_result : (pc + imm);

endmodule
