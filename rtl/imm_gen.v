module imm_gen (
    input  wire [31:0] instr,
    input  wire [2:0]  imm_sel,

    output reg  [31:0] imm
);

    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    always @(*) begin

        case (imm_sel)

            // I-type
            IMM_I:
                imm = {{20{instr[31]}}, instr[31:20]};

            // S-type
            IMM_S:
                imm = {{20{instr[31]}},
                       instr[31:25],
                       instr[11:7]};

            // B-type
            IMM_B:
                imm = {{19{instr[31]}},
                       instr[31],
                       instr[7],
                       instr[30:25],
                       instr[11:8],
                       1'b0};

            // U-type
            IMM_U:
                imm = {instr[31:12], 12'b0};

            // J-type
            IMM_J:
                imm = {{11{instr[31]}},
                       instr[31],
                       instr[19:12],
                       instr[20],
                       instr[30:21],
                       1'b0};

            default:
                imm = 32'd0;

        endcase

    end

endmodule
