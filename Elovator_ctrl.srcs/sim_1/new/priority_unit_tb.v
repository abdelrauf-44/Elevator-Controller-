`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/21/2024 12:24:22 AM
// Design Name: 
// Module Name: priority_unit_tb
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


module priority_unit_tb(
    );
    
    reg [4:0] combined_req;
    reg [2:0] current_floor;
    reg i_direction, idle,idle_flag;
    wire [2:0] next_floor; 
    wire  next_direction; 
    //wire flag
    priority_unit pu0(
    .combined_req(combined_req),
    .current_floor(current_floor),
    .i_direction(i_direction),.idle(idle),.idle_flag(idle_flag),
    .next_floor(next_floor),.next_direction(next_direction)
    );
    
    initial
    begin 
    
    current_floor = 0;
    idle = 1; 
    idle_flag = 1;
    i_direction = 0;
    combined_req = 01000;
    #100
    idle = 0;
    combined_req = 10000;
    
    #200
    current_floor = 3;
    combined_req = 10100;
    i_direction= 1;
    idle_flag = 0;
    
    #200
    current_floor = 3;
    combined_req = 10101;
    i_direction= 0;
    idle_flag = 0;
    
     #200
    current_floor = 2;
    combined_req = 01000;
    i_direction= 0;
    idle_flag = 0;
    
    
    
    $stop;
    end 
    
    
endmodule
