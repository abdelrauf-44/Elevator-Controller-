`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2024 03:51:39 PM
// Design Name: 
// Module Name: Level_to_pulse
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Level_to_pulse #(parameter n = 1)
    (
    input [n-1:0] i_human,
    input  i_clk,
    input i_rst_n,
    output [n-1:0] o_pulse
    );
    
    wire [n-1:0] dff0_Q, dff1_Q;
    
    Dff #(.n(n)) Dff0(
    .Din(i_human),
    .clk(i_clk), .i_rst_n(i_rst_n),
    .Q(dff0_Q)
);

 Dff #(.n(n)) Dff1(
.Din(dff0_Q),
.clk(i_clk), .i_rst_n(i_rst_n),
.Q(dff1_Q)
);


generate
    genvar k;
    for (k=0;k<n;k=k+1)
    begin: stage 
    Edge_detector Ed_inst(
        .L(dff1_Q[k]), .clk(i_clk), .i_rst_n(i_rst_n) ,
        .P(o_pulse[k])
        );
    end 
endgenerate

    
    
    
    
    
    
endmodule
