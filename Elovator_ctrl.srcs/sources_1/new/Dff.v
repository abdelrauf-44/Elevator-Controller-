




module Dff #(parameter n = 4) (
input [n-1:0] Din,
input clk, i_rst_n,
output [n-1:0] Q
);

reg [n-1:0]Q_reg, Q_next;

always @(posedge clk, negedge i_rst_n)
begin 
    if(!i_rst_n)
        Q_reg <= 0;
    else 
        Q_reg <= Q_next;

end 


always @(*)
begin 

Q_next = Din;

end 

assign Q = Q_reg;

endmodule
