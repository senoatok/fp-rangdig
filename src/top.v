`timescale 1ns/1ps

module jk73(input clk, input clr_n, input j, input k, output reg q);
  always @(negedge clk or negedge clr_n)
    if (!clr_n) q <= 1'b0;
    else case ({j, k})
      2'b00: q <= q;     
      2'b01: q <= 1'b0;  
      2'b10: q <= 1'b1;  
      2'b11: q <= ~q;    
    endcase
endmodule

module top_async(input clk,      
                 input clr_n,    
                 output [6:0] seg_kiri,
                 output [6:0] seg_kanan);

  wire q0, q1, q0n, q1n;

  jk73 ff0(.clk(clk), .clr_n(clr_n), .j(1'b1), .k(1'b1), .q(q0));  
  jk73 ff1(.clk(q0),  .clr_n(clr_n), .j(1'b1), .k(1'b1), .q(q1));  

  assign q0n = ~q0;   
  assign q1n = ~q1;   

  wire or1  = q1n | q0n;       
  wire or2  = q1  | q0;       
  wire or3  = q1  | q0n;       
  wire and1 = q1n & q0;        
  wire and2 = q1  & q0;        
  wire and3 = q1n & q0n;      
  wire or4  = and2 | and3;     

  assign seg_kiri  = {q1,  or1, 1'b1, or2, and1, and2, or2};  
  assign seg_kanan = {q1,  or2, or1,  or3, or4,  or1, 1'b1};  
endmodule