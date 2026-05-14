`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.05.2026 15:58:50
// Design Name: 
// Module Name: id_stage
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


// ID Stage - Instruction Decode + Register File
// Reads rs1, rs2. Generates all control signals.
// Sign-extends immediate for all RV32I formats.

module id_stage (
    input  wire        clk,
    input  wire        rst,
    // From IF/ID register
    input  wire [31:0] instr,
    input  wire [31:0] pc,
    // Write-back port (from WB stage)
    input  wire        wb_reg_write,
    input  wire [4:0]  wb_rd,
    input  wire [31:0] wb_data,
    // Decoded outputs → ID/EX register
    output reg  [31:0] rs1_data, rs2_data,
    output reg  [31:0] imm,
    output reg  [4:0]  rs1, rs2, rd,
    output reg  [31:0] pc_out,
    // Control signals
    output reg         reg_write,
    output reg  [1:0]  wb_sel,     // 0=ALU, 1=MEM, 2=PC+4
    output reg         mem_read,
    output reg         mem_write,
    output reg  [3:0]  alu_op,
    output reg         alu_src,    // 0=rs2, 1=imm
    output reg         branch,
    output reg         jump        // JAL/JALR
);

    // 32 x 32-bit register file (x0 hardwired to 0)
    reg [31:0] regfile [0:31];
    integer i;
    initial for (i = 0; i < 32; i = i+1) regfile[i] = 0;

    // Synchronous write (WB stage)
    always @(posedge clk) begin
        if (wb_reg_write && wb_rd != 5'b0)
            regfile[wb_rd] <= wb_data;
    end

    // Decode wires
    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];

    // ALU operation encoding
    // 0=ADD 1=SUB 2=AND 3=OR 4=XOR 5=SLL 6=SRL 7=SRA
    // 8=SLT 9=SLTU 10=LUI-pass 11=AUIPC-add
    localparam ADD=4'd0,SUB=4'd1,AND=4'd2,OR=4'd3,XOR=4'd4,
               SLL=4'd5,SRL=4'd6,SRA=4'd7,SLT=4'd8,SLTU=4'd9,
               LUIOP=4'd10;

    always @(*) begin
        // Defaults
        rs1 = instr[19:15]; rs2 = instr[24:20]; rd = instr[11:7];
        rs1_data = regfile[rs1]; rs2_data = regfile[rs2];
        pc_out   = pc;
        reg_write = 0; wb_sel = 2'd0; mem_read = 0;
        mem_write = 0; alu_src = 0; branch = 0; jump = 0;
        alu_op = ADD;
        imm = 32'b0;

        case (opcode)
            // R-type
            7'b0110011: begin
                reg_write = 1; wb_sel = 2'd0;
                case ({funct7[5], funct3})
                    4'b0000: alu_op = ADD;
                    4'b1000: alu_op = SUB;
                    4'b0111: alu_op = AND;
                    4'b0110: alu_op = OR;
                    4'b0100: alu_op = XOR;
                    4'b0001: alu_op = SLL;
                    4'b0101: alu_op = SRL;
                    4'b1101: alu_op = SRA;
                    4'b0010: alu_op = SLT;
                    4'b0011: alu_op = SLTU;
                    default: alu_op = ADD;
                endcase
            end
            // I-type ALU
            7'b0010011: begin
                reg_write = 1; alu_src = 1; wb_sel = 2'd0;
                imm = {{20{instr[31]}}, instr[31:20]};
                case (funct3)
                    3'b000: alu_op = ADD;
                    3'b111: alu_op = AND;
                    3'b110: alu_op = OR;
                    3'b100: alu_op = XOR;
                    3'b001: alu_op = SLL;
                    3'b010: alu_op = SLT;
                    3'b011: alu_op = SLTU;
                    3'b101: alu_op = instr[30] ? SRA : SRL;
                    default: alu_op = ADD;
                endcase
            end
            // Load
            7'b0000011: begin
                reg_write = 1; alu_src = 1; mem_read = 1; wb_sel = 2'd1;
                imm = {{20{instr[31]}}, instr[31:20]};
                alu_op = ADD;
            end
            // Store
            7'b0100011: begin
                alu_src = 1; mem_write = 1;
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
                alu_op = ADD;
            end
            // Branch
            7'b1100011: begin
                branch = 1;
                imm = {{19{instr[31]}}, instr[31], instr[7],
                       instr[30:25], instr[11:8], 1'b0};
            end
            // JAL
            7'b1101111: begin
                reg_write = 1; jump = 1; wb_sel = 2'd2;
                imm = {{11{instr[31]}}, instr[31], instr[19:12],
                       instr[20], instr[30:21], 1'b0};
            end
            // JALR
            7'b1100111: begin
                reg_write = 1; jump = 1; alu_src = 1; wb_sel = 2'd2;
                imm = {{20{instr[31]}}, instr[31:20]};
                alu_op = ADD;
            end
            // LUI
            7'b0110111: begin
                reg_write = 1; wb_sel = 2'd0; alu_op = LUIOP;
                imm = {instr[31:12], 12'b0};
            end
            // AUIPC
            7'b0010111: begin
                reg_write = 1; wb_sel = 2'd0; alu_op = ADD; alu_src = 1;
                imm = {instr[31:12], 12'b0};
                rs1_data = pc; // base = current PC
            end
        endcase
    end

endmodule