module multdiv(
	data_operandA, data_operandB, 
	ctrl_MULT, ctrl_DIV, 
	clock, 
	data_result, data_exception, data_resultRDY);

    input [31:0] data_operandA, data_operandB;
    input ctrl_MULT, ctrl_DIV, clock;

    output [31:0] data_result;
    output data_exception, data_resultRDY;

    wire [31:0] negA, negB, divA, divB, negDivOut, divOut, quotient, product;
    wire quotient_select, isProduct_in, isProduct, isQuotient_in, isQuotient;
    wire dataReady_mult, dataReady_div, overflow_mult, overflow_div, pqDecider;

    //if division is with negative numbers, switch to positive. then select correct signed quotient.
    CLA32 negA_out(negA, ~data_operandA, 32'b0, 1'b1);
    CLA32 negB_out(negB, ~data_operandB, 32'b0, 1'b1);
    mux_2 #(32) divA_out(divA, data_operandA[31], data_operandA, negA);
    mux_2 #(32) divB_out(divB, data_operandB[31], data_operandB, negB);
    CLA32 negDivOut_out(negDivOut, ~divOut, 32'b0, 1'b1);
    xor quotient_select_out(quotient_select, data_operandA[31], data_operandB[31]);
    mux_2 #(32) quotient_out(quotient, quotient_select, divOut, negDivOut);

    //get product and quotient
    mult mult_out(product, data_operandA, data_operandB, clock, ctrl_MULT, dataReady_mult, overflow_mult);
    div div_out(divOut, divA, divB, clock, ctrl_DIV, dataReady_div, overflow_div);

    //isProduct ctrl_DIV   isProduct
    //0         0          x
    //0         1          0
    //1         0          1
    //1         1          0

    or isProduct_in_out(isProduct_in, isProduct, ctrl_MULT);
    assign pqDecider = (~ctrl_DIV) && isProduct_in;
    dffe_ref isProduct_out(isProduct, pqDecider, clock, 1'b1, 1'b0);
    // or isQuotient_in_out(isQuotient_in, isQuotient, ctrl_DIV);
    // dffe_ref isQuotient_out(isQuotient, isQuotient_in, clock, 1'b1, 1'b0);

    mux_2 #(32) data_result_out(data_result, isProduct, quotient, product);
    assign data_resultRDY = isProduct ? dataReady_mult : dataReady_div;
    assign data_exception = isProduct ? overflow_mult : overflow_div;
endmodule

module div(quotient, dividend, divisor, clk, ctrl_DIV, dataReady, exception);
    input [31:0] dividend, divisor;
    input clk, ctrl_DIV;
    output [31:0] quotient;
    output dataReady, exception;

    wire [63:0] AQ_q, AQ_d, AQ_shifted, AQ_new, AQ_temp;
    wire [31:0] AQ_sum, add, sub;
    wire [4:0] count;
    wire q0_bool;

    //outputs
    assign dataReady = &count;
    assign exception = |divisor ? 1'b0 : 1'b1;
    assign quotient = AQ_new[31:0];

    //counter to 32. reset at ctrl_DIV
    counter count_out(count, clk, ctrl_DIV);

    //assign AQ_d to initial value if ctrl_DIV is high, or make it the sum at the top and shifted at bottom
    // mux_2 #(32) AQ_d_hi_out(AQ_d[63:32], ctrl_DIV, AQ_new[63:32], 32'd0);
    // mux_2 #(32) AQ_d_lo_out(AQ_d[31:0], ctrl_DIV, AQ_new[31:0], dividend);
    mux_2 #(64) AQ_d_out(AQ_d, ctrl_DIV, AQ_new, {32'd0, dividend});

    //shift AQ_q left by 1
    assign AQ_shifted = AQ_q<< 1;

    //add
    CLA32 adder(add, AQ_shifted[63:32], divisor, 1'b0);
    //subtract
    CLA32 subtractor(sub, AQ_shifted[63:32], ~divisor, 1'b1);
    //decision mux
    mux_2 #(32) partProd_sum_out(AQ_sum, AQ_shifted[63], sub, add);

    //decide q0
    assign AQ_new = AQ_sum[31] ? {AQ_sum, AQ_shifted[31:1], 1'b0} : {AQ_sum, AQ_shifted[31:1], 1'b1};

    //memory that holds AQ
    register AQ_q_hi_reg(AQ_q[63:32], AQ_d[63:32], clk, ~dataReady, 1'b0);
    register AQ_q_lo_reg(AQ_q[31:0], AQ_d[31:0], clk, ~dataReady, 1'b0);
endmodule

module mult(product, multiplicand, multiplier, clk, ctrl_MULT, dataReady, overflow);
    input [31:0] multiplicand, multiplier;
    input clk, ctrl_MULT;
    output [31:0] product;
    output dataReady, overflow;

	wire [32:0] add, add2, sub, sub2, partProd_sum;
    wire [65:0] partProd_q, partProd_d, partProd_shifted;
    wire [4:0] count;

    // for GTKwave
    // wire [31:0] upper, lower;
    // wire last;
    // assign upper = partProd_d[64:33];
    // assign lower = partProd_d[32:1];
    // assign last = partProd_d[0];
    
    //outputs
    assign dataReady = &count[3:0]; //once counter reaches 16, stop.
    assign product = partProd_d[32:1];
    assign overflow = ~(&partProd_d[64:32] || ~(|partProd_d[64:32])); // overflow check of first n+1 bits
    
    counter count_out(count, clk, ctrl_MULT); //counter to 32. reset at ctrl_MULT

    //shift output of partProd_sum with same lower bits by 2.
    wire signed [65:0] temp;
    assign temp = {partProd_sum, partProd_q[32:0]};
    assign partProd_shifted = temp >>> 2;

    //assign partProd_d to initial value if ctrl_MULT is high, or make it the shifted partial product
    mux_2 #(66) partProd_d_out(partProd_d, ctrl_MULT, partProd_shifted, {1'b0, 32'd0, multiplier, 1'b0});
    
    //memory that holds partial product
    dffe_ref partProd_q_extra2(partProd_q[65], partProd_d[65], clk, ~dataReady, 1'b0);
    register partProd_q_hi_reg(partProd_q[64:33], partProd_d[64:33], clk, ~dataReady, 1'b0);
    register partProd_q_lo_reg(partProd_q[32:1], partProd_d[32:1], clk, ~dataReady, 1'b0);
    dffe_ref partProd_q_extra(partProd_q[0], partProd_d[0], clk, ~dataReady, 1'b0);

    //add
    CLA33 adder(add, partProd_q[65:33], {multiplicand[31], multiplicand}, 1'b0);
    //double add
    CLA33 adder2(add2, partProd_q[65:33], {multiplicand, 1'b0}, 1'b0);
    //subtract
    CLA33 subtractor(sub, partProd_q[65:33], ~{multiplicand[31], multiplicand}, 1'b1);
    //double subtract
    CLA33 subtractor2(sub2, partProd_q[65:33], ~{multiplicand, 1'b0}, 1'b1);
    //decision muxes
    mux_8 #(33) partProd_sum_out(partProd_sum, partProd_q[2:0], partProd_q[65:33], add, add, add2, sub2, sub, sub, partProd_q[65:33]);
endmodule

module counter(q, clk, clr);
    input clk, clr;
    output [4:0] q;

    tff tff_0(q[0], 1'b1, clk, 1'b1, clr);
    tff tff_1(q[1], q[0], clk, 1'b1, clr);
    tff tff_2(q[2], q[1]&q[0], clk, 1'b1, clr);
    tff tff_3(q[3], q[2]&q[1]&q[0], clk, 1'b1, clr);
    tff tff_4(q[4], q[3]&q[2]&q[1]&q[0], clk, 1'b1, clr);
endmodule

module tff(q, t, clk, en, clr);
    input t, clk, en, clr;
    output q;

    wire notq, notT, and1, and2, or1;

    not notq_out(notq, q);
    not notT_out(notT, t);
    and and1_out(and1, q, notT);
    and and2_out(and2, notq, t);
    or or1_out(or1, and1, and2);

    dffe_ref q_out(q, or1, clk, en, clr);
endmodule

module CLA33(S, A, B, c0);
    //initialization
    input [32:0] A, B;
    input c0;
    output [32:0] S;
    wire [3:0] G, P;
    wire c8, c16, c24, c32;
    wire ors_c8;
    wire [1:0] ors_c16;
    wire [2:0] ors_c24;
    wire [3:0] ors_c32;

    //get all the carries
    and ors_c8_out(ors_c8, P[0], c0);
    or c8_out(c8, G[0], ors_c8);

    and ors_c160_out(ors_c16[0], P[1], G[0]);
    and ors_c161_out(ors_c16[1], P[1], P[0], c0);
    or c16_out(c16, G[1], ors_c16[1], ors_c16[0]);

    and ors_c240_out(ors_c24[0], P[2], G[1]);
    and ors_c241_out(ors_c24[1], P[2], P[1], G[0]);
    and ors_c242_out(ors_c24[2], P[2], P[1], P[0], c0);
    or c24_out(c24, G[2], ors_c24[2], ors_c24[1], ors_c24[0]);

    //get overflow
    and ors_c320_out(ors_c32[0], P[3], G[2]);
    and ors_c321_out(ors_c32[1], P[3], P[2], G[1]);
    and ors_c322_out(ors_c32[2], P[3], P[2], P[1], G[0]);
    and ors_c323_out(ors_c32[3], P[3], P[2], P[1], P[0], c0);
    or c32_out(c32, G[3], ors_c32[3], ors_c32[2], ors_c32[1], ors_c32[0]);

    // get the sum
    CLA8 first(S[7:0], G[0], P[0], A[7:0], B[7:0], c0);
    CLA8 second(S[15:8], G[1], P[1], A[15:8], B[15:8], c8);
    CLA8 third(S[23:16], G[2], P[2], A[23:16], B[23:16], c16);
    CLA8 fourth(S[31:24], G[3], P[3], A[31:24], B[31:24], c24);

    //33rd bit
    wire xor1;
    xor xor1_out(xor1, A[32], B[32]);
    xor S_out(S[32], xor1, c32);
endmodule

module mux_2 #(parameter WIDTH = 32) (out, select, in0, in1);
    input select;
    input [WIDTH-1:0] in0, in1;
    output [WIDTH-1:0] out;
    assign out = select ? in1 : in0;
endmodule

module mux_4 #(parameter WIDTH = 32) (out, select, in0, in1, in2, in3);
    input [1:0] select;
    input [WIDTH-1:0] in0, in1, in2, in3;
    output [WIDTH-1:0] out;
    wire [WIDTH-1:0] w1,w2;
    mux_2 #(WIDTH)
        first_top(w1, select[0], in0, in1);
    mux_2 #(WIDTH)
        second_top(w2, select[0], in2, in3);
    mux_2 #(WIDTH)
        second(out, select[1], w1, w2);
endmodule

module mux_8 #(parameter WIDTH = 32) (out, select, in0, in1, in2, in3, in4, in5, in6, in7);
    input [2:0] select;
    input [WIDTH-1:0] in0, in1, in2, in3, in4, in5, in6, in7;
    output [WIDTH-1:0] out;
    wire [WIDTH-1:0] w1, w2;
    mux_4 #(WIDTH)
        first_top(w1, select[1:0], in0, in1, in2, in3);
    mux_4 #(WIDTH)
        second_top(w2, select[1:0], in4, in5, in6, in7);
    mux_2 #(WIDTH)
        second(out, select[2], w1, w2);
endmodule

module mux_16 #(parameter WIDTH = 32) (out, select, in0, in1, in2, in3, in4, in5, in6, in7, in8, in9, in10, in11, in12, in13, in14, in15);
    input [3:0] select;
    input [WIDTH-1:0] in0, in1, in2, in3, in4, in5, in6, in7, in8, in9, in10, in11, in12, in13, in14, in15;
    output [WIDTH-1:0] out;
    wire [WIDTH-1:0] w1, w2;
    mux_8 #(WIDTH)
        first_top(w1, select[2:0], in0, in1, in2, in3, in4, in5, in6, in7);
    mux_8 #(WIDTH)
        second_top(w2, select[2:0], in8, in9, in10, in11, in12, in13, in14, in15);
    mux_2 #(WIDTH)
        second(out, select[3], w1, w2);
endmodule

module mux_32 #(parameter WIDTH = 32) (out, select, in0, in1, in2, in3, in4, in5, in6, in7, in8, in9, in10, in11, in12, in13, in14, in15, in16, in17, in18, in19, in20, in21, in22, in23, in24, in25, in26, in27, in28, in29, in30, in31);
    input [4:0] select;
    input [WIDTH-1:0] in0, in1, in2, in3, in4, in5, in6, in7, in8, in9, in10, in11, in12, in13, in14, in15, in16, in17, in18, in19, in20, in21, in22, in23, in24, in25, in26, in27, in28, in29, in30, in31;
    output [WIDTH-1:0] out;
    wire [WIDTH-1:0] w1, w2, w3, w4;
    mux_8 #(WIDTH)
        first_top(w1, select[2:0], in0, in1, in2, in3, in4, in5, in6, in7);
    mux_8 #(WIDTH)
        second_top(w2, select[2:0], in8, in9, in10, in11, in12, in13, in14, in15);
    mux_8 #(WIDTH)
        third_top(w3, select[2:0], in16, in17, in18, in19, in20, in21, in22, in23);
    mux_8 #(WIDTH)
        fourth_top(w4, select[2:0], in24, in25, in26, in27, in28, in29, in30, in31);
    mux_4 #(WIDTH)
        second(out, select[4:3], w1, w2, w3, w4);
endmodule