
`timescale 1ns / 1ps

module d_ff_in(a, b, cin, clk, a_ff, b_ff, cin_ff);

    input[3:0] a,b;
    input cin, clk;
    output reg [3:0] a_ff, b_ff;
    output reg cin_ff;

    always @(posedge clk)
    begin
        a_ff <= a;
        b_ff <= b;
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
    assign c[4] = g[3] | (p[3]&g[2]) | (p[3]&p[2]&g[1]) | (p[3]&p[2]&p[1]&g[0]) |
                       (p[3]&p[2]&p[1]&p[0]&c[0]);

    assign s = p^c[3:0];
    assign cout = c[4];

endmodule

module d_ff_out(s_in, cout_in, clk, s, cout);

    input[3:0] s_in;
    input cout_in, clk;
    output reg [3:0] s;
    output reg cout;

    always @(posedge clk)
    begin
        s <= s_in;
        cout <= cout_in;
    end

endmodule

module cla_4bit(a, b, cin, clk, s, cout);

    input[3:0] a,b;
    input cin, clk;
    output[3:0] s;
    output cout;

    wire[3:0] a_ff, b_ff;
    wire cin_ff;
    wire[3:0] sum;
    wire carry;

    d_ff_in input_reg(a, b, cin, clk, a_ff, b_ff, cin_ff);
    cla_logic cla(a_ff, b_ff, cin_ff, sum, carry);
    d_ff_out output_reg(sum, carry, clk, s, cout);

endmodule
