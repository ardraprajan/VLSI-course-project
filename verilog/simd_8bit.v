`timescale 1ns / 1ps

module d_ff_in_8bit(a, b, simd_mode, cin, clk, a_ff, b_ff, simd_mode_ff, cin_ff);

    input[7:0] a, b;
    input simd_mode, cin, clk;
    output reg [7:0] a_ff, b_ff;
    output reg simd_mode_ff, cin_ff;

    always @(posedge clk)
    begin
        a_ff <= a;
        b_ff <= b;
        simd_mode_ff <= simd_mode;
        cin_ff <= cin;
    end

endmodule

module cla_logic(a_ff, b_ff, cin, s, cout);

    input[3:0] a_ff, b_ff;
    input cin;
    output[3:0] s;
    output cout;

    wire[3:0] p,g;
    wire[4:0] c;

    assign p = a_ff^b_ff;
    assign g = a_ff&b_ff;

    assign c[0] = cin;
    assign c[1] = g[0] | (p[0]&c[0]);
    assign c[2] = g[1] | (p[1]&g[0]) | (p[1]&p[0]&c[0]);
    assign c[3] = g[2] | (p[2]&g[1]) | (p[2]&p[1]&g[0]) | (p[2]&p[1]&p[0]&c[0]);
    assign c[4] = g[3] | (p[3]&g[2]) | (p[3]&p[2]&g[1]) | (p[3]&p[2]&p[1]&g[0]) | (p[3]&p[2]&p[1]&p[0]&c[0]);

    assign s = p^c[3:0];
    assign cout = c[4];

endmodule

module simd_8bit_logic(a, b, simd_mode, cin, final_sum, final_cout);

    input[7:0] a, b;
    input simd_mode, cin;

    output[7:0] final_sum;
    output final_cout;

    wire[3:0] sum0, sum1;
    wire cout0, cout1;
    wire p0, g0;
    wire cin1;

    wire[3:0] p_blk0, g_blk0, p_blk1, g_blk1;
    wire rp1, rg1;

    assign p_blk0 = a[3:0]^b[3:0];
    assign g_blk0 = a[3:0]&b[3:0];
    assign p0 = &p_blk0;
    assign g0 = g_blk0[3] | (p_blk0[3]&g_blk0[2]) | (p_blk0[3]&p_blk0[2]&g_blk0[1]) | (p_blk0[3]&p_blk0[2]&p_blk0[1]&g_blk0[0]);

    assign p_blk1 = a[7:4]^b[7:4];
    assign g_blk1 = a[7:4]&b[7:4];
    assign rp1 = (~simd_mode) & (&p_blk1);
    assign rg1 = (~simd_mode) & (g_blk1[3] | ((a[7]|b[7]) & (g_blk1[2] | (p_blk1[2]&g_blk1[1]) | (p_blk1[2]&p_blk1[1]&g_blk1[0]))));

    assign cin1 = (~simd_mode) & (g0 | (p0 & cin));

    cla_logic cla0(a[3:0], b[3:0], cin, sum0, cout0);
    cla_logic cla1(a[7:4], b[7:4], cin1, sum1, cout1);

    assign final_sum = {sum1, sum0};
    assign final_cout = rg1 | (g0 & rp1) | (cin & p0 & rp1);

endmodule

module d_ff_out_8bit(s_in, cout_in, clk, final_sum, final_cout);

    input[7:0] s_in;
    input cout_in, clk;
    output reg [7:0] final_sum;
    output reg final_cout;

    always @(posedge clk)
    begin
        final_sum <= s_in;
        final_cout <= cout_in;
    end

endmodule

module simd_8bit(a, b, simd_mode, cin, clk, final_sum, final_cout);

    input[7:0] a, b;
    input simd_mode, cin, clk;
    output[7:0] final_sum;
    output final_cout;

    wire[7:0] a_ff, b_ff;
    wire simd_mode_ff, cin_ff;
    wire[7:0] sum;
    wire carry;

    d_ff_in_8bit input_reg(a, b, simd_mode, cin, clk, a_ff, b_ff, simd_mode_ff, cin_ff);
    simd_8bit_logic cla(a_ff, b_ff, simd_mode_ff, cin_ff, sum, carry);
    d_ff_out_8bit output_reg(sum, carry, clk, final_sum, final_cout);

endmodule