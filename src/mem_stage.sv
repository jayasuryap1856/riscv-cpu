`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.05.2026 15:59:55
// Design Name: 
// Module Name: mem_stage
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


// MEM Stage - Data memory access
// Supports byte (LB/SB), halfword (LH/SH), word (LW/SW)
// with sign extension on loads.

module mem_stage (
    input  wire        clk,
    input  wire        rst,
    input  wire        mem_read,
    input  wire        mem_write,
    input  wire [2:0]  funct3,
    input  wire [31:0] alu_result,   // memory address
    input  wire [31:0] rs2_data,     // store data
    output reg  [31:0] read_data
);

    // Data memory - 256 words (1 KB)
    reg [31:0] dmem [0:255];
    integer i;
    initial for (i = 0; i < 256; i = i+1) dmem[i] = 32'b0;

    wire [7:0]  addr_idx = alu_result[9:2];  // word index
    wire [1:0]  byte_off = alu_result[1:0];

    // Synchronous write
    always @(posedge clk) begin
        if (mem_write) begin
            case (funct3)
                3'b000: begin // SB
                    case (byte_off)
                        2'b00: dmem[addr_idx][7:0]   <= rs2_data[7:0];
                        2'b01: dmem[addr_idx][15:8]  <= rs2_data[7:0];
                        2'b10: dmem[addr_idx][23:16] <= rs2_data[7:0];
                        2'b11: dmem[addr_idx][31:24] <= rs2_data[7:0];
                    endcase
                end
                3'b001: begin // SH
                    case (byte_off[1])
                        1'b0: dmem[addr_idx][15:0]  <= rs2_data[15:0];
                        1'b1: dmem[addr_idx][31:16] <= rs2_data[15:0];
                    endcase
                end
                3'b010: dmem[addr_idx] <= rs2_data; // SW
            endcase
        end
    end

    // Combinational read with sign extension
    always @(*) begin
        read_data = 32'b0;
        if (mem_read) begin
            case (funct3)
                3'b000: begin // LB
                    case (byte_off)
                        2'b00: read_data = {{24{dmem[addr_idx][7]}},  dmem[addr_idx][7:0]};
                        2'b01: read_data = {{24{dmem[addr_idx][15]}}, dmem[addr_idx][15:8]};
                        2'b10: read_data = {{24{dmem[addr_idx][23]}}, dmem[addr_idx][23:16]};
                        2'b11: read_data = {{24{dmem[addr_idx][31]}}, dmem[addr_idx][31:24]};
                    endcase
                end
                3'b001: begin // LH
                    case (byte_off[1])
                        1'b0: read_data = {{16{dmem[addr_idx][15]}}, dmem[addr_idx][15:0]};
                        1'b1: read_data = {{16{dmem[addr_idx][31]}}, dmem[addr_idx][31:16]};
                    endcase
                end
                3'b010: read_data = dmem[addr_idx]; // LW
                3'b100: begin // LBU
                    case (byte_off)
                        2'b00: read_data = {24'b0, dmem[addr_idx][7:0]};
                        2'b01: read_data = {24'b0, dmem[addr_idx][15:8]};
                        2'b10: read_data = {24'b0, dmem[addr_idx][23:16]};
                        2'b11: read_data = {24'b0, dmem[addr_idx][31:24]};
                    endcase
                end
                3'b101: begin // LHU
                    case (byte_off[1])
                        1'b0: read_data = {16'b0, dmem[addr_idx][15:0]};
                        1'b1: read_data = {16'b0, dmem[addr_idx][31:16]};
                    endcase
                end
                default: read_data = 32'b0;
            endcase
        end
    end

endmodule
