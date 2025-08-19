// =======================  ALU  ========================
//  • Parameterisable word-length (default 8 bits)
//
//  • Supported operations
//      3’b000  ADD         (sum, carry-out)
//      3’b001  SUB         (a – b)
//      3’b010  MUL         (low word, ovf, high word)
//      3’b011  SHL         (a <<  b[2:0])
//      3’b100  CMP         comparator
//      3’b101  AND
//      3’b110  OR
//      3’b111  XOR
//  
//	• a & b are whole numbers (for op_sel = SUB ---> a >= b)
//  • Flags
//      carry_f   - valid only for ADD
//      ovf_f     - ADD	   : set when carry is high 
//					MUL    : set when high word != 0
//		cmp_f	  - 00	   : comparator not in use
//				    01	   : operand_a < operand_b
//					10	   : operand_a > operand_b
//					11	   : operand_a = operand_b
// ======================================================

module alu #(
    parameter int WIDTH = 8
)(
    input  logic [WIDTH-1:0]  operand_a,
    input  logic [WIDTH-1:0]  operand_b,
    input  logic [2:0]        op_sel,

    output logic [WIDTH-1:0]  result,
    output logic              carry_f,
    output logic              ovf_f,
	output logic [WIDTH-1:0]  result_h,		// For multiplication
	output logic [1:0]		  cmp_f
);

    always_comb begin
        // safe defaults as 0
        result     = '0;
        carry_f    = 1'b0;
        ovf_f      = 1'b0;
		result_h   = '0;
		cmp_f	   = 2'b0;

        unique case (op_sel)
        // ----- ADD -----
        3'b000: begin
			{carry_f , result} = operand_a + operand_b;
			ovf_f = carry_f;
        end

        // ----- SUB (a - b) -----
        3'b001: begin
            result     = operand_a - operand_b;
        end

        // ----- MUL -----
        3'b010: begin
            {result_h, result}   = operand_a * operand_b;
            ovf_f    = (result_h != 0);
        end

        // ----- Logical shift left -----
        3'b011: result = operand_a << operand_b[2:0];

        // ----- Comparator -----
        3'b100: begin
			cmp_f = (operand_a < operand_b) ? 2'b01 : 
							((operand_a > operand_b) ? 2'b10 : 2'b11);
		end

        // ----- Bitwise logic -----
        3'b101: result = operand_a & operand_b;
        3'b110: result = operand_a | operand_b;
        3'b111: result = operand_a ^ operand_b;

        endcase
    end

endmodule
