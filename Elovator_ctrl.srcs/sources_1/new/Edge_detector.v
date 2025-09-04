`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/29/2024 03:25:03 PM
// Design Name: 
// Module Name: Edge_detector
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


module Edge_detector #(parameter n = 1)(
    input [n-1:0] L, 
    input clk, i_rst_n ,
    output reg [n-1:0] P
    );
    localparam zero = 0, Edge = 1, One = 2;
    reg [1:0] state_reg, state_next;
    always @(posedge clk, negedge i_rst_n)
    begin 
        if(!i_rst_n)
            state_reg <= zero;
        else 
            state_reg <= state_next;
            
    end 
    
    always @(*)
    begin 
    
    case(state_reg)
    
    zero: if(L)
        state_next = Edge;
        else 
        state_next = zero;
    
    Edge: if(L)
        state_next = One;
        else 
        state_next = zero; 
     
    One: if(L)
        state_next = One;
        else 
        state_next = zero;
      
    default:  state_next = state_reg;  

    endcase 
    end 
    
    always @(*)
    begin 
    
    case(state_reg)
    
    zero: P = 0;
    
    Edge: P = 1;
     
    One:  P = 0;
    
    default: P = 0;
    
    endcase
    end  
    
    
    
    
    
    
    
    
endmodule
