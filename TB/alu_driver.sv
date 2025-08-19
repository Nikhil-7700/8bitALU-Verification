// Driver

//`include "alu_transaction.sv"

class alu_driver;
	virtual interface alu_if vif;
	
	// Constructor
	function new(virtual interface alu_if vif);
		this.vif = vif;
	endfunction
	
	// Drive one transaction
	task drive(input alu_transaction tr);
		vif.operand_a = tr.operand_a;
		vif.operand_b = tr.operand_b;
		vif.op_sel = tr.op_sel;
		#1;	// time results to settle as there is no clock
	endtask	
	
endclass