module regfile (
	clock,
	ctrl_writeEnable, ctrl_reset, ctrl_writeReg,
	ctrl_readRegA, ctrl_readRegB, data_writeReg,
	data_readRegA, data_readRegB
);

	input clock, ctrl_writeEnable, ctrl_reset;
	input [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	input [31:0] data_writeReg;

	output [31:0] data_readRegA, data_readRegB;

	wire [31:0] hotA, hotB, hotW, write_select, reg0;

	decoder32 hotA_out(hotA, ctrl_readRegA, 1'b1);
	decoder32 hotB_out(hotB, ctrl_readRegB, 1'b1);
	decoder32 hotW_out(hotW, ctrl_writeReg, 1'b1);
	
	assign reg0 = 32'b11111111111111111111111111111110;

	genvar c;
	generate
		for (c = 0; c <= 31; c = c+1) begin: loop1
			and and_out(write_select[c], ctrl_writeEnable, hotW[c], reg0[c]);
			regTri reg_out(data_writeReg, clock, ctrl_reset, write_select[c], hotA[c], data_readRegA, hotB[c], data_readRegB);
		end
	endgenerate

endmodule

module decoder32(out, select, enable);
	input [4:0] select;
	input enable;
	output [31:0] out;
	assign out = enable << select;
endmodule

module regTri(d, clk, clr, in_enable, outA_enable, outA, outB_enable, outB);
	input clk, clr, in_enable, outA_enable, outB_enable;
	input [31:0] d;
	output [31:0] outA, outB;
	wire [31:0] q;
	wire clk_enable;

	register reg_out(q, d, clk, in_enable, clr);
	assign outA = outA_enable ? q : 32'bz;
	assign outB = outB_enable ? q : 32'bz;
endmodule

module register(q, d, clk, en, clr);
	input clk, en, clr;
	input [31:0] d;
	output [31:0] q;
	genvar c;
	generate
		for (c = 0; c <= 31; c = c+1) begin: loop1
			dffe_ref reg_out(q[c], d[c], clk, en, clr);
		end
	endgenerate
endmodule