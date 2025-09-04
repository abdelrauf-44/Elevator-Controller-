`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/18/2024 07:36:20 AM
// Design Name: 
// Module Name: elovator_design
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


module elovator_design #(parameter m = 5)(
    input[4:0] i_reg_ext,i_reg_inter,
    input i_clk, i_rst_n, i_stop,
    output[2:0] o_current_floor,
    output o_up, o_down, o_door
 
    
    );
    
   
    wire o_idle;
    wire next_direction, i_stop_pulse;
    wire [4:0] T_request,i_reg_inter_pulse,i_reg_ext_pulse;
    wire [2:0] i_next_floor,o_next_floor;
    wire  o_door_close, floor_reached;
  
    Level_to_pulse #(.n(m))ltp0
    (
   .i_human(i_reg_ext),
    .i_clk(i_clk),
    .i_rst_n(i_rst_n),
    .o_pulse(i_reg_ext_pulse)
    );
    Level_to_pulse #(.n(m))ltp1
    (
   .i_human(i_reg_inter),
    .i_clk(i_clk),
    .i_rst_n(i_rst_n),
    .o_pulse(i_reg_inter_pulse)
    );
    
    Level_to_pulse ltp2
    (
   .i_human(i_stop),
    .i_clk(i_clk),
    .i_rst_n(i_rst_n),
    .o_pulse(i_stop_pulse)
    );
    
    req_reg req_r0(
    .i_reg_ext(i_reg_ext_pulse),.i_reg_inter(i_reg_inter_pulse),
    .servied_floor(o_current_floor),
    .clk(i_clk),.clear(i_rst_n),.o_door(o_door),
    .combined_req(T_request)
    );
   
    
    priority_ctrl pc0(
    .combined_req(T_request),
    .current_floor(o_current_floor),
    .clk_50MHZ(i_clk), .i_rst_n(i_rst_n), .i_direction(next_direction), .i_idle(o_idle),.i_door(o_door),
    .o_next_floor(o_next_floor), 
    .next_direction(next_direction) 
    );
    
    control_unit ctrl0(
        .i_nextfloor(o_next_floor), .i_currentfloor(o_current_floor),
        .o_door_close(o_door_close), .clk(i_clk), .clear(i_rst_n),.i_direction(next_direction),.i_stop(i_stop_pulse),
        .o_up(o_up), .o_down(o_down), .o_open_door(o_door), .o_idle(o_idle)    
    
     );

   floor_status fs0(
    .i_up(o_up),
    .i_down(o_down),
    .i_floor_reached(floor_reached),
    .clk(i_clk),
    .clear(i_rst_n),
    .current_floor(o_current_floor)
    ); 
    
    
    timing_unit tu0(
    .up(o_up), 
    .down(o_down), 
    .i_door(o_door),
    .clk(i_clk), 
    .clear(i_rst_n),
    .o_door_close(o_door_close), 
    .o_floor_reached(floor_reached), 
    .done(done),
    .count(count)
    );
    
    
   
    
    
endmodule
