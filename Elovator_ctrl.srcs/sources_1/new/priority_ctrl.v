`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/28/2024 02:12:26 AM
// Design Name: 
// Module Name: priority_ctrl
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


module priority_ctrl(
    input [4:0] combined_req,
    input [2:0] current_floor,
    input  clk_50MHZ, i_rst_n, i_direction, i_idle,i_door,
    output [2:0] o_next_floor, 
    output   next_direction 
    );
    //reg first_order_flag_reg, first_order_flag_next;
    //reg [2:0] next_floor_reg, next_floor_next;
    wire [2:0] i_next_floor;
    wire priority_dirction, idle_flag, first_order_flag, req_sts;
    assign priority_dirction = i_rst_n& i_direction;
    
    
    priority_unit pri_u0(
    .combined_req(combined_req),
    .current_floor(current_floor),.next_floor_saved(o_next_floor),
    .i_direction(priority_dirction),
    .idle(i_idle),
    .idle_flag(idle_flag),
    .next_floor(i_next_floor), 
    .next_direction(next_direction),.req_sts(req_sts)
    );
    
    priority_reg pr0(
    .i_next_floor(i_next_floor),
    .req_sts(req_sts),.clk_50MHZ(clk_50MHZ), .i_rst_n(i_rst_n),
    .o_next_floor(o_next_floor), 
    .first_order_flag(first_order_flag) 
    );
    
    jk_ff jk1(
    .J(first_order_flag),.K(i_door | req_sts),.clk(clk_50MHZ),.Q(idle_flag)
    );
    
    
endmodule
