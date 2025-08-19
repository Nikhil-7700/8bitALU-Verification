// Scoreboard

//`include "alu_transaction.sv"

class alu_scoreboard;
	int num_pass = 0;
	int num_fail = 0;
	
  function bit check(input alu_transaction tr);
		bit pass = 1;
		
		
		if (tr.result	!= tr.expected_result) 		pass = 0;
		if (tr.result_h	!= tr.expected_result_h) 	pass = 0;
		if (tr.carry_f	!= tr.expected_carry_f) 	pass = 0;
		if (tr.ovf_f	!= tr.expected_ovf_f) 		pass = 0;
		if (tr.cmp_f	!= tr.expected_cmp_f) 		pass = 0;
		
		if (pass) num_pass++;
		else begin
			num_fail++;
          $display("FAIL: op = %d, a = %d, b=%d", tr.op_sel, tr.operand_a, tr.operand_b);
		  $display("      result = %d 	| exp = %d", tr.result	, tr.expected_result);
		  $display("      result_h = %d | exp = %d", tr.result_h, tr.expected_result_h);
		  $display("      carry_f = %d  | exp = %d", tr.carry_f, tr.expected_carry_f);
		  $display("      ovf_f = %d 	| exp = %d", tr.ovf_f, tr.expected_ovf_f);
		  $display("      cmp_f = %d 	| exp = %d", tr.cmp_f, tr.expected_cmp_f);
		end
		
		return pass;
		
	endfunction
	
	function void report();
		$display("[ALU SCOREBOARD] Passed: %d, Failed: %d", num_pass, num_fail);
		
		if (num_fail==0) $display("ALL TESTS PASSED");
		else 			 $display("FAILED TESTS FOUND");
	endfunction
endclass