`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.05.2026 16:01:40
// Design Name: 
// Module Name: forwarding_unit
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


// Forwarding Unit
// Resolves RAW hazards without stalling by forwarding results
// from EX/MEM or MEM/WB back to EX stage inputs.
//
// Priority: EX/MEM forwarding takes precedence over MEM/WB.
// fwd_sel encoding: 00=use ID/EX (no forward), 01=use EX/MEM, 10=use MEM/WB

module forwarding_unit (
    // EX/MEM pipeline register
    input  wire        ex_mem_reg_write,
    input  wire [4:0]  ex_mem_rd,
    // MEM/WB pipeline register
    input  wire        mem_wb_reg_write,
    input  wire [4:0]  mem_wb_rd,
    // Source registers of instruction currently in EX
    input  wire [4:0]  id_ex_rs1,
    input  wire [4:0]  id_ex_rs2,
    // Forwarding select outputs
    output reg  [1:0]  fwd_a_sel,
    output reg  [1:0]  fwd_b_sel
);

    always @(*) begin
        // Forward A (rs1)
        if (ex_mem_reg_write && (ex_mem_rd != 5'b0) &&
            (ex_mem_rd == id_ex_rs1))
            fwd_a_sel = 2'b01;
        else if (mem_wb_reg_write && (mem_wb_rd != 5'b0) &&
                 (mem_wb_rd == id_ex_rs1))
            fwd_a_sel = 2'b10;
        else
            fwd_a_sel = 2'b00;

        // Forward B (rs2)
        if (ex_mem_reg_write && (ex_mem_rd != 5'b0) &&
            (ex_mem_rd == id_ex_rs2))
            fwd_b_sel = 2'b01;
        else if (mem_wb_reg_write && (mem_wb_rd != 5'b0) &&
                 (mem_wb_rd == id_ex_rs2))
            fwd_b_sel = 2'b10;
        else
            fwd_b_sel = 2'b00;
    end

endmodule
