module alu(data_operandA, data_operandB, ctrl_ALUopcode, ctrl_shiftamt, data_result, isNotEqual, isLessThan, overflow);
        
    input [31:0] data_operandA, data_operandB;
    input [4:0] ctrl_ALUopcode, ctrl_shiftamt;

    output [31:0] data_result;
    output isNotEqual, isLessThan, overflow;

    wire [31:0] add, sub, bwAnd, bwOr, sll, sra;
    wire [31:0] negB;
    wire of_add, of_sub, of_add_check1, of_add_check2, of_sub_check1, of_sub_check2, addPos, subPos, Apos, Bpos, noCarry;
    wire zero, one;
    assign zero = 0;
    assign one = 1;

    //add
    CLA32 adder(add, data_operandA, data_operandB, zero);

    //subtract
    bitwiseNOT negB_out(negB, data_operandB);
    CLA32 subtractor(sub, data_operandA, negB, one);

    //bitwise and
    bitwiseAND and_out(bwAnd, data_operandA, data_operandB);

    //bitwise or
    bitwiseOR or_out(bwOr, data_operandA, data_operandB);

    //shift left logical
    leftBarrelShifter sll_out(sll, data_operandA, ctrl_shiftamt);

    //right shift arithmetic
    rightBarrelShifter sra_out(sra, data_operandA, ctrl_shiftamt);

    //is not equal
    or isNotEqual_out(isNotEqual, sub[0], sub[1], sub[2], sub[3], sub[4], sub[5], sub[6], 
                                          sub[7], sub[8], sub[9], sub[10], sub[11], sub[12], sub[13], 
                                          sub[14], sub[15], sub[16], sub[17], sub[18], sub[19], sub[20], 
                                          sub[21], sub[22], sub[23], sub[24], sub[25], sub[26], sub[27], 
                                          sub[28], sub[29], sub[30], sub[31]);

    //is less than
    xor isLessThan_out(isLessThan, sub[31], overflow);

    //overflow check for adding
    not Apos_out(Apos, data_operandA[31]);
    not Bpos_out(Bpos, data_operandB[31]);
    not addPos_out(addPos, add[31]);
    and of_add_check1_out(of_add_check1, Apos, Bpos, add[31]); //if A and B are positive and S is negative, there is overflow
    and of_add_check2_out(of_add_check2, data_operandA[31], data_operandB[31], addPos); //if A and B are negative and S is positive, there is overflow
    or of_add_out(of_add, of_add_check1, of_add_check2);

    //overflow check for subtracting
    not subPos_out(subPos, sub[31]);
    and of_sub_check1_out(of_sub_check1, Apos, data_operandB[31], sub[31]); //if A is positive and B is negative and S is negative, there is overflow
    and of_sub_check2_out(of_sub_check2, data_operandA[31], Bpos, subPos); //if A is negative and B is positive and S is positive, there is overflow
    or of_sub_out(of_sub, of_sub_check1, of_sub_check2);

    //decide which overflow to use
    assign overflow = ctrl_ALUopcode[0] ? of_sub : of_add;

    //decision mux
    mux_32 #(32) ALU_out(data_result, ctrl_ALUopcode, add, sub, bwAnd, bwOr, sll, sra, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
endmodule

module shiftRight1(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = A[1];
    assign S[1] = A[2];
    assign S[2] = A[3];
    assign S[3] = A[4];
    assign S[4] = A[5];
    assign S[5] = A[6];
    assign S[6] = A[7];
    assign S[7] = A[8];
    assign S[8] = A[9];
    assign S[9] = A[10];
    assign S[10] = A[11];
    assign S[11] = A[12];
    assign S[12] = A[13];
    assign S[13] = A[14];
    assign S[14] = A[15];
    assign S[15] = A[16];
    assign S[16] = A[17];
    assign S[17] = A[18];
    assign S[18] = A[19];
    assign S[19] = A[20];
    assign S[20] = A[21];
    assign S[21] = A[22];
    assign S[22] = A[23];
    assign S[23] = A[24];
    assign S[24] = A[25];
    assign S[25] = A[26];
    assign S[26] = A[27];
    assign S[27] = A[28];
    assign S[28] = A[29];
    assign S[29] = A[30];
    assign S[30] = A[31];
    assign S[31] = A[31];
endmodule

module shiftRight2(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = A[2];
    assign S[1] = A[3];
    assign S[2] = A[4];
    assign S[3] = A[5];
    assign S[4] = A[6];
    assign S[5] = A[7];
    assign S[6] = A[8];
    assign S[7] = A[9];
    assign S[8] = A[10];
    assign S[9] = A[11];
    assign S[10] = A[12];
    assign S[11] = A[13];
    assign S[12] = A[14];
    assign S[13] = A[15];
    assign S[14] = A[16];
    assign S[15] = A[17];
    assign S[16] = A[18];
    assign S[17] = A[19];
    assign S[18] = A[20];
    assign S[19] = A[21];
    assign S[20] = A[22];
    assign S[21] = A[23];
    assign S[22] = A[24];
    assign S[23] = A[25];
    assign S[24] = A[26];
    assign S[25] = A[27];
    assign S[26] = A[28];
    assign S[27] = A[29];
    assign S[28] = A[30];
    assign S[29] = A[31];
    assign S[30] = A[31];
    assign S[31] = A[31];
endmodule

module shiftRight4(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = A[4];
    assign S[1] = A[5];
    assign S[2] = A[6];
    assign S[3] = A[7];
    assign S[4] = A[8];
    assign S[5] = A[9];
    assign S[6] = A[10];
    assign S[7] = A[11];
    assign S[8] = A[12];
    assign S[9] = A[13];
    assign S[10] = A[14];
    assign S[11] = A[15];
    assign S[12] = A[16];
    assign S[13] = A[17];
    assign S[14] = A[18];
    assign S[15] = A[19];
    assign S[16] = A[20];
    assign S[17] = A[21];
    assign S[18] = A[22];
    assign S[19] = A[23];
    assign S[20] = A[24];
    assign S[21] = A[25];
    assign S[22] = A[26];
    assign S[23] = A[27];
    assign S[24] = A[28];
    assign S[25] = A[29];
    assign S[26] = A[30];
    assign S[27] = A[31];
    assign S[28] = A[31];
    assign S[29] = A[31];
    assign S[30] = A[31];
    assign S[31] = A[31];
endmodule

module shiftRight8(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = A[8];
    assign S[1] = A[9];
    assign S[2] = A[10];
    assign S[3] = A[11];
    assign S[4] = A[12];
    assign S[5] = A[13];
    assign S[6] = A[14];
    assign S[7] = A[15];
    assign S[8] = A[16];
    assign S[9] = A[17];
    assign S[10] = A[18];
    assign S[11] = A[19];
    assign S[12] = A[20];
    assign S[13] = A[21];
    assign S[14] = A[22];
    assign S[15] = A[23];
    assign S[16] = A[24];
    assign S[17] = A[25];
    assign S[18] = A[26];
    assign S[19] = A[27];
    assign S[20] = A[28];
    assign S[21] = A[29];
    assign S[22] = A[30];
    assign S[23] = A[31];
    assign S[24] = A[31];
    assign S[25] = A[31];
    assign S[26] = A[31];
    assign S[27] = A[31];
    assign S[28] = A[31];
    assign S[29] = A[31];
    assign S[30] = A[31];
    assign S[31] = A[31];
endmodule

module shiftRight16(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = A[16];
    assign S[1] = A[17];
    assign S[2] = A[18];
    assign S[3] = A[19];
    assign S[4] = A[20];
    assign S[5] = A[21];
    assign S[6] = A[22];
    assign S[7] = A[23];
    assign S[8] = A[24];
    assign S[9] = A[25];
    assign S[10] = A[26];
    assign S[11] = A[27];
    assign S[12] = A[28];
    assign S[13] = A[29];
    assign S[14] = A[30];
    assign S[15] = A[31];
    assign S[16] = A[31];
    assign S[17] = A[31];
    assign S[18] = A[31];
    assign S[19] = A[31];
    assign S[20] = A[31];
    assign S[21] = A[31];
    assign S[22] = A[31];
    assign S[23] = A[31];
    assign S[24] = A[31];
    assign S[25] = A[31];
    assign S[26] = A[31];
    assign S[27] = A[31];
    assign S[28] = A[31];
    assign S[29] = A[31];
    assign S[30] = A[31];
    assign S[31] = A[31];
endmodule

module rightBarrelShifter(S, A, shiftamt);
    //initialize
    input [31:0] A;
    input [4:0] shiftamt;
    output [31:0] S;
    wire [31:0] m1, m2, m4, m8, m16;
    wire[31:0] sh1, sh2, sh4, sh8, sh16;
    assign S = m1;

    //shifters
    shiftRight16 sR16_out(sh16, A);
    shiftRight8 sR8_out(sh8, m16);
    shiftRight4 sR4_out(sh4, m8);
    shiftRight2 sR2_out(sh2, m4);
    shiftRight1 sR1_out(sh1, m2);

    //muxes
    mux_2 #(32) first(m16, shiftamt[4], A, sh16);
    mux_2 #(32) second(m8, shiftamt[3], m16, sh8);
    mux_2 #(32) third(m4, shiftamt[2], m8, sh4);
    mux_2 #(32) fourth(m2, shiftamt[1], m4, sh2);
    mux_2 #(32) fifth(m1, shiftamt[0], m2, sh1);
endmodule

module shiftLeft1(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = 0;
    assign S[1] = A[0];
    assign S[2] = A[1];
    assign S[3] = A[2];
    assign S[4] = A[3];
    assign S[5] = A[4];
    assign S[6] = A[5];
    assign S[7] = A[6];
    assign S[8] = A[7];
    assign S[9] = A[8];
    assign S[10] = A[9];
    assign S[11] = A[10];
    assign S[12] = A[11];
    assign S[13] = A[12];
    assign S[14] = A[13];
    assign S[15] = A[14];
    assign S[16] = A[15];
    assign S[17] = A[16];
    assign S[18] = A[17];
    assign S[19] = A[18];
    assign S[20] = A[19];
    assign S[21] = A[20];
    assign S[22] = A[21];
    assign S[23] = A[22];
    assign S[24] = A[23];
    assign S[25] = A[24];
    assign S[26] = A[25];
    assign S[27] = A[26];
    assign S[28] = A[27];
    assign S[29] = A[28];
    assign S[30] = A[29];
    assign S[31] = A[30];
endmodule

module shiftLeft2(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = 0;
    assign S[1] = 0;
    assign S[2] = A[0];
    assign S[3] = A[1];
    assign S[4] = A[2];
    assign S[5] = A[3];
    assign S[6] = A[4];
    assign S[7] = A[5];
    assign S[8] = A[6];
    assign S[9] = A[7];
    assign S[10] = A[8];
    assign S[11] = A[9];
    assign S[12] = A[10];
    assign S[13] = A[11];
    assign S[14] = A[12];
    assign S[15] = A[13];
    assign S[16] = A[14];
    assign S[17] = A[15];
    assign S[18] = A[16];
    assign S[19] = A[17];
    assign S[20] = A[18];
    assign S[21] = A[19];
    assign S[22] = A[20];
    assign S[23] = A[21];
    assign S[24] = A[22];
    assign S[25] = A[23];
    assign S[26] = A[24];
    assign S[27] = A[25];
    assign S[28] = A[26];
    assign S[29] = A[27];
    assign S[30] = A[28];
    assign S[31] = A[29];
endmodule

module shiftLeft4(S, A);
    input [31:0] A;
    output [31:0] S;
    
    assign S[0] = 0;
    assign S[1] = 0;
    assign S[2] = 0;
    assign S[3] = 0;
    assign S[4] = A[0];
    assign S[5] = A[1];
    assign S[6] = A[2];
    assign S[7] = A[3];
    assign S[8] = A[4];
    assign S[9] = A[5];
    assign S[10] = A[6];
    assign S[11] = A[7];
    assign S[12] = A[8];
    assign S[13] = A[9];
    assign S[14] = A[10];
    assign S[15] = A[11];
    assign S[16] = A[12];
    assign S[17] = A[13];
    assign S[18] = A[14];
    assign S[19] = A[15];
    assign S[20] = A[16];
    assign S[21] = A[17];
    assign S[22] = A[18];
    assign S[23] = A[19];
    assign S[24] = A[20];
    assign S[25] = A[21];
    assign S[26] = A[22];
    assign S[27] = A[23];
    assign S[28] = A[24];
    assign S[29] = A[25];
    assign S[30] = A[26];
    assign S[31] = A[27];
endmodule

module shiftLeft8(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = 0;
    assign S[1] = 0;
    assign S[2] = 0;
    assign S[3] = 0;
    assign S[4] = 0;
    assign S[5] = 0;
    assign S[6] = 0;
    assign S[7] = 0;
    assign S[8] = A[0];
    assign S[9] = A[1];
    assign S[10] = A[2];
    assign S[11] = A[3];
    assign S[12] = A[4];
    assign S[13] = A[5];
    assign S[14] = A[6];
    assign S[15] = A[7];
    assign S[16] = A[8];
    assign S[17] = A[9];
    assign S[18] = A[10];
    assign S[19] = A[11];
    assign S[20] = A[12];
    assign S[21] = A[13];
    assign S[22] = A[14];
    assign S[23] = A[15];
    assign S[24] = A[16];
    assign S[25] = A[17];
    assign S[26] = A[18];
    assign S[27] = A[19];
    assign S[28] = A[20];
    assign S[29] = A[21];
    assign S[30] = A[22];
    assign S[31] = A[23];
endmodule

module shiftLeft16(S, A);
    input [31:0] A;
    output [31:0] S;

    assign S[0] = 0;
    assign S[1] = 0;
    assign S[2] = 0;
    assign S[3] = 0;
    assign S[4] = 0;
    assign S[5] = 0;
    assign S[6] = 0;
    assign S[7] = 0;
    assign S[8] = 0;
    assign S[9] = 0;
    assign S[10] = 0;
    assign S[11] = 0;
    assign S[12] = 0;
    assign S[13] = 0;
    assign S[14] = 0;
    assign S[15] = 0;
    assign S[16] = A[0];
    assign S[17] = A[1];
    assign S[18] = A[2];
    assign S[19] = A[3];
    assign S[20] = A[4];
    assign S[21] = A[5];
    assign S[22] = A[6];
    assign S[23] = A[7];
    assign S[24] = A[8];
    assign S[25] = A[9];
    assign S[26] = A[10];
    assign S[27] = A[11];
    assign S[28] = A[12];
    assign S[29] = A[13];
    assign S[30] = A[14];
    assign S[31] = A[15];
endmodule

module leftBarrelShifter(S, A, shiftamt);
    //initialize
    input [31:0] A;
    input [4:0] shiftamt;
    output [31:0] S;
    wire [31:0] m1, m2, m4, m8, m16;
    wire[31:0] sh1, sh2, sh4, sh8, sh16;
    assign S = m1;

    //shifters
    shiftLeft16 sL16_out(sh16, A);
    shiftLeft8 sL8_out(sh8, m16);
    shiftLeft4 sL4_out(sh4, m8);
    shiftLeft2 sL2_out(sh2, m4);
    shiftLeft1 sL1_out(sh1, m2);

    //muxes
    mux_2 #(32) first(m16, shiftamt[4], A, sh16);
    mux_2 #(32) second(m8, shiftamt[3], m16, sh8);
    mux_2 #(32) third(m4, shiftamt[2], m8, sh4);
    mux_2 #(32) fourth(m2, shiftamt[1], m4, sh2);
    mux_2 #(32) fifth(m1, shiftamt[0], m2, sh1);
endmodule

module bitwiseAND(S, A, B);
    input [31:0] A, B;
    output [31:0] S;
    and s0(S[0],A[0],B[0]);
    and s1(S[1],A[1],B[1]);
    and s2(S[2],A[2],B[2]);
    and s3(S[3],A[3],B[3]);
    and s4(S[4],A[4],B[4]);
    and s5(S[5],A[5],B[5]);
    and s6(S[6],A[6],B[6]);
    and s7(S[7],A[7],B[7]);
    and s8(S[8],A[8],B[8]);
    and s9(S[9],A[9],B[9]);
    and s10(S[10],A[10],B[10]);
    and s11(S[11],A[11],B[11]);
    and s12(S[12],A[12],B[12]);
    and s13(S[13],A[13],B[13]);
    and s14(S[14],A[14],B[14]);
    and s15(S[15],A[15],B[15]);
    and s16(S[16],A[16],B[16]);
    and s17(S[17],A[17],B[17]);
    and s18(S[18],A[18],B[18]);
    and s19(S[19],A[19],B[19]);
    and s20(S[20],A[20],B[20]);
    and s21(S[21],A[21],B[21]);
    and s22(S[22],A[22],B[22]);
    and s23(S[23],A[23],B[23]);
    and s24(S[24],A[24],B[24]);
    and s25(S[25],A[25],B[25]);
    and s26(S[26],A[26],B[26]);
    and s27(S[27],A[27],B[27]);
    and s28(S[28],A[28],B[28]);
    and s29(S[29],A[29],B[29]);
    and s30(S[30],A[30],B[30]);
    and s31(S[31],A[31],B[31]);
endmodule

module bitwiseOR(S, A, B);
    input [31:0] A, B;
    output [31:0] S;
    or s0(S[0],A[0],B[0]);
    or s1(S[1],A[1],B[1]);
    or s2(S[2],A[2],B[2]);
    or s3(S[3],A[3],B[3]);
    or s4(S[4],A[4],B[4]);
    or s5(S[5],A[5],B[5]);
    or s6(S[6],A[6],B[6]);
    or s7(S[7],A[7],B[7]);
    or s8(S[8],A[8],B[8]);
    or s9(S[9],A[9],B[9]);
    or s10(S[10],A[10],B[10]);
    or s11(S[11],A[11],B[11]);
    or s12(S[12],A[12],B[12]);
    or s13(S[13],A[13],B[13]);
    or s14(S[14],A[14],B[14]);
    or s15(S[15],A[15],B[15]);
    or s16(S[16],A[16],B[16]);
    or s17(S[17],A[17],B[17]);
    or s18(S[18],A[18],B[18]);
    or s19(S[19],A[19],B[19]);
    or s20(S[20],A[20],B[20]);
    or s21(S[21],A[21],B[21]);
    or s22(S[22],A[22],B[22]);
    or s23(S[23],A[23],B[23]);
    or s24(S[24],A[24],B[24]);
    or s25(S[25],A[25],B[25]);
    or s26(S[26],A[26],B[26]);
    or s27(S[27],A[27],B[27]);
    or s28(S[28],A[28],B[28]);
    or s29(S[29],A[29],B[29]);
    or s30(S[30],A[30],B[30]);
    or s31(S[31],A[31],B[31]);
endmodule

module bitwiseNOT(S, A);
    input [31:0] A;
    output [31:0] S;

    not s0(S[0], A[0]);
    not s1(S[1], A[1]);
    not s2(S[2], A[2]);
    not s3(S[3], A[3]);
    not s4(S[4], A[4]);
    not s5(S[5], A[5]);
    not s6(S[6], A[6]);
    not s7(S[7], A[7]);
    not s8(S[8], A[8]);
    not s9(S[9], A[9]);
    not s10(S[10], A[10]);
    not s11(S[11], A[11]);
    not s12(S[12], A[12]);
    not s13(S[13], A[13]);
    not s14(S[14], A[14]);
    not s15(S[15], A[15]);
    not s16(S[16], A[16]);
    not s17(S[17], A[17]);
    not s18(S[18], A[18]);
    not s19(S[19], A[19]);
    not s20(S[20], A[20]);
    not s21(S[21], A[21]);
    not s22(S[22], A[22]);
    not s23(S[23], A[23]);
    not s24(S[24], A[24]);
    not s25(S[25], A[25]);
    not s26(S[26], A[26]);
    not s27(S[27], A[27]);
    not s28(S[28], A[28]);
    not s29(S[29], A[29]);
    not s30(S[30], A[30]);
    not s31(S[31], A[31]);
endmodule

module CLA8(S, G, P, A, B, c0);
    // initialization
    input [7:0] A, B;
    input c0;
    output [7:0] S;
    output G, P;
    wire [7:0] g, p;
    wire [8:0] c;
    wire ors_c1;
    wire [1:0] ors_c2;
    wire [2:0] ors_c3;
    wire [3:0] ors_c4;
    wire [4:0] ors_c5;
    wire [5:0] ors_c6;
    wire [6:0] ors_c7;
    wire [7:0] ors_c8;
    wire [6:0] ors_G;
    assign c[0] = c0;

    //find g, p, and s
    and g0_out(g[0], A[0], B[0]);
    and g1_out(g[1], A[1], B[1]);
    and g2_out(g[2], A[2], B[2]);
    and g3_out(g[3], A[3], B[3]);
    and g4_out(g[4], A[4], B[4]);
    and g5_out(g[5], A[5], B[5]);
    and g6_out(g[6], A[6], B[6]);
    and g7_out(g[7], A[7], B[7]);
    or p0_out(p[0], A[0], B[0]);
    or p1_out(p[1], A[1], B[1]);
    or p2_out(p[2], A[2], B[2]);
    or p3_out(p[3], A[3], B[3]);
    or p4_out(p[4], A[4], B[4]);
    or p5_out(p[5], A[5], B[5]);
    or p6_out(p[6], A[6], B[6]);
    or p7_out(p[7], A[7], B[7]);
    xor s0_out(S[0], A[0], B[0], c[0]);
    xor s1_out(S[1], A[1], B[1], c[1]);
    xor s2_out(S[2], A[2], B[2], c[2]);
    xor s3_out(S[3], A[3], B[3], c[3]);
    xor s4_out(S[4], A[4], B[4], c[4]);
    xor s5_out(S[5], A[5], B[5], c[5]);
    xor s6_out(S[6], A[6], B[6], c[6]);
    xor s7_out(S[7], A[7], B[7], c[7]);

    //find c1-c8
    and ors_c1_out(ors_c1, p[0], c0);
    or c1_out(c[1], g[0], ors_c1);
    
    and ors_c20_out(ors_c2[0], p[1], g[0]);
    and ors_c21_out(ors_c2[1], p[1], p[0], c0);
    or c2_out(c[2], g[1], ors_c2[0], ors_c2[1]);

    and ors_c30_out(ors_c3[0], p[2], g[1]);
    and ors_c31_out(ors_c3[1], p[2], p[1], g[0]);
    and ors_c32_out(ors_c3[2], p[2], p[1], p[0], c0);
    or c3_out(c[3], g[2], ors_c3[2], ors_c3[1], ors_c3[0]);

    and ors_c40_out(ors_c4[0], p[3], g[2]);
    and ors_c41_out(ors_c4[1], p[3], p[2], g[1]);
    and ors_c42_out(ors_c4[2], p[3], p[2], p[1], g[0]);
    and ors_c43_out(ors_c4[3], p[3], p[2], p[1], p[0], c0);
    or c4_out(c[4], g[3], ors_c4[3], ors_c4[2], ors_c4[1], ors_c4[0]);

    and ors_c50_out(ors_c5[0], p[4], g[3]);
    and ors_c51_out(ors_c5[1], p[4], p[3], g[2]);
    and ors_c52_out(ors_c5[2], p[4], p[3], p[2], g[1]);
    and ors_c53_out(ors_c5[3], p[4], p[3], p[2], p[1], g[0]);
    and ors_c54_out(ors_c5[4], p[4], p[3], p[2], p[1], p[0], c0);
    or c5_out(c[5], g[4], ors_c5[4], ors_c5[3], ors_c5[2], ors_c5[1], ors_c5[0]);

    and ors_c60_out(ors_c6[0], p[5], g[4]);
    and ors_c61_out(ors_c6[1], p[5], p[4], g[3]);
    and ors_c62_out(ors_c6[2], p[5], p[4], p[3], g[2]);
    and ors_c63_out(ors_c6[3], p[5], p[4], p[3], p[2], g[1]);
    and ors_c64_out(ors_c6[4], p[5], p[4], p[3], p[2], p[1], g[0]);
    and ors_c65_out(ors_c6[5], p[5], p[4], p[3], p[2], p[1], p[0], c0);
    or c6_out(c[6], g[5], ors_c6[5], ors_c6[4], ors_c6[3], ors_c6[2], ors_c6[1], ors_c6[0]);

    and ors_c70_out(ors_c7[0], p[6], g[5]);
    and ors_c71_out(ors_c7[1], p[6], p[5], g[4]);
    and ors_c72_out(ors_c7[2], p[6], p[5], p[4], g[3]);
    and ors_c73_out(ors_c7[3], p[6], p[5], p[4], p[3], g[2]);
    and ors_c74_out(ors_c7[4], p[6], p[5], p[4], p[3], p[2], g[1]);
    and ors_c75_out(ors_c7[5], p[6], p[5], p[4], p[3], p[2], p[1], g[0]);
    and ors_c76_out(ors_c7[6], p[6], p[5], p[4], p[3], p[2], p[1], p[0], c0);
    or c7_out(c[7], g[6], ors_c7[6], ors_c7[5], ors_c7[4], ors_c7[3], ors_c7[2], ors_c7[1], ors_c7[0]);

    and ors_c80_out(ors_c8[0], p[7], g[6]); 
    and ors_c81_out(ors_c8[1], p[7], p[6], g[5]); 
    and ors_c82_out(ors_c8[2], p[7], p[6], p[5], g[4]); 
    and ors_c83_out(ors_c8[3], p[7], p[6], p[5], p[4], g[3]); 
    and ors_c84_out(ors_c8[4], p[7], p[6], p[5], p[4], p[3], g[2]); 
    and ors_c85_out(ors_c8[5], p[7], p[6], p[5], p[4], p[3], p[2], g[1]); 
    and ors_c86_out(ors_c8[6], p[7], p[6], p[5], p[4], p[3], p[2], p[1], g[0]); 
    and ors_c87_out(ors_c8[7], p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0], c0); 
    or c8_out(c[8], g[7], ors_c8[7], ors_c8[6], ors_c8[5], ors_c8[4], ors_c8[3], ors_c8[2], ors_c8[1], ors_c8[0]); 
    
    //find G, P 
    or G_out(G, g[7], ors_c8[6], ors_c8[5], ors_c8[4], ors_c8[3], ors_c8[2], ors_c8[1], ors_c8[0]);
    and P_out(P, p[7], p[6], p[5], p[4], p[3], p[2], p[1], p[0]);
endmodule

/*
c1 = g0 + p0c0
c2 = g1 + p1g0 + p1p0c0
c3 = g2 + p2g1 + p2p1g0 + p2p1p0c0
c4 = g3 + p3g2 + p3p2g1 + p3p2p1g0 + p3p2p1p0c0
c5 = g4 + p4g3 + p4p3g2 + p4p3p2g1 + p4p3p2p1g0 + p4p3p2p1p0c0
c6 = g5 + p5g4 + p5p4g3 + p5p4p3g2 + p5p4p3p2g1 + p5p4p3p2p1g0 + p5p4p3p2p1p0c0
c7 = g6 + p6g5 + p6p5g4 + p6p5p4g3 + p6p5p4p3g2 + p6p5p4p3p2g1 + p6p5p4p3p2p1g0 + p6p5p4p3p2p1p0c0
c8 = g7 + p7g6 + p7p6g5 + p7p6p5g4 + p7p6p5p4g3 + p7p6p5p4p3g2 + p7p6p5p4p3p2g1 + p7p6p5p4p3p2p1g0 + p7p6p5p4p3p2p1p0c0
*/

module CLA32(S, A, B, c0);
    //initialization
    input [31:0] A, B;
    input c0;
    output [31:0] S;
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
endmodule
