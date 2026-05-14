`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.05.2026 16:00:39
// Design Name: 
// Module Name: wb_stage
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

// WB Stage - Write-back
// Selects what gets written back to the register file:
//   wb_sel 0 = ALU result
//   wb_sel 1 = memory read data
//   wb_sel 2 = PC+4 (for JAL/JALR link)

module wb_stage (
    input  wire [1:0]  wb_sel,
    input  wire [31:0] alu_result,
    input  wire [31:0] mem_data,
    input  wire [31:0] pc_plus4,
    output reg  [31:0] wb_data
);

    always @(*) begin
        case (wb_sel)
            2'd0:    wb_data = alu_result;
            2'd1:    wb_data = mem_data;
            2'd2:    wb_data = pc_plus4;
            default: wb_data = alu_result;
        endcase
    end

endmodule
