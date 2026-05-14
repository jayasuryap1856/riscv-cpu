`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.05.2026 16:02:12
// Design Name: 
// Module Name: top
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


// top.v - RV32I 5-stage pipelined CPU
// Instantiates all stages, pipeline registers, hazard unit, forwarding unit.

module top (
    input wire clk,
    input wire rst
);

    // ─── IF stage wires ───────────────────────────────────────────
    wire [31:0] if_pc, if_instr;
    wire        branch_taken;
    wire [31:0] branch_target;
    wire        stall;

    // ─── IF/ID pipeline register ──────────────────────────────────
    reg [31:0] ifid_pc, ifid_instr;

    // ─── ID stage wires ───────────────────────────────────────────
    wire [31:0] id_rs1_data, id_rs2_data, id_imm, id_pc;
    wire [4:0]  id_rs1, id_rs2, id_rd;
    wire        id_reg_write, id_mem_read, id_mem_write;
    wire        id_alu_src, id_branch, id_jump;
    wire [1:0]  id_wb_sel;
    wire [3:0]  id_alu_op;

    // ─── ID/EX pipeline register ──────────────────────────────────
    reg [31:0] idex_rs1_data, idex_rs2_data, idex_imm, idex_pc;
    reg [4:0]  idex_rs1, idex_rs2, idex_rd;
    reg        idex_reg_write, idex_mem_read, idex_mem_write;
    reg        idex_alu_src, idex_branch, idex_jump;
    reg [1:0]  idex_wb_sel;
    reg [3:0]  idex_alu_op;
    reg [2:0]  idex_funct3;
    wire       id_ex_flush;

    // ─── EX stage wires ───────────────────────────────────────────
    wire [31:0] ex_alu_result, ex_rs2_out;
    wire [1:0]  fwd_a_sel, fwd_b_sel;

    // ─── EX/MEM pipeline register ─────────────────────────────────
    reg [31:0] exmem_alu_result, exmem_rs2_data, exmem_pc_plus4;
    reg [4:0]  exmem_rd;
    reg        exmem_reg_write, exmem_mem_read, exmem_mem_write;
    reg [1:0]  exmem_wb_sel;
    reg [2:0]  exmem_funct3;

    // ─── MEM stage wires ──────────────────────────────────────────
    wire [31:0] mem_read_data;

    // ─── MEM/WB pipeline register ─────────────────────────────────
    reg [31:0] memwb_alu_result, memwb_mem_data, memwb_pc_plus4;
    reg [4:0]  memwb_rd;
    reg        memwb_reg_write;
    reg [1:0]  memwb_wb_sel;

    // ─── WB stage wire ────────────────────────────────────────────
    wire [31:0] wb_data;

    // ═══════════════════════════════════════════════════════════════
    // Stage instantiations
    // ═══════════════════════════════════════════════════════════════

    if_stage IF (
        .clk(clk), .rst(rst),
        .stall(stall),
        .branch_taken(branch_taken),
        .branch_target(branch_target),
        .pc_out(if_pc),
        .instr_out(if_instr)
    );

    id_stage ID (
        .clk(clk), .rst(rst),
        .instr(ifid_instr), .pc(ifid_pc),
        .wb_reg_write(memwb_reg_write),
        .wb_rd(memwb_rd), .wb_data(wb_data),
        .rs1_data(id_rs1_data), .rs2_data(id_rs2_data),
        .imm(id_imm), .rs1(id_rs1), .rs2(id_rs2), .rd(id_rd),
        .pc_out(id_pc),
        .reg_write(id_reg_write), .wb_sel(id_wb_sel),
        .mem_read(id_mem_read), .mem_write(id_mem_write),
        .alu_op(id_alu_op), .alu_src(id_alu_src),
        .branch(id_branch), .jump(id_jump)
    );

    ex_stage EX (
        .rs1_data(idex_rs1_data), .rs2_data(idex_rs2_data),
        .imm(idex_imm), .pc(idex_pc),
        .rs1(idex_rs1), .rs2(idex_rs2), .rd(idex_rd),
        .alu_op(idex_alu_op), .alu_src(idex_alu_src),
        .branch(idex_branch), .jump(idex_jump),
        .funct3(idex_funct3),
        .fwd_mem_val(exmem_alu_result),
        .fwd_wb_val(wb_data),
        .fwd_a_sel(fwd_a_sel), .fwd_b_sel(fwd_b_sel),
        .alu_result(ex_alu_result), .rs2_out(ex_rs2_out),
        .branch_taken(branch_taken), .branch_target(branch_target)
    );

    mem_stage MEM (
        .clk(clk), .rst(rst),
        .mem_read(exmem_mem_read), .mem_write(exmem_mem_write),
        .funct3(exmem_funct3),
        .alu_result(exmem_alu_result),
        .rs2_data(exmem_rs2_data),
        .read_data(mem_read_data)
    );

    wb_stage WB (
        .wb_sel(memwb_wb_sel),
        .alu_result(memwb_alu_result),
        .mem_data(memwb_mem_data),
        .pc_plus4(memwb_pc_plus4),
        .wb_data(wb_data)
    );

    hazard_unit HZD (
        .id_ex_mem_read(idex_mem_read),
        .id_ex_rd(idex_rd),
        .if_id_rs1(id_rs1), .if_id_rs2(id_rs2),
        .stall(stall), .id_ex_flush(id_ex_flush)
    );

    forwarding_unit FWD (
        .ex_mem_reg_write(exmem_reg_write),
        .ex_mem_rd(exmem_rd),
        .mem_wb_reg_write(memwb_reg_write),
        .mem_wb_rd(memwb_rd),
        .id_ex_rs1(idex_rs1), .id_ex_rs2(idex_rs2),
        .fwd_a_sel(fwd_a_sel), .fwd_b_sel(fwd_b_sel)
    );

    // ═══════════════════════════════════════════════════════════════
    // Pipeline registers
    // ═══════════════════════════════════════════════════════════════

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            ifid_pc <= 0; ifid_instr <= 32'h0000_0013; // NOP
        end else if (branch_taken) begin
            ifid_instr <= 32'h0000_0013; // flush
        end else if (!stall) begin
            ifid_pc    <= if_pc;
            ifid_instr <= if_instr;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst || id_ex_flush || branch_taken) begin
            idex_rs1_data <= 0; idex_rs2_data <= 0; idex_imm <= 0;
            idex_pc <= 0; idex_rs1 <= 0; idex_rs2 <= 0; idex_rd <= 0;
            idex_reg_write <= 0; idex_wb_sel <= 0; idex_mem_read <= 0;
            idex_mem_write <= 0; idex_alu_src <= 0; idex_branch <= 0;
            idex_jump <= 0; idex_alu_op <= 0; idex_funct3 <= 0;
        end else begin
            idex_rs1_data <= id_rs1_data; idex_rs2_data <= id_rs2_data;
            idex_imm      <= id_imm;      idex_pc       <= id_pc;
            idex_rs1      <= id_rs1;      idex_rs2      <= id_rs2;
            idex_rd       <= id_rd;
            idex_reg_write <= id_reg_write; idex_wb_sel  <= id_wb_sel;
            idex_mem_read  <= id_mem_read;  idex_mem_write <= id_mem_write;
            idex_alu_src   <= id_alu_src;   idex_branch  <= id_branch;
            idex_jump      <= id_jump;      idex_alu_op  <= id_alu_op;
            idex_funct3    <= ifid_instr[14:12];
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            exmem_alu_result <= 0; exmem_rs2_data <= 0; exmem_pc_plus4 <= 0;
            exmem_rd <= 0; exmem_reg_write <= 0; exmem_mem_read <= 0;
            exmem_mem_write <= 0; exmem_wb_sel <= 0; exmem_funct3 <= 0;
        end else begin
            exmem_alu_result <= ex_alu_result;
            exmem_rs2_data   <= ex_rs2_out;
            exmem_pc_plus4   <= idex_pc + 4;
            exmem_rd         <= idex_rd;
            exmem_reg_write  <= idex_reg_write;
            exmem_mem_read   <= idex_mem_read;
            exmem_mem_write  <= idex_mem_write;
            exmem_wb_sel     <= idex_wb_sel;
            exmem_funct3     <= idex_funct3;
        end
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            memwb_alu_result <= 0; memwb_mem_data <= 0; memwb_pc_plus4 <= 0;
            memwb_rd <= 0; memwb_reg_write <= 0; memwb_wb_sel <= 0;
        end else begin
            memwb_alu_result <= exmem_alu_result;
            memwb_mem_data   <= mem_read_data;
            memwb_pc_plus4   <= exmem_pc_plus4;
            memwb_rd         <= exmem_rd;
            memwb_reg_write  <= exmem_reg_write;
            memwb_wb_sel     <= exmem_wb_sel;
        end
    end

endmodule
