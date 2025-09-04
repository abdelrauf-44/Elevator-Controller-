


module floor_status(
    input i_up,i_down,i_floor_reached,clk,clear,
    output [2:0] current_floor
    );
    reg [2:0] Q_reg, Q_next;
    always @(posedge clk,negedge clear)
        begin
        
            if(!clear)
                Q_reg <= 'b0;
            else 
            begin 
            if(i_floor_reached)
                Q_reg <= Q_next;
    end 
    end
    
    
    always @(*)
    begin 
        if((i_up&&!i_down&&i_floor_reached)&& !(Q_reg == 4))
            Q_next = Q_reg + 1;
        else if ((!i_up&&i_down&&i_floor_reached)&&!(Q_reg == 0))
        
            Q_next = Q_reg - 1 ;
        else 
            Q_next = Q_reg;     
    end 
    
    assign current_floor = Q_reg;
    
endmodule