`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2024 04:42:15 PM
// Design Name: 
// Module Name: level_to_edge_tb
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


module level_to_edge_tb(

    );
    parameter n = 4;
    reg clk , i_rst_n;
    reg [n-1:0] i_human;
    wire [n-1:0] pulse, dff0_Q, dff1_Q;
    
     Level_to_pulse #(.n(n))ltp0
    (
   .i_human(i_human),
    .i_clk(clk),
    .i_rst_n(i_rst_n),
    .o_pulse(pulse),.dff0_Q(dff0_Q), .dff1_Q(dff1_Q)
    );
    
    localparam T = 20; 
    always
    begin 
    clk = 0;
    #(T/2);
    clk = 1;
    #(T/2);
    
    end 
    
    
    initial
    begin 
    
    i_rst_n = 0;
    i_human =0;
    @(negedge clk);
    i_rst_n = 1; 
    i_human =15; 
    repeat(8)@(negedge clk);
     i_human =0;
  
    $stop;
    end
    
    
endmodule
