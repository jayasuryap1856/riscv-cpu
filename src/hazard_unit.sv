`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.05.2026 16:01:08
// Design Name: 
// Module Name: hazard_unit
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


// Hazard Detection Unit
// Detects load-use data hazards (1-cycle stall required).
// On stall: freezes IF/ID and PC, flushes ID/EX (inserts NOP bubble).

module hazard_unit (
    input  wire        id_ex_mem_read,  // load instruction in EX
    input  wire [4:0]  id_ex_rd,        // destination of load in EX
    input  wire [4:0]  if_id_rs1,       // source regs of instruction in ID
    input  wire [4:0]  if_id_rs2,
    output reg         stall,           // freeze PC + IF/ID
    output reg         id_ex_flush      // insert NOP into ID/EX
);

    always @(*) begin
        if (id_ex_mem_read &&
           ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2)) &&
            id_ex_rd != 5'b0) begin
            stall       = 1'b1;
            id_ex_flush = 1'b1;
        end else begin
            stall       = 1'b0;
            id_ex_flush = 1'b0;
        end
    end

endmodule
