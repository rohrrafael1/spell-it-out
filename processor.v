/**
 * READ THIS DESCRIPTION!
 *
 * This is your processor module that will contain the bulk of your code submission. You are to implement
 * a 5-stage pipelined processor in this module, accounting for hazards and implementing bypasses as
 * necessary.
 *
 * Ultimately, your processor will be tested by a master skeleton, so the
 * testbench can see which controls signal you active when. Therefore, there needs to be a way to
 * "inject" imem, dmem, and regfile interfaces from some external controller module. The skeleton
 * file, Wrapper.v, acts as a small wrapper around your processor for this purpose. Refer to Wrapper.v
 * for more details.
 *
 * As a result, this module will NOT contain the RegFile nor the memory modules. Study the inputs 
 * very carefully - the RegFile-related I/Os are merely signals to be sent to the RegFile instantiated
 * in your Wrapper module. This is the same for your memory elements. 
 *
 *
 */
module processor(
    // Control signals
    clock,                          // I: The master clock
    reset,                          // I: A reset signal

    // Imem
    address_imem,                   // O: The address of the data to get from imem
    q_imem,                         // I: The data from imem

    // Dmem
    address_dmem,                   // O: The address of the data to get or put from/to dmem
    data,                           // O: The data to write to dmem
    wren,                           // O: Write enable for dmem
    q_dmem,                         // I: The data from dmem

    // Regfile
    ctrl_writeEnable,               // O: Write enable for RegFile
    ctrl_writeReg,                  // O: Register to write to in RegFile
    ctrl_readRegA,                  // O: Register to read from port A of RegFile
    ctrl_readRegB,                  // O: Register to read from port B of RegFile
    data_writeReg,                  // O: Data to write to for RegFile
    data_readRegA,                  // I: Data from port A of RegFile
    data_readRegB                   // I: Data from port B of RegFile
	 
	);

	// Control signals
	input clock, reset;
	
	// Imem
    output [31:0] address_imem;
	input [31:0] q_imem;

	// Dmem
	output [31:0] address_dmem, data;
	output wren;
	input [31:0] q_dmem;

	// Regfile
	output ctrl_writeEnable;
	output [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	output [31:0] data_writeReg;
	input [31:0] data_readRegA, data_readRegB;

    // ============================================== //
    // ================FETCH STAGE=================== //
    // ============================================== //

    //Latch PC and add by 1
    wire [31:0] PC_decide, PC_count;
    wire PC_NE, PC_LT, PC_OF, stall, load_stall, flush;
    register PC_reg(address_imem, PC_decide, ~clock, ~(stall || load_stall), reset);
    alu PC_adder(address_imem, 32'd1, 5'd0, 5'd0, PC_count, PC_NE, PC_LT, PC_OF);

    // Latch instruction from imem
    wire [31:0] fdinsn_out;
    register FD_INSN(fdinsn_out, q_imem, ~clock, ~(stall || load_stall), reset || flush);

    // Latch PC+1 to decode stage (for branch adding)
    wire [31:0] fdpc_out;
    register FD_PC(fdpc_out, PC_count, ~clock, ~(stall || load_stall), reset);

    // ============================================== //
    // ================DECODE STAGE================== //
    // ============================================== //

    //helper wires
    wire [4:0] regA_read, regB_read;
    wire regA_read_sel1, regA_read_sel2, regB_read_sel1, regB_read_sel2;

    //If bne or blt or jr, A is $rd. If bex, A is rstatus. othewrise, A is $rs.
    assign regA_read_sel1 = 
    ~|(fdinsn_out[31:27] ^ 5'b00010) ||         //bne
    ~|(fdinsn_out[31:27] ^ 5'b00110) ||         //blt
    ~|(fdinsn_out[31:27] ^ 5'b00100);           //jr
    assign regA_read_sel2 = 
    ~|(fdinsn_out[31:27] ^ 5'b10110);           //bex
    mux_4 #(5) ctrl_readRegA_out(ctrl_readRegA, {regA_read_sel1, regA_read_sel2}, 
    fdinsn_out[21:17], 5'd30, fdinsn_out[26:22], 5'd0);

    //If R-type, B is $rt. if bne or blt, B is $rs. otherwise, B is $rd.
    assign regB_read_sel1 = 
    ~|(fdinsn_out[31:27] ^ 5'd0);               //R-type (not addi)
    assign regB_read_sel2 = 
    ~|(fdinsn_out[31:27] ^ 5'b00010) ||         //bne
    ~|(fdinsn_out[31:27] ^ 5'b00110);           //blt
    mux_4 #(5) ctrl_readRegB_out(ctrl_readRegB, {regB_read_sel1, regB_read_sel2}, 
    fdinsn_out[26:22], fdinsn_out[21:17], fdinsn_out[16:12], 5'd0);

    //Latch regA_read and regB_read for bypassing
    wire [31:0] dxreadA, dxreadB;
    register dxreadA_out(dxreadA, {27'd0, ctrl_readRegA}, ~clock, ~stall, reset);
    register dxreadB_out(dxreadB, {27'd0, ctrl_readRegB}, ~clock, ~stall, reset);

    //Latch A
    wire [31:0] dxa_out;
    register DX_A(dxa_out, data_readRegA, ~clock, ~stall, reset);

    //Latch B
    wire [31:0] dxb_out;
    register DX_B(dxb_out, data_readRegB, ~clock, ~stall, reset);

    // Latch PC
    wire [31:0] dxpc_out;
    register DX_PC(dxpc_out, fdpc_out, ~clock, ~stall, reset);

    // ========================== //
    // ===Stalling Logic Start=== //

    //check if xm and mw holds instruction that will writeback to register
    assign load_stall =
    (~|(dxinsn_out[31:27]^5'b01000)) &&                                                             //dx is lw AND
    (((~|(fdinsn_out[31:27]^5'b00000)) &&                                                           //R-type and 
    ((~|(fdinsn_out[21:17]^dxinsn_out[26:22])) || (~|(fdinsn_out[16:12]^dxinsn_out[26:22])))) ||    //rs or rt is rd of lw

    (((~|(dxinsn_out[31:27]^5'b00101)) || (~|(dxinsn_out[31:27]^5'b01000)) || (~|(dxinsn_out[31:27]^5'b00111))) &&  //addi, lw, sw and
    (~|(fdinsn_out[21:17]^dxinsn_out[26:22]))) ||                                                                   //rs is rd of lw
    
    (((~|(fdinsn_out[31:27]^5'b00010)) || (~|(fdinsn_out[31:27]^5'b00110))) &&                      //bne,blt and 
    ((~|(fdinsn_out[21:17]^dxinsn_out[26:22])) || (~|(fdinsn_out[26:22]^dxinsn_out[26:22])))) ||    //rs or rd is rd of lw

    ((~|(fdinsn_out[31:27]^5'b00100)) &&                                                            //jr and 
    (~|(fdinsn_out[26:22]^dxinsn_out[26:22]))));                                                    //rd is rd of lw

    //choose and latch instruction. if load_stall, put a nop. else, use fd instruction
    wire [31:0] dxinsn_in, dxinsn_out;
    mux_2 dxinsn_in_out(dxinsn_in, load_stall || flush, fdinsn_out, 32'd0);
    register DX_INSN(dxinsn_out, dxinsn_in, ~clock, ~stall, reset);

    // ====Stalling Logic End==== //
    // ========================== //

    // ============================================== //
    // ================EXECUTE STAGE================= //
    // ============================================== //

    //Helper wires
    wire [31:0] alu_out, immediate, xmo_out, x_alu;
    wire [4:0] shamt, alu_op, alu_op_insn, xopcode;
    wire alu_NE, alu_LT, alu_OF, xm_exception;

    //assign immediate and extend by 15 bits
    wire [16:0] immediate_temp1;
    wire signed [31:0] immediate_temp2;
    assign immediate_temp1 = dxinsn_out[16:0];
    assign immediate_temp2 = {immediate_temp1, 15'd0};
    assign immediate = immediate_temp2 >>> 15;

    //take instructions for ALU
    assign shamt = dxinsn_out[11:7];
    assign alu_op_insn = dxinsn_out[6:2];
    assign xopcode = dxinsn_out[31:27];

    // =========================== //
    // ===Bypassing Logic Start=== //

    //Helper wires
    wire [31:0] bypass_a, bypass_b;
    wire [4:0] xm_d, mw_d;
    wire dxaEQxmd, dxaEQmwd, dxbEQxmd, dxbEQmwd, xm_writes, mw_writes, xm_jal, xm_setx, mw_jal, mw_setx;

    //if setx or exception, rd is 30. if jal, rd is 31. else rd is from instruction.
    assign xm_setx = ~|(xminsn_out[31:27] ^ 5'b10101) || xm_exception;
    assign xm_jal = ~|(xminsn_out[31:27] ^ 5'b00011);
    mux_4 #(5) xm_d_out(xm_d, {xm_setx, xm_jal}, 
    xminsn_out[26:22], 5'd31, 5'd30, 5'd0);

    assign mw_setx = ~|(mwinsn_out[31:27] ^ 5'b10101) || mw_exception;
    assign mw_jal = ~|(mwinsn_out[31:27] ^ 5'b00011);
    mux_4 #(5) mw_d_out(mw_d, {mw_setx, mw_jal}, 
    mwinsn_out[26:22], 5'd31, 5'd30, 5'd0);

    //check if xm and mw holds instruction that will writeback to register
    assign xm_writes =
    ((~|(xminsn_out[31:27]^5'b00000) && |xminsn_out) || //R-type and not nop
    (~|(xminsn_out[31:27]^5'b00101)) ||                 //addi
    (~|(xminsn_out[31:27]^5'b01000)) ||                 //lw
    (~|(xminsn_out[31:27]^5'b00011)) ||                 //jal
    (~|(xminsn_out[31:27]^5'b10101))) &&                //setx
    |xm_d;                                              //AND not writing to reg 0
    mux_2 #(1) mw_writes_out(mw_writes, |ctrl_writeReg, 1'b0, ctrl_writeEnable); //mw_writes high if not writing to r0 and writeEnable is high

    //Bypassing into A
    assign dxaEQxmd = ~|(dxreadA[4:0] ^ xm_d) && xm_writes; //if A in D/X equals rd in X/M, select XM output
    assign dxaEQmwd = ~|(dxreadA[4:0] ^ mw_d) && mw_writes; //if A in D/X equals rd in M/W, select MW output
    mux_4 bypass_a_out(bypass_a, {dxaEQxmd, dxaEQmwd}, dxa_out, data_writeReg, xmo_out, xmo_out); //if both equal, select XM output

    //Bypassing into B
    assign dxbEQxmd = ~|(dxreadB[4:0] ^ xm_d) && xm_writes; // if B in D/X equals rd in X/M, select XM output
    assign dxbEQmwd = ~|(dxreadB[4:0] ^ mw_d) && mw_writes; // if B in D/X equals rd in M/W, select MW output
    mux_4 bypass_b_out(bypass_b, {dxbEQxmd, dxbEQmwd}, dxb_out, data_writeReg, xmo_out, xmo_out); //if both equal, select XM output

    // ====Bypassing Logic End==== //
    // =========================== //

    //logic to select B or immediate. If R-type or branch, B. else, immediate.
    wire [31:0] alu_in_b;
    wire imm_B_sel, is_R, is_branch;
    assign is_branch = ~|(dxinsn_out[31:27] ^ 5'b00010) || ~|(dxinsn_out[31:27] ^ 5'b00110); //bne or blt
    assign is_R = ~|(dxinsn_out[31:27] ^ 5'b00000); //R-type
    mux_2 alu_in_B_decider(alu_in_b, is_branch || is_R, immediate, bypass_b); //if R-type or branch, use bypass_b. else, immediate
    mux_2 #(5) alu_op_decider(alu_op, is_R, 5'b00000, alu_op_insn); //if R-type, use alu_op. Else, add.

    //main ALU
    alu ALU_execute(.data_operandA(bypass_a), .data_operandB(alu_in_b), .ctrl_ALUopcode(alu_op), .ctrl_shiftamt(shamt), 
    .data_result(alu_out), .isNotEqual(alu_NE), .isLessThan(alu_LT), .overflow(alu_OF));

    //check for overflows or setx
    wire add_OF, addi_OF, sub_OF, isSetx;
    assign add_OF = ~|(dxinsn_out[31:27] ^ 5'b00000) && ~|(dxinsn_out[6:2] ^ 5'b00000) && alu_OF; //add opcode and OF
    assign addi_OF = ~|(dxinsn_out[31:27] ^ 5'b00101) && alu_OF; //addi opcode and OF
    assign sub_OF = ~|(dxinsn_out[31:27] ^ 5'b00000) && ~|(dxinsn_out[6:2] ^ 5'b00001) && alu_OF; //sub opcode and OF
    assign isSetx = ~|(dxinsn_out[31:27] ^ 5'b10101); //setx opcode

    //Overflow logic: if overflow, pick the status, not the value. Else, pick the value.
    mux_16 x_alu_out(.out(x_alu), .select({isSetx, add_OF, addi_OF, sub_OF}), 
    .in0(alu_out), .in1(32'd3), .in2(32'd2), .in3(32'd0), 
    .in4(32'd1), .in5(32'd0), .in6(32'd0), .in7(32'd0),
    .in8({5'd0, dxinsn_out[26:0]}), .in9(32'd0), .in10(32'd0), .in11(32'd0),
    .in12(32'd0), .in13(32'd0), .in14(32'd0), .in15(32'd0));

    //branch alu: PC = PC + imm + 1
    wire alu_branch_notEq, alu_branch_LT, alu_branch_OF; //temp wires
    wire [31:0] alu_branch_out;
    alu ALU_branch_out(.data_operandA(dxpc_out), .data_operandB(immediate), .ctrl_ALUopcode(5'b00000), .ctrl_shiftamt(5'd0), 
    .data_result(alu_branch_out), .isNotEqual(alu_branch_notEq), .isLessThan(alu_branch_LT), .overflow(alu_branch_OF));

    //branch logic
    wire isBranchLT, isBranchNE, branchLT_mux, branchNE_mux, branch_sel;
    assign isBranchLT = ~|(dxinsn_out[31:27] ^ 5'b00110); //isBranchLT is high if opcode is blt
    assign isBranchNE = ~|(dxinsn_out[31:27] ^ 5'b00010); //isBranchNE is high if opcode is bne
    assign branch_sel = (isBranchLT&&alu_LT) || (isBranchNE&&alu_NE); //if LT and branchLT or NE and branchNE, choose branch address

    //jump logic
    wire isJump, isJal, isJr, isBex, flush_q;
    wire [31:0] jump_decide;
    assign isJump = ~|(dxinsn_out[31:27] ^ 5'b00001);   //true if is J
    assign isJal = ~|(dxinsn_out[31:27] ^ 5'b00011);    //true if Jal (for updating r31)
    assign isJr = ~|(dxinsn_out[31:27] ^ 5'b00100);     //true if Jr
    assign isBex = ~|(dxinsn_out[31:27] ^ 5'b10110) && |bypass_a; //true if is bex and rstatus != 0
    mux_2 #(32) jump_decide_out(jump_decide, isJump || isJal || isBex, bypass_a, {5'd0, dxinsn_out[26:0]}); //if jr, rd. if J or Bex or jal, T
    assign flush_q = branch_sel || isJump || isJal || isJr || isBex; //flush fdinsn if any jumps are taken
    dffe_ref flush_out(flush, flush_q, clock, 1'b1, reset);

    //choose PC
    wire[31:0] branch_decide;
    mux_2 #(32) branch_decide_out(branch_decide, branch_sel, PC_count, alu_branch_out); //if branch, pick branch alu. else, normal PC_count
    mux_2 #(32) PC_decide_out(PC_decide, isJump || isJal || isJr || isBex, branch_decide, jump_decide); //if jump, pick jump. else normal PC_count

    //Latch B
    wire[31:0] xmb_out;
    register XM_B(xmb_out, bypass_b, ~clock, ~stall, reset);

    //Latch instruction
    wire [31:0] xminsn_out;
    register XM_INSN(xminsn_out, dxinsn_out, ~clock, ~stall, reset);

    // Latch PC
    wire [31:0] xmpc_out;
    register XM_PC(xmpc_out, dxpc_out, ~clock, ~stall, reset);

    // ================================================ //
    // ================MULTDIV (STAGE)================= //
    // ================================================ //
    //Helper wires
    wire [31:0] multdiv_out, x_multdiv, x_out;
    wire ctrl_MULT, ctrl_DIV, isMult, isDiv, multdiv_OF, multdiv_RDY, isMultdiv, multdiv_running;
    
    //multdiv
    assign isMult = ~|(dxinsn_out[31:27] ^ 5'b00000) && ~|(dxinsn_out[6:2] ^ 5'b00110); //mult opcode
    assign isDiv = ~|(dxinsn_out[31:27] ^ 5'b00000) && ~|(dxinsn_out[6:2] ^ 5'b00111); //div opcode
    assign isMultdiv = isMult || isDiv; //whether it is multdiv
    dffe_ref multdiv_running_out(.q(multdiv_running), .d(isMultdiv && ~multdiv_RDY), .clk(clock), .en(1'b1), .clr(reset));
    assign ctrl_MULT = isMult && ~multdiv_running;
    assign ctrl_DIV = isDiv && ~multdiv_running;
    multdiv multdiv_execute(.data_operandA(bypass_a), .data_operandB(bypass_b), .ctrl_MULT(ctrl_MULT), .ctrl_DIV(ctrl_DIV), 
    .clock(clock), .data_result(multdiv_out), .data_exception(multdiv_OF), .data_resultRDY(multdiv_RDY));

    //Stall logic. Wire initialized above
    assign stall = ~multdiv_RDY && (isMult || isDiv);

    //Overflow logic for multdiv: if overflow, latch the status, not the value. Else, latch the value.
    wire mult_OF, div_OF;
    assign mult_OF = isMult && multdiv_OF; //mult opcode and OF
    assign div_OF = isDiv && multdiv_OF; // div opcode and OF
    mux_4 x_multdiv_out(.out(x_multdiv), .select({mult_OF, div_OF}), .in0(multdiv_out), .in1(32'd5), .in2(32'd4), .in3(32'd0));
    
    //Decide and latch xmo. If multdiv, choose multdiv. Else, choose alu. Also latch exception.
    mux_2 x_out_out(x_out, isMultdiv, x_alu, x_multdiv);
    register XM_O(xmo_out, x_out, ~clock, ~stall, reset);
    dffe_ref XM_EXCEPTION(.q(xm_exception), .d(add_OF || addi_OF || sub_OF || mult_OF || div_OF), .clk(~clock), .en(~stall), .clr(reset));

    // ============================================= //
    // ================MEMORY STAGE================= //
    // ============================================= //

    // =========================== //
    // ===Bypassing Logic Start=== //

    //Helper wires
    wire [31:0] bypass_d;
    wire xmbEQmwd;

    //Bypassing into data mem d
    assign xmbEQmwd = ~|(xminsn_out[26:22] ^ mw_d) &&   //if B in X/M equals M/W destination (same mwd from execute bypass)
    ~|(xminsn_out[31:27] ^ 5'b00111) && mw_writes;      //and X/M is sw and register is being written to, select M/W output
    mux_2 bypass_d_out(bypass_d, xmbEQmwd, xmb_out, data_writeReg); //if both equal, select M/W output

    // ====Bypassing Logic End==== //
    // =========================== //

    //Access RAM
    assign address_dmem = xmo_out; //RAM address is from addi
    assign data = bypass_d; //RAM input, chosen from bypass
    assign wren = ~|(xminsn_out[31:27] ^ 5'b00111); //if opcode is equal to 00111 (sw), wEn high

    //Latch D
    wire [31:0] mwd_out;
    register MW_D(mwd_out, q_dmem, ~clock, ~stall, reset);

    //Latch O
    wire [31:0] mwo_out;
    register MW_O(mwo_out, xmo_out, ~clock, ~stall, reset);

    //Latch exception
    wire mw_exception;
    dffe_ref MW_EXCEPTION(.q(mw_exception), .d(xm_exception), .clk(~clock), .en(~stall), .clr(reset));

    //Latch instruction
    wire [31:0] mwinsn_out;
    register MW_INSN(mwinsn_out, xminsn_out, ~clock, ~stall, reset);
    
    // Latch PC
    wire [31:0] mwpc_out;
    register MW_PC(mwpc_out, xmpc_out, ~clock, ~stall, reset);

    // ============================================== //
    // ================WRITEBACK STAGE=============== //
    // ============================================== //

    //helper wires
    wire data_is_jal, data_is_lw, data_is_multdiv, data_is_OF_setx;

    // Set destination register. if jal, r31. if OF or setx, r30. else, rd.
    assign data_is_jal = 
    ~|(mwinsn_out[31:27] ^ 5'b00011);                                           //jal
    assign data_is_multdiv = 
    (~|(mwinsn_out[31:27] ^ 5'b00000) && ~|(mwinsn_out[6:2] ^ 5'b00110)) ||     //mult
    (~|(mwinsn_out[31:27] ^ 5'b00000) && ~|(mwinsn_out[6:2] ^ 5'b00111));       //div
    assign data_is_OF_setx = 
    mw_exception ||                                                             //exception
    ~|(mwinsn_out[31:27] ^ 5'b10101);                                           //setx opcode
    assign data_is_lw = 
    ~|(mwinsn_out[31:27] ^ 5'b01000);                                           //lw

    mux_4 #(5) ctrl_writeReg_out(.out(ctrl_writeReg), .select({data_is_OF_setx, data_is_jal}), 
    .in0(mwinsn_out[26:22]), .in1(5'd31), .in2(5'd30), .in3(5'd0));

    // select which data to send. if lw, write back memory output. if jal, write back PC+1.
    // else write back alu output (includes OF and setx).

    mux_4 #(32) data_writeReg_decider(.out(data_writeReg), .select({data_is_lw, data_is_jal}), 
    .in0(mwo_out), .in1(mwpc_out), .in2(mwd_out), .in3(32'd0));

    // Set write enable high if it's R-type (not nop), addi, load, jal, or setx
    assign ctrl_writeEnable = 
    ((~|(mwinsn_out[31:27]^5'b00000) && |mwinsn_out) || //R-type and not nop
    (~|(mwinsn_out[31:27]^5'b00101)) ||                 //addi
    data_is_lw ||                                       //lw
    data_is_jal ||                                      //jal
    (~|(mwinsn_out[31:27]^5'b10101)));                  //setx

endmodule