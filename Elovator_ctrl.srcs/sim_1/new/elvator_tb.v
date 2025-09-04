`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/19/2024 01:15:29 AM
// Design Name: 
// Module Name: elvator_tb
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


module elvator_tb(
    );
    
    reg[4:0] i_reg_ext,i_reg_inter;
    reg clk_50MHZ, i_reset_n, i_stop;
    wire[2:0] o_current_floor;
    wire o_up, o_down, o_door;


    elovator_design ed0(
    .i_reg_ext(i_reg_ext)
    ,.i_reg_inter(i_reg_inter),
    .i_clk(clk_50MHZ), .i_rst_n(i_reset_n), .i_stop(i_stop),
    .o_current_floor(o_current_floor),
    .o_up(o_up), .o_down(o_down), .o_door(o_door)
    );
    
    localparam T = 20; 
    always
    begin 
    clk_50MHZ = 0;
    #(T/2);
    clk_50MHZ = 1;
    #(T/2);
    
    end 
    
    initial
    begin 
    
    i_reset_n = 0; 
    i_reg_ext = 0;
    i_reg_inter = 0;
    i_stop = 0;
  
   repeat(200000)@(negedge clk_50MHZ);
    i_reset_n = 1;
    i_reg_ext = 5'b00010;
    
    repeat(200000000)@(negedge clk_50MHZ);
    i_reg_inter = 5'b01001;
    /*
    repeat(10)@(negedge clk_50MHZ);
    i_reg_ext = 5'b00000;
    i_reg_inter = 5'b00000;
    */
    repeat(100000000)@(negedge clk_50MHZ);
    i_stop = 1; 
    
    repeat(500000)@(negedge clk_50MHZ);
    i_stop = 0; 
     
    
    repeat(300000000)@(negedge clk_50MHZ);
    i_stop = 1; 
    
    repeat(500000)@(negedge clk_50MHZ);
     i_stop = 0; 
     i_reg_ext = 5'b00000;
    i_reg_inter = 5'b00000;
    repeat(500000000)@(negedge clk_50MHZ);
    i_reg_ext = 5'b00010;
    i_reg_inter = 5'b00100;
    
    repeat(400000000)@(negedge clk_50MHZ);
    
    i_reg_ext = 5'b00000;
    i_reg_inter = 5'b00000;
    
    
    repeat(400000000)@(negedge clk_50MHZ);
    
    i_reg_ext = 5'b00010;
    i_reg_inter = 5'b00000;
    
    
    repeat(200000000)@(negedge clk_50MHZ);
    
    i_reg_ext = 5'b0000;
    i_reg_inter = 5'b00001;
    
    repeat(300000000)@(negedge clk_50MHZ);
    
    i_reg_ext = 5'b00000;
    i_reg_inter = 5'b00000;
    
    repeat(300000000)@(negedge clk_50MHZ);
    
    $stop;
    
    end 
    
    
    
    
    
    
    
endmodule
