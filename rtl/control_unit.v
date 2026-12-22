module control_unit (
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire [6:0] funct7,

    output reg       reg_write,
    output reg       mem_read,
    output reg       mem_write,
    output reg       alu_src,
    output reg       branch,
    output reg       jump,
    output reg       jalr,
    output reg       auipc,
    output reg       lui,

    output reg [2:0] imm_sel,
    output reg [3:0] alu_ctrl
);

    // Opcodes
    localparam OP_RTYPE  = 7'b0110011;
    localparam OP_ITYPE  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;
    localparam OP_LUI    = 7'b0110111;
    localparam OP_AUIPC  = 7'b0010111;

    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    // ALU operations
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

    always @(*) begin

        reg_write = 1'b0;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        alu_src   = 1'b0;
        branch    = 1'b0;
        jump      = 1'b0;
        jalr      = 1'b0;
        auipc     = 1'b0;
        lui       = 1'b0;

        imm_sel   = IMM_I;
        alu_ctrl  = ALU_ADD;

        case (opcode)

            // R-type
            OP_RTYPE: begin

                reg_write = 1'b1;
                alu_src   = 1'b0;

                case (funct3)

                    3'b000:
                        if (funct7 == 7'b0100000)
                            alu_ctrl = ALU_SUB;
                        else
                            alu_ctrl = ALU_ADD;

                    3'b001: alu_ctrl = ALU_SLL;
                    3'b010: alu_ctrl = ALU_SLT;
                    3'b011: alu_ctrl = ALU_SLTU;
                    3'b100: alu_ctrl = ALU_XOR;

                    3'b101:
                        if (funct7 == 7'b0100000)
                            alu_ctrl = ALU_SRA;
                        else
                            alu_ctrl = ALU_SRL;

                    3'b110: alu_ctrl = ALU_OR;
                    3'b111: alu_ctrl = ALU_AND;

                    default:
                        alu_ctrl = ALU_ADD;

                endcase
            end


            // I-type ALU
            OP_ITYPE: begin

                reg_write = 1'b1;
                alu_src   = 1'b1;
                imm_sel   = IMM_I;

                case (funct3)

                    3'b000: alu_ctrl = ALU_ADD;   // ADDI
                    3'b010: alu_ctrl = ALU_SLT;   // SLTI
                    3'b011: alu_ctrl = ALU_SLTU;  // SLTIU
                    3'b100: alu_ctrl = ALU_XOR;   // XORI
                    3'b110: alu_ctrl = ALU_OR;    // ORI
                    3'b111: alu_ctrl = ALU_AND;   // ANDI
                    3'b001: alu_ctrl = ALU_SLL;   // SLLI

                    3'b101:
                        if (funct7 == 7'b0100000)
                            alu_ctrl = ALU_SRA;
                        else
                            alu_ctrl = ALU_SRL;

                    default:
                        alu_ctrl = ALU_ADD;

                endcase
            end


            // Loads
            OP_LOAD: begin

                reg_write = 1'b1;
                mem_read  = 1'b1;
                alu_src   = 1'b1;
                imm_sel   = IMM_I;
                alu_ctrl  = ALU_ADD;

            end


            // Stores
            OP_STORE: begin

                mem_write = 1'b1;
                alu_src   = 1'b1;
                imm_sel   = IMM_S;
                alu_ctrl  = ALU_ADD;

            end


            // Branches
            OP_BRANCH: begin

                branch   = 1'b1;
                alu_src  = 1'b0;
                imm_sel  = IMM_B;
                alu_ctrl = ALU_SUB;

            end


            // JAL
            OP_JAL: begin

                reg_write = 1'b1;
                jump      = 1'b1;
                imm_sel   = IMM_J;

            end


            // JALR
            OP_JALR: begin

                reg_write = 1'b1;
                jump      = 1'b1;
                jalr      = 1'b1;
                alu_src   = 1'b1;
                imm_sel   = IMM_I;
                alu_ctrl  = ALU_ADD;

            end


            // LUI
            OP_LUI: begin

                reg_write = 1'b1;
                alu_src   = 1'b1;
                lui       = 1'b1;
                imm_sel   = IMM_U;

            end


            // AUIPC
            OP_AUIPC: begin

                reg_write = 1'b1;
                alu_src   = 1'b1;
                auipc     = 1'b1;
                imm_sel   = IMM_U;
                alu_ctrl  = ALU_ADD;

            end


            default: begin
            end

        endcase

    end

endmodule
