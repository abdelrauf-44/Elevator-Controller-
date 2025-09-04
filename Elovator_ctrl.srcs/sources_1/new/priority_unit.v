



module priority_unit(
    input [4:0] combined_req,
    input [2:0] current_floor, next_floor_saved,
    input i_direction, idle,idle_flag,
    output reg [2:0] next_floor, 
    output reg next_direction, 
    output req_sts
   
    );
  

 
 
 
   
   nor(req_sts,combined_req[0],combined_req[1],combined_req[2],combined_req[3],combined_req[4]);
     

always @(*) 
    begin
       
        if(req_sts)
            begin 
             
                 next_floor = current_floor;
                 next_direction = i_direction;
            end 
            
        else 
        begin 
            if(idle | idle_flag)
                begin 
                if (idle_flag)
                    next_floor = next_floor_saved;
                else
                begin  
                    case(combined_req)
                    
                    00001: next_floor = 0;
                    
                    00010: next_floor = 1;
                    
                    00100: next_floor = 2;
                    
                    01000: next_floor = 3;
                    
                    10000: next_floor = 4;
                    
                    default:    // Priority encoder logic 
                                begin 
                                next_floor[2] = combined_req [4] ;
                                next_floor[1] = !combined_req [4]&(combined_req [3]|combined_req [2]);
                                next_floor[0] = !combined_req[4]&(combined_req [3]|(!combined_req [2]& combined_req[1]));
                                end 
                     endcase
                    
                    
               end 
             
                    if (next_floor > current_floor)
                        next_direction = 1'b1;
                    else if (next_floor < current_floor)
                        next_direction = 1'b0;
                    else 
                        next_direction = i_direction;    
                
                end 
            
            
            else 
            
            begin 
                    // moving up 
                    if(i_direction)
                    begin
                    case(current_floor)
   
                           4: if(combined_req[4])
                                next_floor = 4; 
                              else if (combined_req[3])
                                next_floor = 3; 
                              else if (combined_req[2])
                                next_floor = 2;
                              else if (combined_req[1])
                                next_floor = 1;
                              else 
                                next_floor = 0;
                                
                           3: if(combined_req[3])
                                next_floor = 3;
                              else if (combined_req[4])
                                next_floor = 4;
                              else if (combined_req[2])
                                next_floor = 2;
                              else if(combined_req[1]) 
                                next_floor = 1;
                              else 
                                next_floor = 0;
                                
                           2: if(combined_req[2])
                                next_floor = 2;
                              else if (combined_req[3])
                                next_floor = 3;
                              else if(combined_req[4]) 
                                next_floor = 4;
                              else if(combined_req[1])
                                next_floor = 1;
                              else 
                                next_floor = 0;
                           
                           1: if(combined_req[1])
                                next_floor = 1;
                              else if(combined_req[2]) 
                                next_floor = 2;
                              else if (combined_req[3])
                                next_floor = 3;
                              else if(combined_req[4])
                                next_floor = 4;
                              else 
                                next_floor = 0;
                          
                          0:  if(combined_req[0])
                                next_floor = 0;
                              else if (combined_req[1])
                                next_floor = 1; 
                              else if (combined_req[2])
                                next_floor = 2;
                              else if (combined_req[3])
                                next_floor = 3;
                              else 
                                next_floor = 4;
                           
                           default: next_floor = current_floor;
                           endcase 
                
                        if (next_floor > current_floor)
                        next_direction = 1'b1;
                        else if (next_floor < current_floor)
                        next_direction = 1'b0;
                        else 
                        next_direction = i_direction; 
                     
                    end
                    
               
                    
                    else 
                    
                    begin
            // Moving down
                            case(current_floor)
                               
                               4: if(combined_req[4])
                                    next_floor = 4; 
                                  else if (combined_req[3])
                                    next_floor = 3; 
                                  else if (combined_req[2])
                                    next_floor = 2;
                                  else if (combined_req[1])
                                    next_floor = 1;
                                  else 
                                    next_floor = 0;
                                    
                               3: if(combined_req[3])
                                    next_floor = 3;
                                  else if (combined_req[2])
                                    next_floor = 2;
                                  else if (combined_req[1])
                                    next_floor = 1;
                                  else if(combined_req[0]) 
                                    next_floor = 0;
                                  else 
                                    next_floor = 4;
                                    
                               2: if(combined_req[2])
                                    next_floor = 2;
                                  else if (combined_req[1])
                                    next_floor = 1;
                                  else if(combined_req[0]) 
                                    next_floor = 0;
                                  else if(combined_req[3])
                                    next_floor = 3;
                                  else 
                                    next_floor = 4;
                               
                               1: if(combined_req[1])
                                    next_floor = 1;
                                  else if(combined_req[0]) 
                                    next_floor = 0;
                                  else if (combined_req[2])
                                    next_floor = 2;
                                  else if(combined_req[3])
                                    next_floor = 3;
                                  else 
                                    next_floor = 4;
                              
                              0:  if(combined_req[0])
                                    next_floor = 0;
                                  else if (combined_req[1])
                                    next_floor = 1; 
                                  else if (combined_req[2])
                                    next_floor = 2;
                                  else if (combined_req[3])
                                    next_floor = 3;
                                  else 
                                    next_floor = 4;
                               
                               default: next_floor = current_floor;
                               endcase 
           
                if (next_floor > current_floor)
                        next_direction = 1'b1;
                else if (next_floor < current_floor)
                        next_direction = 1'b0;
                else 
                        next_direction = i_direction; 
        end
       end      
end 
end 
    
endmodule