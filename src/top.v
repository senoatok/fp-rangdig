`timescale 1ns/1ps

// Counter 2 bit JK (74HC73) + decoder 7-segment catoda (active-high)
// output: 1b d4 39 52
// seg = {a,b,c,d,e,f,g}

// JK flip-flop, meniru 74HC73: pemicu TEPI TURUN clock, CLR aktif LOW
module jk_ff(input clk, input clr_n, input j, input k, output reg q);
  always @(negedge clk or negedge clr_n)
    if (!clr_n) q <= 1'b0;
    else case ({j, k})
      2'b00: q <= q;     // tahan
      2'b01: q <= 1'b0;  // reset
      2'b10: q <= 1'b1;  // set
      2'b11: q <= ~q;    // toggle
    endcase
endmodule

module top(input clk, input clr_n,
           output [6:0] seg_kiri,
           output [6:0] seg_kanan);
  wire q0, q1;

  // Sama dengan Tinkercad: J0=K0=1, J1=K1=Q0 (bawah ini versi sinkron)
  //jk_ff ff0(.clk(clk), .clr_n(clr_n), .j(1'b1), .k(1'b1), .q(q0));
  //jk_ff ff1(.clk(clk), .clr_n(clr_n), .j(q0),   .k(q0),   .q(q1));

  //ubah asinkron soalnya tinkercad kita asinkron jkff
  jk_ff ff0(.clk(clk), .clr_n(clr_n), .j(1'b1), .k(1'b1), .q(q0));
  jk_ff ff1(.clk(q0),  .clr_n(clr_n), .j(1'b1), .k(1'b1), .q(q1)); // ini paramter nya clck dari q0, sama jkff1 pake power (always1)


  // Sinyal gate (sama dengan label gate di CircuitVerse)
  wire s1 = q1 | q0;        // Q1 + Q0
  wire s2 = ~(q1 & q0);     // (Q1.Q0)'
  wire s3 = q1 & q0;        // Q1.Q0
  wire s4 = ~q1 & q0;       // Q1'.Q0
  wire s5 = q1 | ~q0;       // Q1 + Q0'
  wire s6 = ~(q1 ^ q0);     // XNOR

  //                   a   b   c    d   e   f   g
  assign seg_kiri  = {q1, s2, 1'b1, s1, s4, s3, s1};  // 1 d 3 5
  assign seg_kanan = {q1, s1, s2,   s5, s6, s2, 1'b1}; // b 4 9 2
endmodule