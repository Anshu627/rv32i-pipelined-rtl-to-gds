module rv32i_core (
    input  wire        clk,
    input  wire        reset,

    // Instruction memory interface
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_rdata,

    // Data memory interface
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    input  wire [31:0] dmem_rdata,
    output wire        dmem_read,
    output wire        dmem_write,
    output wire [2:0]  dmem_funct3,

    // Current program counter
);

    // ============================================================
    // OPCODES
    // ============================================================

    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;

    // ============================================================
    // ALU CONTROL
    // ============================================================

    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLT  = 4'b0101;
    localparam ALU_SLTU = 4'b0110;
    localparam ALU_SLL  = 4'b0111;
    localparam ALU_SRL  = 4'b1000;
    localparam ALU_SRA  = 4'b1001;

    // ============================================================
    // WRITEBACK SELECT
    // ============================================================

    localparam WB_ALU = 2'b00;
    localparam WB_MEM = 2'b01;
    localparam WB_PC4 = 2'b10;
    localparam WB_IMM = 2'b11;

    // ============================================================
    // PROGRAM COUNTER
    // ============================================================

    reg [31:0] pc;

    assign imem_addr = pc;

    wire [31:0] pc_plus4;

    assign pc_plus4 = pc + 32'd4;

    // ============================================================
    // IF/ID PIPELINE REGISTER
    // ============================================================

    reg [31:0] if_id_pc;
    reg [31:0] if_id_pc_plus4;
    reg [31:0] if_id_instr;
    reg        if_id_valid;

    // ============================================================
    // INSTRUCTION DECODE
    // ============================================================

    wire [6:0] id_opcode;
    wire [4:0] id_rs1;
    wire [4:0] id_rs2;
    wire [4:0] id_rd;
    wire [2:0] id_funct3;
    wire [6:0] id_funct7;

    assign id_opcode = if_id_instr[6:0];
    assign id_rd     = if_id_instr[11:7];
    assign id_funct3 = if_id_instr[14:12];
    assign id_rs1    = if_id_instr[19:15];
    assign id_rs2    = if_id_instr[24:20];
    assign id_funct7 = if_id_instr[31:25];

    // ============================================================
    // REGISTER FILE
    // ============================================================

    wire [31:0] id_rs1_data;
    wire [31:0] id_rs2_data;

    reg [4:0]  mem_wb_rd;
    reg        mem_wb_reg_write;
    reg [31:0] mem_wb_write_data;

    register_file regfile (
        .clk(clk),
        .reset(reset),

        .rs1(id_rs1),
        .rs2(id_rs2),

        .rd(mem_wb_rd),
        .write_data(mem_wb_write_data),
        .reg_write(mem_wb_reg_write),

        .read_data1(id_rs1_data),
        .read_data2(id_rs2_data)
    );

    // ============================================================
    // CONTROL UNIT
    // ============================================================

    wire       id_reg_write;
    wire       id_mem_read;
    wire       id_mem_write;
    wire       id_alu_src;
    wire       id_branch;
    wire       id_jump;
    wire       id_jalr;
    wire       id_auipc;
    wire       id_lui;

    wire [2:0] id_imm_sel;
    wire [3:0] id_alu_ctrl;

    control_unit ctrl (
        .opcode(id_opcode),
        .funct3(id_funct3),
        .funct7(id_funct7),

        .reg_write(id_reg_write),
        .mem_read(id_mem_read),
        .mem_write(id_mem_write),
        .alu_src(id_alu_src),
        .branch(id_branch),
        .jump(id_jump),
        .jalr(id_jalr),
        .auipc(id_auipc),
        .lui(id_lui),

        .imm_sel(id_imm_sel),
        .alu_ctrl(id_alu_ctrl)
    );

    // ============================================================
    // IMMEDIATE GENERATOR
    // ============================================================

    wire [31:0] id_imm;

    imm_gen imm_generator (
        .instr(if_id_instr),
        .imm_sel(id_imm_sel),
        .imm(id_imm)
    );

    // ============================================================
    // ID/EX PIPELINE REGISTER
    // ============================================================

    reg [31:0] id_ex_pc;
    reg [31:0] id_ex_pc_plus4;
    reg [31:0] id_ex_rs1_data;
    reg [31:0] id_ex_rs2_data;
    reg [31:0] id_ex_imm;

    reg [4:0] id_ex_rs1;
    reg [4:0] id_ex_rs2;
    reg [4:0] id_ex_rd;

    reg [2:0] id_ex_funct3;
    reg [6:0] id_ex_opcode;
    reg [6:0] id_ex_funct7;

    reg [3:0] id_ex_alu_ctrl;

    reg       id_ex_reg_write;
    reg       id_ex_mem_read;
    reg       id_ex_mem_write;
    reg       id_ex_alu_src;
    reg       id_ex_branch;
    reg       id_ex_jump;
    reg       id_ex_jalr;
    reg       id_ex_auipc;
    reg       id_ex_lui;

    reg [1:0] id_ex_wb_sel;

    // ============================================================
    // HAZARD DETECTION
    // ============================================================

    wire hazard_pc_write;
    wire hazard_if_id_write;
    wire hazard_control_stall;

    hazard_unit hazard (
        .id_ex_mem_read(id_ex_mem_read),
        .id_ex_rd(id_ex_rd),

        .if_id_rs1(id_rs1),
        .if_id_rs2(id_rs2),

        .pc_write(hazard_pc_write),
        .if_id_write(hazard_if_id_write),
        .control_stall(hazard_control_stall)
    );

    // ============================================================
    // EX/MEM PIPELINE REGISTER
    // ============================================================

    reg [31:0] ex_mem_alu_result;
    reg [31:0] ex_mem_store_data;
    reg [31:0] ex_mem_pc_plus4;
    reg [31:0] ex_mem_imm;

    reg [4:0] ex_mem_rd;

    reg [2:0] ex_mem_funct3;

    reg       ex_mem_reg_write;
    reg       ex_mem_mem_read;
    reg       ex_mem_mem_write;

    reg [1:0] ex_mem_wb_sel;

    // ============================================================
    // MEM/WB PIPELINE REGISTERS
    // ============================================================

    reg [31:0] mem_wb_alu_result;
    reg [31:0] mem_wb_mem_data;
    reg [31:0] mem_wb_pc_plus4;
    reg [31:0] mem_wb_imm;

    reg [1:0] mem_wb_wb_sel;

    // ============================================================
    // FORWARDING UNIT
    // ============================================================

    wire [1:0] forward_a;
    wire [1:0] forward_b;

    forwarding_unit forwarding (
        .id_ex_rs1(id_ex_rs1),
        .id_ex_rs2(id_ex_rs2),

        .ex_mem_rd(ex_mem_rd),
        .ex_mem_reg_write(ex_mem_reg_write),

        .mem_wb_rd(mem_wb_rd),
        .mem_wb_reg_write(mem_wb_reg_write),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    // ============================================================
    // EX OPERAND FORWARDING
    // ============================================================

    reg [31:0] ex_operand_a;
    reg [31:0] ex_operand_b_reg;

    always @(*) begin

        case (forward_a)

            2'b00:
                ex_operand_a = id_ex_rs1_data;

            2'b01:
                ex_operand_a = mem_wb_write_data;

            2'b10:
                ex_operand_a = ex_mem_alu_result;

            default:
                ex_operand_a = id_ex_rs1_data;

        endcase


        case (forward_b)

            2'b00:
                ex_operand_b_reg = id_ex_rs2_data;

            2'b01:
                ex_operand_b_reg = mem_wb_write_data;

            2'b10:
                ex_operand_b_reg = ex_mem_alu_result;

            default:
                ex_operand_b_reg = id_ex_rs2_data;

        endcase

    end

    // ============================================================
    // ALU INPUTS
    // ============================================================

    wire [31:0] ex_alu_b;

    assign ex_alu_b =
        id_ex_alu_src ? id_ex_imm : ex_operand_b_reg;

    reg [31:0] ex_alu_a;

    always @(*) begin

        if (id_ex_lui)
            ex_alu_a = 32'd0;

        else if (id_ex_auipc)
            ex_alu_a = id_ex_pc;

        else
            ex_alu_a = ex_operand_a;

    end

    wire [31:0] ex_alu_result;

    alu alu_unit (
        .a(ex_alu_a),
        .b(ex_alu_b),
        .alu_ctrl(id_ex_alu_ctrl),
        .result(ex_alu_result),
        .zero()
    );

    wire [31:0] ex_result;

    assign ex_result =
        id_ex_lui ? id_ex_imm : ex_alu_result;

    // ============================================================
    // BRANCH COMPARATOR
    // ============================================================

    wire ex_branch_taken;

    branch_unit branch_compare (
        .rs1_value(ex_operand_a),
        .rs2_value(ex_operand_b_reg),
        .funct3(id_ex_funct3),
        .branch_taken(ex_branch_taken)
    );

    // ============================================================
    // BRANCH / JUMP TARGET
    // ============================================================

    wire [31:0] branch_target;

    assign branch_target =
        id_ex_pc + id_ex_imm;

    wire [31:0] jalr_target;

    assign jalr_target =
        (ex_operand_a + id_ex_imm) & 32'hFFFFFFFE;

    wire branch_taken;

    assign branch_taken =
        id_ex_branch & ex_branch_taken;

    wire jump_taken;

    assign jump_taken =
        id_ex_jump;

    wire control_transfer;

    assign control_transfer =
        branch_taken | jump_taken;

    wire [31:0] next_pc;

    assign next_pc =
        id_ex_jalr ? jalr_target : branch_target;

    // ============================================================
    // DATA MEMORY INTERFACE
    // ============================================================

    assign dmem_addr   = ex_mem_alu_result;
    assign dmem_wdata  = ex_mem_store_data;
    assign dmem_read   = ex_mem_mem_read;
    assign dmem_write  = ex_mem_mem_write;
    assign dmem_funct3 = ex_mem_funct3;

    // ============================================================
    // WRITEBACK MUX
    // ============================================================

    always @(*) begin

        case (mem_wb_wb_sel)

            WB_ALU:
                mem_wb_write_data = mem_wb_alu_result;

            WB_MEM:
                mem_wb_write_data = mem_wb_mem_data;

            WB_PC4:
                mem_wb_write_data = mem_wb_pc_plus4;

            WB_IMM:
                mem_wb_write_data = mem_wb_imm;

            default:
                mem_wb_write_data = 32'd0;

        endcase

    end

    // ============================================================
    // PIPELINE STATE UPDATE
    // ============================================================

    always @(posedge clk) begin

        if (reset) begin

            pc <= 32'd0;

            // IF/ID
            if_id_pc          <= 32'd0;
            if_id_pc_plus4    <= 32'd0;
            if_id_instr       <= 32'd0;
            if_id_valid       <= 1'b0;

            // ID/EX
            id_ex_pc          <= 32'd0;
            id_ex_pc_plus4    <= 32'd0;
            id_ex_rs1_data    <= 32'd0;
            id_ex_rs2_data    <= 32'd0;
            id_ex_imm         <= 32'd0;

            id_ex_rs1         <= 5'd0;
            id_ex_rs2         <= 5'd0;
            id_ex_rd          <= 5'd0;

            id_ex_funct3      <= 3'd0;
            id_ex_opcode      <= 7'd0;
            id_ex_funct7      <= 7'd0;

            id_ex_alu_ctrl    <= ALU_ADD;

            id_ex_reg_write   <= 1'b0;
            id_ex_mem_read    <= 1'b0;
            id_ex_mem_write   <= 1'b0;
            id_ex_alu_src     <= 1'b0;
            id_ex_branch      <= 1'b0;
            id_ex_jump        <= 1'b0;
            id_ex_jalr        <= 1'b0;
            id_ex_auipc       <= 1'b0;
            id_ex_lui         <= 1'b0;

            id_ex_wb_sel      <= WB_ALU;

            // EX/MEM
            ex_mem_alu_result <= 32'd0;
            ex_mem_store_data <= 32'd0;
            ex_mem_pc_plus4   <= 32'd0;
            ex_mem_imm        <= 32'd0;

            ex_mem_rd         <= 5'd0;

            ex_mem_funct3     <= 3'd0;

            ex_mem_reg_write  <= 1'b0;
            ex_mem_mem_read   <= 1'b0;
            ex_mem_mem_write  <= 1'b0;

            ex_mem_wb_sel     <= WB_ALU;

            // MEM/WB
            mem_wb_alu_result <= 32'd0;
            mem_wb_mem_data   <= 32'd0;
            mem_wb_pc_plus4   <= 32'd0;
            mem_wb_imm        <= 32'd0;

            mem_wb_rd         <= 5'd0;
            mem_wb_reg_write  <= 1'b0;
            mem_wb_wb_sel     <= WB_ALU;

        end

        else begin

            // ====================================================
            // PC
            // ====================================================

            if (control_transfer)
                pc <= next_pc;

            else if (hazard_pc_write)
                pc <= pc_plus4;


            // ====================================================
            // IF/ID
            // ====================================================

            if (control_transfer) begin

                // Flush younger instruction

                if_id_pc          <= 32'd0;
                if_id_pc_plus4    <= 32'd0;
                if_id_instr       <= 32'd0;
                if_id_valid       <= 1'b0;

            end

            else if (hazard_if_id_write) begin

                if_id_pc          <= pc;
                if_id_pc_plus4    <= pc_plus4;
                if_id_instr       <= imem_rdata;
                if_id_valid       <= 1'b1;

            end


            // ====================================================
            // ID/EX
            // ====================================================

            if (control_transfer || hazard_control_stall) begin

                // Insert bubble

                id_ex_pc          <= 32'd0;
                id_ex_pc_plus4    <= 32'd0;

                id_ex_rs1_data    <= 32'd0;
                id_ex_rs2_data    <= 32'd0;
                id_ex_imm         <= 32'd0;

                id_ex_rs1         <= 5'd0;
                id_ex_rs2         <= 5'd0;
                id_ex_rd          <= 5'd0;

                id_ex_funct3      <= 3'd0;
                id_ex_opcode      <= 7'd0;
                id_ex_funct7      <= 7'd0;

                id_ex_alu_ctrl    <= ALU_ADD;

                id_ex_reg_write   <= 1'b0;
                id_ex_mem_read    <= 1'b0;
                id_ex_mem_write   <= 1'b0;
                id_ex_alu_src     <= 1'b0;
                id_ex_branch      <= 1'b0;
                id_ex_jump        <= 1'b0;
                id_ex_jalr        <= 1'b0;
                id_ex_auipc       <= 1'b0;
                id_ex_lui         <= 1'b0;

                id_ex_wb_sel      <= WB_ALU;

            end

            else begin

                id_ex_pc          <= if_id_pc;
                id_ex_pc_plus4    <= if_id_pc_plus4;

                id_ex_rs1_data    <= id_rs1_data;
                id_ex_rs2_data    <= id_rs2_data;
                id_ex_imm         <= id_imm;

                id_ex_rs1         <= id_rs1;
                id_ex_rs2         <= id_rs2;
                id_ex_rd          <= id_rd;

                id_ex_funct3      <= id_funct3;
                id_ex_opcode      <= id_opcode;
                id_ex_funct7      <= id_funct7;

                id_ex_alu_ctrl    <= id_alu_ctrl;

                id_ex_reg_write   <= id_reg_write;
                id_ex_mem_read    <= id_mem_read;
                id_ex_mem_write   <= id_mem_write;
                id_ex_alu_src     <= id_alu_src;
                id_ex_branch      <= id_branch;
                id_ex_jump        <= id_jump;
                id_ex_jalr        <= id_jalr;
                id_ex_auipc       <= id_auipc;
                id_ex_lui         <= id_lui;

                if (id_lui)
                    id_ex_wb_sel <= WB_IMM;

                else if (id_jump)
                    id_ex_wb_sel <= WB_PC4;

                else if (id_mem_read)
                    id_ex_wb_sel <= WB_MEM;

                else
                    id_ex_wb_sel <= WB_ALU;

            end


            // ====================================================
            // EX/MEM
            // ====================================================

            ex_mem_alu_result <= ex_result;

            case (forward_b)

                2'b10:
                    ex_mem_store_data <= ex_mem_alu_result;

                2'b01:
                    ex_mem_store_data <= mem_wb_write_data;

                default:
                    ex_mem_store_data <= id_ex_rs2_data;

            endcase

            ex_mem_pc_plus4   <= id_ex_pc_plus4;
            ex_mem_imm        <= id_ex_imm;

            ex_mem_rd         <= id_ex_rd;

            ex_mem_funct3     <= id_ex_funct3;

            ex_mem_reg_write  <= id_ex_reg_write;
            ex_mem_mem_read   <= id_ex_mem_read;
            ex_mem_mem_write  <= id_ex_mem_write;

            ex_mem_wb_sel     <= id_ex_wb_sel;


            // ====================================================
            // MEM/WB
            // ====================================================

            mem_wb_alu_result <= ex_mem_alu_result;
            mem_wb_mem_data   <= dmem_rdata;
            mem_wb_pc_plus4   <= ex_mem_pc_plus4;
            mem_wb_imm        <= ex_mem_imm;

            mem_wb_rd         <= ex_mem_rd;
            mem_wb_reg_write  <= ex_mem_reg_write;
            mem_wb_wb_sel     <= ex_mem_wb_sel;

        end

    end

endmodule
