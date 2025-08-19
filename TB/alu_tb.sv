// Testbench for ALU

// Include all the Interfaces and Classes
`include "alu_if.sv"
`include "alu_transaction.sv"
`include "alu_driver.sv"
`include "alu_monitor.sv"
`include "alu_scoreboard.sv"
`include "alu_coverage.sv"

module tb_alu;
	parameter int WIDTH = 8;
	
	// Inputs
	logic [WIDTH-1:0]  operand_a;
	logic [WIDTH-1:0]  operand_b;
	logic [2:0]        op_sel;
	
	// Outputs
	logic [WIDTH-1:0]  result;
	logic              carry_f;
	logic              ovf_f;
	logic [WIDTH-1:0]  result_h	;
	logic [1:0]		   cmp_f;
	
	alu_if alu_if_inst(); // default 8-bit
	alu dut (
		.operand_a (alu_if_inst.operand_a),
		.operand_b (alu_if_inst.operand_b),
		.op_sel    (alu_if_inst.op_sel),
		.result    (alu_if_inst.result),
		.carry_f   (alu_if_inst.carry_f),
		.ovf_f     (alu_if_inst.ovf_f),
		.result_h  (alu_if_inst.result_h),
		.cmp_f     (alu_if_inst.cmp_f)
	);
	
	alu_driver driver;
	alu_monitor monitor;
	alu_transaction tr;
	alu_scoreboard scb;
	alu_coverage alu_cov_inst;
	
	//alu_cov = new();
	
	// ================ Task for coverage sampling ================
	/*task sample_alu_cov(input alu_transaction tr, ref cg_alu cg);
		cg.operand_a 	= 	tr.operand_a;
		cg.operand_b 	= 	tr.operand_b;
		cg.op_sel		=	tr.op_sel;
		cg.carry_f		=	tr.carry_f;
		cg.ovf_f		=	tr.ovf_f;
		cg.cmp_f		=	tr.cmp_f;
		cg.result		=	tr.result;
		cg.result_h		=	tr.result_h;
		
		// Sample coverage
		cg.sample();
	endtask*/
	// ============================================================

	
	bit pass_f = 0;
	
	initial begin
		$dumpfile("dump.vcd"); $dumpvars;
	end

	initial begin
		$display("Testbench up and running...");
		
		driver = new(alu_if_inst);
		monitor = new(alu_if_inst);
        scb = new();
		alu_cov_inst = new();
		
		
		// Test Cases as per the Verification Test Plan
		// ============================================
		
		// ----------- Addition -----------
		// Check 1: Addition of 0s
		tr = new();
		tr.operand_a = 8'd0;
		tr.operand_b = 8'd0;
		tr.op_sel = 3'b000;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("ADD: %d + %d = %d", tr.operand_a, tr.operand_b, {tr.carry_f, tr.result});
			$display("PASSED: Addition of 0");
		end
		
		// Check 2: Addition with 0
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd0;
		tr.op_sel = 3'b000;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("ADD: %d + %d = %d", tr.operand_a, tr.operand_b, {tr.carry_f, tr.result});
			$display("PASSED: Addition with 0");
		end
		
		// Check 3: Normal Addition
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd60;
		tr.op_sel = 3'b000;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("ADD: %d + %d = %d", tr.operand_a, tr.operand_b, {tr.carry_f, tr.result});
			$display("PASSED: Normal addition (no carry)");
		end
		
		// Check 4: Addition with Carry
		tr = new();
		tr.operand_a = 8'd255;
		tr.operand_b = 8'd1;
		tr.op_sel = 3'b000;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("ADD: %d + %d = %d", tr.operand_a, tr.operand_b, {tr.carry_f, tr.result});
			$display("PASSED: Addition with Carry");
		end
		
		// Check 5: Boundary check
		tr = new();
		tr.operand_a = 8'd255;
		tr.operand_b = 8'd255;
		tr.op_sel = 3'b000;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("ADD: %d + %d = %d", tr.operand_a, tr.operand_b, {tr.carry_f, tr.result});
			$display("PASSED: Addition of maximum value");
		end
		
		// Randomization
		$display("Random value check");
		repeat(10) begin
			tr = new();
			tr.randomize() with {op_sel inside {3'd0};};
			/*tr.operand_a = $urandom_range(0, 255);
			tr.operand_b = $urandom_range(0, 255);
			tr.op_sel    = 3'b000;*/
			driver.drive(tr);
			monitor.monitor(tr);
			tr.compute_expected();
			alu_cov_inst.sample_coverage(tr);	// Add coverage
			pass_f = scb.check(tr);
			if (pass_f) $display("PASSED: %d + %d = %d", tr.operand_a, tr.operand_b, {tr.carry_f, tr.result});
		end
		$display("Random Check Completed");
		// --------------------------------
		$display("CHECKS FOR ADDITION COMPLETED");
		$display("-----------------------------");
		
		
		
		// ---------- Subtraction ---------
		// Check 1: Subtraction of 0s
		tr = new();
		tr.operand_a = 8'd0;
		tr.operand_b = 8'd0;
		tr.op_sel = 3'b001;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SUB: %d - %d = %d", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Subtraction of 0s");
		end
		
		// Check 2: Subtraction by 0
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd0;
		tr.op_sel = 3'b001;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SUB: %d - %d = %d", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Subtraction by 0");
		end
		
		// Check 3: Subtraction by itself
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd100;
		tr.op_sel = 3'b001;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SUB: %d - %d = %d", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Subtraction by itself");
		end
		
		// Check 4: Normal Subtraction
		tr = new();
		tr.operand_a = 8'd217;
		tr.operand_b = 8'd106;
		tr.op_sel = 3'b001;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SUB: %d - %d = %d", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Normal Subtraction");
		end
		
		// Randomization
		$display("Random value check");
		repeat(10) begin
			tr = new();
			tr.randomize() with {op_sel inside {3'd1};};
			/*tr.operand_a = $urandom_range(0, 255);
			tr.operand_b = $urandom_range(0, tr.operand_a);
			tr.op_sel    = 3'b001;*/
			driver.drive(tr);
			monitor.monitor(tr);
			tr.compute_expected();
			alu_cov_inst.sample_coverage(tr);	// Add coverage
			pass_f = scb.check(tr);
			if (pass_f) $display("PASSED: %d - %d = %d", tr.operand_a, tr.operand_b, tr.result);
		end
		$display("Random Check Completed");
		// --------------------------------
		$display("CHECKS FOR SUBTRACTION COMPLETED");
		$display("-----------------------------");
		
		// -------- Multiplication---------
		// Check 1: Multiplication of 0s
		tr = new();
		tr.operand_a = 8'd0;
		tr.operand_b = 8'd0;
		tr.op_sel = 3'b010;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("MUL: %d * %d = %d", tr.operand_a, tr.operand_b, {tr.result_h, tr.result});
			$display("PASSED: Multiplication of 0s");
		end
		
		// Check 2: Multiplication with 0
		tr = new();
		tr.operand_a = 8'd99;
		tr.operand_b = 8'd0;
		tr.op_sel = 3'b010;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("MUL: %d * %d = %d", tr.operand_a, tr.operand_b, {tr.result_h, tr.result});
			$display("PASSED: Multiplication with 0");
		end
		
		// Check 3: Multiplication with 0
		tr = new();
		tr.operand_a = 8'd99;
		tr.operand_b = 8'd1;
		tr.op_sel = 3'b010;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("MUL: %d * %d = %d", tr.operand_a, tr.operand_b, {tr.result_h, tr.result});
			$display("PASSED: Multiplication with 1");
		end
		
		// Check 4: Multiplication with 0
		tr = new();
		tr.operand_a = 8'd12;
		tr.operand_b = 8'd15;
		tr.op_sel = 3'b010;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("MUL: %d * %d = %d", tr.operand_a, tr.operand_b, {tr.result_h, tr.result});
			$display("PASSED: Normal multiplication (no overflow)");
		end
		
		// Check 5: Multiplication with overflow
		tr = new();
		tr.operand_a = 8'd57;
		tr.operand_b = 8'd128;
		tr.op_sel = 3'b010;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("MUL: %d * %d = %d", tr.operand_a, tr.operand_b, {tr.result_h, tr.result});
			$display("PASSED: Multiplication with overflow");
		end
		
		// Check 6: Maximum value operands
		tr = new();
		tr.operand_a = 8'd255;
		tr.operand_b = 8'd255;
		tr.op_sel = 3'b010;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("MUL: %d * %d = %d", tr.operand_a, tr.operand_b, {tr.result_h, tr.result});
			$display("PASSED: Maximum value operands");
		end
		
		// Randomization
		$display("Random value check");
		repeat(10) begin
			tr = new();
			tr.randomize() with {op_sel inside {3'd2};};
			/*tr.operand_a = $urandom_range(0, 255);
			tr.operand_b = $urandom_range(0, 255);
			tr.op_sel    = 3'b010;*/
			driver.drive(tr);
			monitor.monitor(tr);
			tr.compute_expected();
			alu_cov_inst.sample_coverage(tr);	// Add coverage
			pass_f = scb.check(tr);
			if (pass_f) $display("PASSED: %d * %d = %d", tr.operand_a, tr.operand_b, {tr.result_h, tr.result});
		end
		$display("Random Check Completed");
		// --------------------------------
		$display("CHECKS FOR MULTIPLICATION COMPLETED");
		$display("-----------------------------");
		
		// ---------- Left Shift ----------
		// Check 1: Shift by 0 positions
		tr = new();
		tr.operand_a = 8'd200;
		tr.operand_b = 8'd0;
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Shift by 0 positions");
		end
		
		// Check 2: Shift by 1 position
		tr = new();
		tr.operand_a = 8'd200;
		tr.operand_b = 8'd1;
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Shift by 1 position");
		end
		
		// Check 3: Shift by Maximum value
		tr = new();
		tr.operand_a = 8'd200;
		tr.operand_b = 8'd7;
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Shift by Maximum value");
		end
		
		// Check 4: Shift 0 | operand_a = '0
		tr = new();
		tr.operand_a = 8'd0;
		tr.operand_b = 8'd1;
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Shift 0 | operand_a = '0");
		end
		
		// Check 5: Shift maximum operand_a
		tr = new();
		tr.operand_a = 8'hFF;
		tr.operand_b = 8'd1;
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Shift maximum operand_a");
		end
		
		// Check 6: Shift pattern operand
		tr = new();
		tr.operand_a = 8'b10101010;
		tr.operand_b = 8'd1;
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Shift pattern operand");
		end
		
		// Check 7: MSB Loss
		tr = new();
		tr.operand_a = 8'b10000000;
		tr.operand_b = 8'd1;
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: MSB Loss Detection");
		end
		
		// Check 8: Multiple bits lost Detection
		tr = new();
		tr.operand_a = 8'b11110001;
		tr.operand_b = 8'd1;
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Multiple bits lost Detection");
		end
		
		// Check 9: Large shift amounts| operand_b > 7
		tr = new();
		tr.operand_a = 8'b00000001;
		tr.operand_b = 8'd98;		// 8'd01100010 -> Shift by 2 bits
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Large shift amounts| operand_b = 98");
		end
		
		// Check 10: Power of 2 patterns
		tr = new();
		tr.operand_a = 8'd1;
		tr.operand_b = 8'd3;		// 8'd1 << 3 -> 8'b1000 
		tr.op_sel = 3'b011;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("SHL: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
			$display("PASSED: Power of 2 patterns| 2(exp)3 = 8");
		end
		
		// Randomization
		$display("Random value check");
		repeat(3) begin
			tr = new();
			tr.randomize() with {op_sel inside {3'd3};};
			/*tr.operand_a = $urandom_range(0, 255);
			tr.operand_b = $urandom_range(0, 255);
			tr.op_sel    = 3'b011;*/
			driver.drive(tr);
			monitor.monitor(tr);
			tr.compute_expected();
			alu_cov_inst.sample_coverage(tr);	// Add coverage
			pass_f = scb.check(tr);
			if (pass_f) $display("PASSED: %8b << %3b = %8b", tr.operand_a, tr.operand_b[2:0], tr.result);
		end
		$display("Random Check Completed");
		// --------------------------------
		$display("CHECKS FOR LEFT SHIFT COMPLETED");
		$display("-----------------------------");
		
		// ------------ Compare -----------
		// Check 1: operand_a < operand_b
		tr = new();
		tr.operand_a = 8'd0;
		tr.operand_b = 8'd1;		
		tr.op_sel = 3'b100;		// cmp_f == 2'b01
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("CMP: %8b < %8b => cmp_f = %2b", tr.operand_a, tr.operand_b, tr.cmp_f);
			$display("PASSED: operand_a < operand_b");
		end
		
		// Check 2: operand_a > operand_b
		tr = new();
		tr.operand_a = 8'd1;
		tr.operand_b = 8'd0;		
		tr.op_sel = 3'b100;		// cmp_f == 2'b10
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("CMP: %8b > %8b => cmp_f = %2b", tr.operand_a, tr.operand_b, tr.cmp_f);
			$display("PASSED: operand_a > operand_b");
		end
		
		// Check 3: Test Equal for 0 Inputs
		tr = new();
		tr.operand_a = 8'd1;
		tr.operand_b = 8'd1;		
		tr.op_sel = 3'b100;		// cmp_f == 2'b11
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("CMP: %8b = %8b => cmp_f = %2b", tr.operand_a, tr.operand_b, tr.cmp_f);
			$display("PASSED: Test Equal for 0 Inputs");
		end
		
		// Check 4: Test Equal for Maximum Inputs
		tr = new();
		tr.operand_a = 8'd255;
		tr.operand_b = 8'd255;		
		tr.op_sel = 3'b100;		// cmp_f == 2'b11
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("CMP: %8b = %8b => cmp_f = %2b", tr.operand_a, tr.operand_b, tr.cmp_f);
			$display("PASSED: Test Equal for Maximum Inputs");
		end
		// --------------------------------
		$display("CHECKS FOR COMPARE COMPLETED");
		$display("-----------------------------");
		
		// ---------- Bitwise AND ---------
		// Check 1: Bitwise AND of 2 '0 (0 & 0)
		tr = new();
		tr.operand_a = 8'd0;
		tr.operand_b = 8'd0;		
		tr.op_sel = 3'b101;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("AND: %8b & %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise AND of 2 '0 (0 & 0)");
		end
		
		// Check 2: Bitwise AND of Maximum values
		tr = new();
		tr.operand_a = 8'd255;
		tr.operand_b = 8'd255;		
		tr.op_sel = 3'b101;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("AND: %8b & %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise AND of 2 '1 (0xFF & 0xFF)");
		end
		
		// Check 3: Bitwise AND of Alternating Patterns
		tr = new();
		tr.operand_a = 8'b10101010;
		tr.operand_b = 8'b01010101;		
		tr.op_sel = 3'b101;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("AND: %8b & %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise AND of Alternating Patterns");
		end
		
		// Check 4: Bitwise AND with itself
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd100;		
		tr.op_sel = 3'b101;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("AND: %8b & %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise AND with itself");
		end
		
		// Check 5: Bitwise AND with '0
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = '0;		
		tr.op_sel = 3'b101;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("AND: %8b & %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise AND with '0");
		end
		
		// Check 5: Bitwise AND with Maximum value
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd255;		
		tr.op_sel = 3'b101;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("AND: %8b & %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise AND with Maximum value");
		end
		
		// Randomization
		$display("Random value check");
		repeat(3) begin
			tr = new();
			tr.randomize() with {op_sel inside {3'd5};};
			/*tr.operand_a = $urandom_range(0, 255);
			tr.operand_b = $urandom_range(0, 255);
			tr.op_sel    = 3'b101;*/
			driver.drive(tr);
			monitor.monitor(tr);
			tr.compute_expected();
			alu_cov_inst.sample_coverage(tr);	// Add coverage
			pass_f = scb.check(tr);
			if (pass_f) $display("AND: %8b & %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
		end
		$display("Random Check Completed");
		// --------------------------------
		$display("CHECKS FOR BITWISE AND COMPLETED");
		$display("-----------------------------");
		
		// ---------- Bitwise OR ----------
		// Check 1: Bitwise OR of 2 '0 (0 & 0)
		tr = new();
		tr.operand_a = 8'd0;
		tr.operand_b = 8'd0;		
		tr.op_sel = 3'b110;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("OR: %8b | %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise OR of 2 '0 (0 | 0)");
		end
		
		// Check 2: Bitwise OR of Maximum values
		tr = new();
		tr.operand_a = 8'd255;
		tr.operand_b = 8'd255;		
		tr.op_sel = 3'b110;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("OR: %8b | %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise OR of 2 '1 (0xFF | 0xFF)");
		end
		
		// Check 3: Bitwise OR of Alternating Patterns
		tr = new();
		tr.operand_a = 8'b10101010;
		tr.operand_b = 8'b01010101;		
		tr.op_sel = 3'b110;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("OR: %8b | %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise OR of Alternating Patterns");
		end
		
		// Check 4: Bitwise OR with itself
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd100;		
		tr.op_sel = 3'b110;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("OR: %8b | %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise OR with itself");
		end
		
		// Check 5: Bitwise OR with '0
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = '0;		
		tr.op_sel = 3'b110;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("OR: %8b | %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise OR with '0");
		end
		
		// Check 5: Bitwise OR with Maximum value
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd255;		
		tr.op_sel = 3'b110;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("OR: %8b | %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise OR with Maximum value");
		end
		
		// Randomization
		$display("Random value check");
		repeat(3) begin
			tr = new();
			tr.randomize() with {op_sel inside {3'd6};};	
			/*tr.operand_a = $urandom_range(0, 255);
			tr.operand_b = $urandom_range(0, 255);
			tr.op_sel    = 3'b110;*/
			driver.drive(tr);
			monitor.monitor(tr);
			tr.compute_expected();
			alu_cov_inst.sample_coverage(tr);	// Add coverage
			pass_f = scb.check(tr);
			$display("OR: %8b | %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
		end
		$display("Random Check Completed");
		// --------------------------------
		$display("CHECKS FOR BITWISE OR COMPLETED");
		$display("-----------------------------");
		
		// ---------- Bitwise XOR ---------
		// Check 1: Bitwise XOR of 2 '0 (0 & 0)
		tr = new();
		tr.operand_a = 8'd0;
		tr.operand_b = 8'd0;		
		tr.op_sel = 3'b111;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("XOR: %8b ^ %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise XOR of 2 '0 (0 ^ 0)");
		end
		
		// Check 2: Bitwise XOR of Maximum values
		tr = new();
		tr.operand_a = 8'd255;
		tr.operand_b = 8'd255;		
		tr.op_sel = 3'b111;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("XOR: %8b ^ %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise XOR of 2 '1 (0xFF ^ 0xFF)");
		end
		
		// Check 3: Bitwise XOR of Alternating Patterns
		tr = new();
		tr.operand_a = 8'b10101010;
		tr.operand_b = 8'b01010101;		
		tr.op_sel = 3'b111;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("XOR: %8b ^ %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise XOR of Alternating Patterns");
		end
		
		// Check 4: Bitwise XOR with itself
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd100;		
		tr.op_sel = 3'b111;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("XOR: %8b ^ %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise XOR with itself");
		end
		
		// Check 5: Bitwise XOR with '0
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = '0;		
		tr.op_sel = 3'b111;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("XOR: %8b ^ %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise XOR with '0");
		end
		
		// Check 5: Bitwise XOR with Maximum value
		tr = new();
		tr.operand_a = 8'd100;
		tr.operand_b = 8'd255;		
		tr.op_sel = 3'b111;
		driver.drive(tr);
		monitor.monitor(tr);
		tr.compute_expected();
		alu_cov_inst.sample_coverage(tr);	// Add coverage
		pass_f = scb.check(tr);
		if (pass_f) begin $display(" ");
			$display("XOR: %8b ^ %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
			$display("PASSED: Bitwise XOR with Maximum value");
		end
		
		// Randomization
		$display("Random value check");
		repeat(3) begin
			tr = new();
			tr.randomize() with {op_sel inside {3'd7};};
			/*tr.operand_a = $urandom_range(0, 255);
			tr.operand_b = $urandom_range(0, 255);
			tr.op_sel    = 3'b111;*/
			driver.drive(tr);
			monitor.monitor(tr);
			tr.compute_expected();
			alu_cov_inst.sample_coverage(tr);	// Add coverage
			pass_f = scb.check(tr);
			$display("XOR: %8b ^ %8b = %8b", tr.operand_a, tr.operand_b, tr.result);
		end
		$display("Random Check Completed");
		// --------------------------------
		$display("CHECKS FOR BITWISE XOR COMPLETED");
		$display("-----------------------------");
		
		// Random Inputs
		$display(" ");
		$display("=====================================");
		$display("======== Random Input Checks ========");
		// Checking the randomization
		repeat(111) begin
			tr = new();
			tr.randomize();
			/*tr.operand_a = $urandom_range(0, 255);
			tr.operand_b = $urandom_range(0, 255);
			tr.op_sel    = $urandom_range(0, 7);*/
			driver.drive(tr);
			monitor.monitor(tr);
			tr.compute_expected();
			alu_cov_inst.sample_coverage(tr);	// Add coverage
			pass_f = scb.check(tr);
			if(pass_f) $display("PASS: RANDOM CHECK");
			else $display("FAIL: RANDOM CHECK");
			$display("A: %0d ; B: %0d ; op: %d ; carry: %b 0; result_h: %d ; result : %d ; cmp_f: %d", 
						tr.operand_a, tr.operand_b, tr.op_sel, tr.carry_f, tr.result_h, tr.result, tr.cmp_f);
			$display(" ");
		end
		
		scb.report();
		$display("Testbench Finished.");
		
		$finish;
	end
	
endmodule
