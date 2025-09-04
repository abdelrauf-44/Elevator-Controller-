



module req_reg(
    input [4:0] i_reg_ext ,i_reg_inter,
    input [2:0] servied_floor,
    input clk,clear,o_door,
    output [4:0] combined_req
    );
    reg [4:0] Q_reg , Q_next;
    wire [4:0] comb_input;
    assign comb_input =  i_reg_ext | i_reg_inter; 
    
    always @(posedge clk,negedge clear)
    begin 
    
        if(!clear)
            Q_reg <= 'b0;
        else 
            Q_reg <= Q_next;
           
    end 
    
    
    
    always @(*)
    begin 
  
    Q_next = Q_reg | comb_input;
    
    if(o_door)
    
        Q_next[servied_floor] = 1'b0;
    
    end 
    
    assign combined_req = Q_reg;
    
endmodule