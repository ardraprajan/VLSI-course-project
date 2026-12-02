
`timescale 1ns / 1ps

module tb_simd_8bit;

    reg [7:0] a, b;
    reg simd_mode, cin, clk;

    wire [7:0] final_sum;
    wire final_cout;

    simd_8bit uut(
        a, b, simd_mode, cin, clk,
        final_sum, final_cout
    );

    always #5 clk = ~clk;

    initial
    begin
        clk = 0;
        a = 0;
        b = 0;
        simd_mode = 0;
        cin = 0;


        #20;
        a = 8'h0F;
        b = 8'h01;
        simd_mode = 0;
        cin = 0;

        #20;
        a = 8'hC8;
        b = 8'h64;
        simd_mode = 0;
        cin = 1;

   

        #20;
        a = 8'h35;
        b = 8'h12;
        simd_mode = 1;
        cin = 0;

        #20;
        a = 8'hFA;
        b = 8'h15;
        simd_mode = 1;
        cin = 1;

        #30;
        $finish;
    end

    initial
   
endmodule
