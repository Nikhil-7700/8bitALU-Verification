class alu_transaction;
	// Input stimulus
	rand logic [7:0]  operand_a;
	rand logic [7:0]  operand_b;
	rand logic [2:0]  op_sel;
	
	// Output Stimulus
	logic [7:0]  result;
	logic        carry_f;
	logic        ovf_f;
	logic [7:0]  result_h;
    logic [2:0]	 cmp_f;
	
	// ========================= Default Constraints ========================
	// ======================================================================
	// Constraint for valid tests
	constraint valid_op { op_sel inside {[0:7]}; }
	// Constraint for Subtraction:	operand_a >= operand_b
	constraint c_sub { op_sel == 3'b001 -> operand_a >= operand_b; }
	// ======================================================================
	
	// Expected Results
	logic [7:0]  expected_result;
	logic        expected_carry_f;
	logic        expected_ovf_f;
	logic [7:0]  expected_result_h;
    logic [2:0]	 expected_cmp_f;


	function void compute_expected();
		logic [8:0] sum;
		logic [15:0] prod;
		logic [2:0] sh_bits;
		case (op_sel)
			3'd0:	begin
				sum = operand_a + operand_b;
				expected_result = sum[7:0];
				expected_carry_f = sum [8];
				expected_ovf_f = sum[8];
				expected_result_h = 0;
				expected_cmp_f = 0;
			end
			3'd1:	begin 
				expected_result = operand_a - operand_b;
				expected_carry_f = 0;
				expected_ovf_f = 0;
				expected_result_h = 0;
				expected_cmp_f = 0;
			end
			3'd2:	begin
				prod = operand_a * operand_b;
				expected_result = prod[7:0];
				expected_carry_f = 0;
				expected_ovf_f = (prod[15:8] != 0);
				expected_result_h = prod[15:8];
				expected_cmp_f = 0;
			end
			3'd3:	begin
				sh_bits = operand_b[2:0];
				expected_result = operand_a << sh_bits;
				expected_carry_f = 0;
				expected_ovf_f =0;
				expected_result_h = 0;
				expected_cmp_f = 0;
			end
			3'd4:	begin
				expected_result = 0;
				expected_carry_f = 0;
				expected_ovf_f =0;
				expected_result_h = 0;
				if (operand_a == operand_b) expected_cmp_f = 2'b11;
				else if (operand_a > operand_b) expected_cmp_f = 2'b10;
				else expected_cmp_f = 2'b01;
			end
			3'd5:	begin 
				expected_result = operand_a & operand_b;
				expected_carry_f = 0;
				expected_ovf_f = 0;
				expected_result_h = 0;
				expected_cmp_f = 0;
			end
			3'd6:	begin 
				expected_result = operand_a | operand_b;
				expected_carry_f = 0;
				expected_ovf_f = 0;
				expected_result_h = 0;
				expected_cmp_f = 0;
			end
			3'd7:	begin 
				expected_result = operand_a ^ operand_b;
				expected_carry_f = 0;
				expected_ovf_f = 0;
				expected_result_h = 0;
				expected_cmp_f = 0;
			end
		endcase
	endfunction
	
endclass