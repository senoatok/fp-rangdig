`timescale 1ns/1ps

module dff(input clk, input clr_n, input pre_n, input d,
           output reg q, output qn);
  always @(posedge clk or negedge clr_n or negedge pre_n)
    if (!clr_n)      q <= 1'b0;
    else if (!pre_n) q <= 1'b1;
    else             q <= d;
  assign qn = ~q;
endmodule

module top_d(input clk, input clr_n,
             output [6:0] seg_kiri,
             output [6:0] seg_kanan);
  wire q0, q0n, q1, q1n;

  wire x;                                
  dff ff0(.clk(clk), .clr_n(clr_n), .pre_n(1'b1), .d(q0n), .q(q0), .qn(q0n));
  dff ff1(.clk(clk), .clr_n(clr_n), .pre_n(1'b1), .d(x),   .q(q1), .qn(q1n));

  assign x  = q1 ^ q0;       
  wire   p  = q1 | q0;      
  wire   n  = q1n | q0n;     
  wire   r  = q1 | q0n;      
  wire   el = q1 ^ p;        
  wire   fl = x  ^ p;       
  wire   er = q1 ^ q0n;     

  assign seg_kiri  = {q1,  n, 1'b1,  p,  el, fl, p};   
  assign seg_kanan = {q1,  p,  n,    r,  er, n, 1'b1}; 
endmodule