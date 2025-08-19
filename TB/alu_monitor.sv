// Monitor

//`include "alu_transaction.sv"

class alu_monitor;
	virtual interface alu_if vif;
	
	// Constructor
	function new(virtual interface alu_if vif);
		this.vif = vif;
	endfunction
	
	task monitor(ref alu_transaction tr);
		tr.result   = vif.result;
		tr.result_h = vif.result_h;
		tr.carry_f  = vif.carry_f;
		tr.ovf_f	= vif.ovf_f;
		tr.cmp_f	= vif.cmp_f;
		#1;	// time results to settle as there is no clock
	endtask
endclass





