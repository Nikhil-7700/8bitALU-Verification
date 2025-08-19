// Interface for ALU

interface alu_if #(parameter WIDTH = 8) ();
	// DUT INPUTS
	logic [WIDTH-1:0]  operand_a;
	logic [WIDTH-1:0]  operand_b;
	logic [2:0]        op_sel;
	
	// DUT OUTPUTS
	logic [WIDTH-1:0]  result;
	logic              carry_f;
	logic              ovf_f;
	logic [WIDTH-1:0]  result_h	;
    logic [1:0]		   cmp_f;
	
endinterface

