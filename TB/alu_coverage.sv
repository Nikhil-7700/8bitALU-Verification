//`include "alu_transaction.sv"

class alu_coverage;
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
	
	
	// ============== Coverage ==============
	// ======================================
	
	covergroup cg_alu;
		// Coverpoint for operand A
		a_cov:			coverpoint operand_a { bins low	=	{[0:99]};
											bins mid	=	{[100:199]};
											bins high	=	{[200:255]}; 	}
		// Coverpoint for operand B
		b_cov:			coverpoint operand_b { bins low	=	{[0:99]};
											bins mid	=	{[100:199]};
											bins high	=	{[200:255]}; 	}
		// Coverpoint for op_sel
		op_cov:			coverpoint op_sel	 {bins  op[]	=	{[0:7]};	 	}
		// Coverpoint for carry flag
		carry_cov:		coverpoint carry_f	 {bins  values[]=	{[0: 1]};		}
		// Coverpoint for overflow flag
		ovf_cov:		coverpoint ovf_f	 {bins  values[]=	{[0: 1]};		}
		// Coverpoint for compare flag
		cmp_cov:		coverpoint cmp_f	 {bins eq		=	{2'b11};
											bins lt		=	{2'b01};
											bins gt		=	{2'b10};		}
		// Coverpoint for Left Shift
		sh_cov:			coverpoint operand_b[2:0] iff (op_sel == 3'b011)	{bins all[] = {[0:7]};	}
		
		// Coverpoint for result
		result_cov:		coverpoint result { bins low	=	{[0:99]};
											bins mid	=	{[100:199]};
											bins high	=	{[200:255]}; 	}
		// Coverage for result_h
		result_h_cov1:	coverpoint result_h  iff (op_sel == 3'b010)
											{ bins low	=	{[0:99]};
											bins mid	=	{[100:199]};
											bins high	=	{[200:255]}; 	}
											
		// Crosscoverage - op_sel with flags
		op_ovf_cross:	cross op_cov, ovf_cov {
							ignore_bins op_no_ovf = binsof(op_cov) intersect {1, [3:7]};
						}
		op_carry_cross:	cross op_cov, carry_cov {
							ignore_bins op_no_ovf = binsof(op_cov) intersect {[1:7]};
						}
		
	endgroup
	
	
	// Constructor
	function new();
		cg_alu = new();
	endfunction
	
	function void sample_coverage(alu_transaction tr);
		operand_a 	= 	tr.operand_a;
		operand_b 	= 	tr.operand_b;
		op_sel		=	tr.op_sel;
		carry_f		=	tr.carry_f;
		ovf_f		=	tr.ovf_f;
		cmp_f		=	tr.cmp_f;
		result		=	tr.result;
		result_h		=	tr.result_h;
		
		// Sample coverage
		cg_alu.sample();
	endfunction
	
	
	
	
endclass




// ============== Coverage ==============
// ======================================
/*
covergroup cg_alu;
	// Coverpoint for operand A
	a_cov:			coverpoint operand_a { bins low[]	=	{[0:99]};
										   bins mid[]	=	{[100:199]};
										   bins high[]	=	{[200:255]}; 	}
	// Coverpoint for operand B
	b_cov:			coverpoint operand_b { bins low[]	=	{[0:99]};
										   bins mid[]	=	{[100:199]};
										   bins high[]	=	{[200:255]}; 	}
	// Coverpoint for op_sel
	op_cov:			coverpoint op_sel	 {bins  op[]	=	{[0:7]};	 	}
	// Coverpoint for carry flag
	carry_cov:		coverpoint carry_f	 {bins  values[]=	{[0: 1]};		}
	// Coverpoint for overflow flag
	ovf_cov:		coverpoint ovf_f	 {bins  values[]=	{[0: 1]};		}
	// Coverpoint for compare flag
	cmp_cov:		coverpoint cmp_f	 {bins eq		=	{2'b11};
										  bins lt		=	{2'b01};
										  bins gt		=	{2'b10};		}
	// Coverpoint for Left Shift
	sh_cov:			coverpoint operand_b[2:0] iff (op_sel == 3'b011)	{bins all[] = {[0:7]};	}
	
	// Coverpoint for result
	result_cov:		coverpoint result    { bins low[]	=	{[0:99]};
										   bins mid[]	=	{[100:199]};
										   bins high[]	=	{[200:255]}; 	}
	// Coverage for result_h
	result_h_cov1:	coverpoint result_h  iff (op_sel == 3'b010)
										 { bins low[]	=	{[0:99]};
										   bins mid[]	=	{[100:199]};
										   bins high[]	=	{[200:255]}; 	}
										   
	// Crosscoverage - op_sel with flags
	op_ovf_cross:	cross op_cov, ovf_cov;
	op_carry_cross:	cross op_cov, carry_cov;
	
endgroup*/