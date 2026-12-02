`timescale 1ns / 1ps

module cla_4bit_tb;

reg [3:0] a, b;
reg cin, clk;
wire [3:0] s;
wire cout;

cla_4bit dut(a, b, cin, clk, s, cout);

initial begin
    clk = 0;
    forever #5 clk = ~clk;
end

initial begin
    $dumpfile("cla_4bit_tb.vcd");
    $dumpvars(0, cla_4bit_tb);

    a = 4'b0000; b = 4'b0000; cin = 1'b0;
    #10 a = 4'b0011; b = 4'b0010; cin = 1'b0;
    #10 a = 4'b0111; b = 4'b0001; cin = 1'b0;
    #10 a = 4'b1110; b = 4'b0001; cin = 1'b1;
    #10 a = 4'b1001; b = 4'b0110; cin = 1'b1;
    #10 a = 4'b1100; b = 4'b1100; cin = 1'b0;
    #10 a = 4'b1111; b = 4'b0000; cin = 1'b1;
    #10 a = 4'b1011; b = 4'b1010; cin = 1'b1;

    #20 $finish;
end

endmodule