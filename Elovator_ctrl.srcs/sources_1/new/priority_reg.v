`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2024 02:07:29 AM
// Design Name: 
// Module Name: priority_reg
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


module priority_reg(
    input [2:0] i_next_floor,
    input  req_sts,clk_50MHZ, i_rst_n,
    output  [2:0] o_next_floor, 
    output  first_order_flag 
    );
    reg first_order_flag_reg, first_order_flag_next;
    reg [2:0] next_floor_reg, next_floor_next;
   
    //wire priority_dirction;
    
    
    
    always @(posedge clk_50MHZ, negedge i_rst_n)
    begin 
    if(!i_rst_n)
    begin 
        next_floor_reg <= 0;
        first_order_flag_reg <=0;
    end 
    else
       begin  
            next_floor_reg <= next_floor_next;
            first_order_flag_reg <= first_order_flag_next;
       end 
    end 
    
    always @(*)
    begin
    
    next_floor_next = i_next_floor;
     if (req_sts)
                first_order_flag_next = 0;
     else 
                first_order_flag_next = 1;
    end 
    
    assign o_next_floor = next_floor_reg;
    assign first_order_flag = first_order_flag_reg;
    
    endmodule