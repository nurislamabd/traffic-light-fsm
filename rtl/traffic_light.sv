`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/30/2026 01:49:58 PM
// Design Name: 
// Module Name: traffic_light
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


module traffic_light(
    input logic clk,
    input logic reset,
    input logic enable,
    input logic t_c,
    input logic t_h,
    input logic person_waiting,
    output logic lc_red,
    output logic lc_yellow,
    output logic lc_green,
    output logic lh_red,
    output logic lh_yellow,
    output logic lh_green
    );
    
    logic [2:0] curr, next;
    
    always_ff @(posedge clk) begin
        if (reset == 1'b1) 
            curr <= 3'b000;
        else if (enable == 1'b0) 
            curr <= curr;
        else
            curr <= next;
    end
    
    always_comb begin
        case (curr)
            3'b000 : if (person_waiting == 1'b1)
                        next = 3'b000;
                     else if (t_c == 1'b1 && t_h == 1'b0)
                        next = 3'b001;
                     else 
                        next = 3'b000;
            3'b001 : if (person_waiting == 1'b1)
                        next = 3'b101;
                     else 
                        next = 3'b010;
            3'b010 : if (person_waiting == 1'b1)
                        next = 3'b101;
                     else 
                        next = 3'b011;
            3'b011 : if (person_waiting == 1'b1 || (t_c == 1'b0 && t_h == 1'b1))
                        next = 3'b100;
                     else 
                        next = 3'b011;
            3'b100 : next = 3'b101;
            default : next = 3'b000;
        endcase
    end
    
    always_comb begin
        lc_red = 1'b0;
        lc_yellow = 1'b0;
        lc_green = 1'b0;
        lh_red = 1'b0;
        lh_yellow = 1'b0;
        lh_green = 1'b0;
        
        if (curr == 3'b000) begin
            lc_red = 1'b1;
            lh_green = 1'b1;
        end
        else if (curr == 3'b001) begin
            lc_red = 1'b1;
            lh_yellow = 1'b1;
        end
        else if (curr == 3'b010 || curr == 3'b101) begin
            lc_red = 1'b1;
            lh_red = 1'b1;
        end
        else if (curr == 3'b011) begin
            lc_green = 1'b1;
            lh_red = 1'b1;
        end
        else if (curr == 3'b100) begin
            lc_yellow = 1'b1;
            lh_red = 1'b1;
        end
        else begin
            lc_red = 1'b1;
            lh_green = 1'b1;
        end
    end

    
endmodule
