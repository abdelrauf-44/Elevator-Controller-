

module control_unit(
 input [2:0] i_nextfloor, i_currentfloor,
    input o_door_close, clk, clear,i_direction,i_stop,
    output reg o_up, o_down, o_open_door, o_idle    
    
     );
     
     reg L, E, G;
     // comparitor
     always @(*)
        begin 
            if(i_nextfloor> i_currentfloor)
            begin 
                G = 1; 
                L = 0; 
                E = 0;
            end 
            else if (i_nextfloor < i_currentfloor)
            begin 
                L = 1; 
                G = 0; 
                E = 0;
            end
            else 
            begin
                E = 1; 
                L = 0; 
                G = 0;
            end
        end 
     
     
     
     
     
     reg [2:0] reg_state, next_state, save_state;
     reg save_output;
     localparam idle = 0, move= 1 , up = 2, down = 3, open_door= 4, stop = 5; 
     
     // state logic
     always @(posedge clk, negedge clear)
        if(~clear)
            reg_state <= idle;
        else 
            reg_state <= next_state;
    
    
    //next_ state logic
    always @(*)
    begin
    //next_state = reg_state;
    
    case(reg_state)
 
        idle: if(~i_stop)
              begin
              if(G|L)
                next_state = move;
              else 
                next_state = idle;
              end
              else 
                begin
                save_state = reg_state;
                next_state = stop;
                end
        move:   if(~i_stop)
                begin
                if (~E)
                begin
                    if(i_direction)
                        next_state = up;
                    else 
                        next_state = down;      
                end
                 else 
                    next_state = idle;
                  end
                  else 
                    begin
                        save_state = reg_state;
                        next_state = stop;
                    end
        
        
        up:     if(~i_stop)
                begin
                if(E&~G&~L)
                    next_state = open_door;    
                else if(~E&G&~L)
                    next_state = up;
                 else 
                    next_state = up;
                end 
                else 
                    begin
                        save_state = reg_state;
                        next_state = stop;
                    end
                    
         down:  if(~i_stop)
                begin
                if(E&~G&~L)
                    next_state = open_door;    
                else if(~E&~G&L)
                    next_state = down;
                else 
                    next_state = down;
                end
                else 
                    begin
                        save_state = reg_state;
                        next_state = stop;
                    end
         open_door: if(~i_stop)
                    begin
                    if(o_door_close)
                        next_state = move;
                    else 
                        next_state = open_door;
                     end
                    else 
                    begin
                        save_state = reg_state;
                        next_state = stop;
                    end
          stop: if(i_stop)
                    next_state = save_state;
                else 
                    next_state = stop; 
         default:  next_state = reg_state;         
    endcase
    
    
    end 
    
     // output
     
     always @(*)
     begin 
     o_up = 1'b0;
     o_down = 1'b0;
     o_open_door = 1'b0;
     o_idle = 1'b0;
     
     case(reg_state)
     
         idle: o_idle = 1'b1;
         
         up: o_up =1'b1;
         
         down: o_down = 1'b1; 
         
         open_door: o_open_door = 1'b1;
         
         stop: begin 
                        o_up = 1'b0;
                        o_down = 1'b0;
                        o_open_door = 1'b0;
                        o_idle = 1'b0;
               end 
               
         default: begin 
                        o_up = 1'b0;
                        o_down = 1'b0;
                        o_open_door = 1'b0;
                        o_idle = 1'b0;
                   end 
         endcase
      end
     
endmodule