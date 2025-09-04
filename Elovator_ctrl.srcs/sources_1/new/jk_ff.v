`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2024 12:30:52 AM
// Design Name: 
// Module Name: jk_ff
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


module jk_ff(
    input J,K,clk,
    output Q
    );
    reg Q_reg, Q_next;
    
    always @(posedge clk)
    begin 
        Q_reg <= Q_next ; 
    end 
    
    assign Q = Q_reg;
    
    always @(*)
    begin 
    
    if(!J &!K)
        Q_next = Q_reg;
    else if (J &!K)
        Q_next = 1;
     else if (!J &K)
        Q_next = 0;
     else
        Q_next = ~Q_reg;      
    
    end 
    
endmodule
