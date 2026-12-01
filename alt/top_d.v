`timescale 1ns/1ps

// Versi D flip-flop (74xx74) untuk judul 1b -> d4 -> 39 -> 52
// Decoder hanya memakai gate OR (74xx32) dan XOR (74xx86),
// ditambah keluaran Q' dari flip-flop sebagai pengganti inverter.
// seg = {a,b,c,d,e,f,g}, 1 = segmen menyala (active-high)

// D flip-flop meniru 74xx74: pemicu TEPI NAIK, PRE dan CLR aktif LOW (asinkron)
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

  // Counter 2-bit: D0 = Q0', D1 = Q1 xor Q0
  wire x;                                  // XOR1 = Q1 xor Q0
  dff ff0(.clk(clk), .clr_n(clr_n), .pre_n(1'b1), .d(q0n), .q(q0), .qn(q0n));
  dff ff1(.clk(clk), .clr_n(clr_n), .pre_n(1'b1), .d(x),   .q(q1), .qn(q1n));

  // Gate decoder: 3 OR dan 4 XOR
  assign x  = q1 ^ q0;       // XOR1  (juga dipakai sebagai D1)
  wire   p  = q1 | q0;       // OR1   Q1 + Q0
  wire   n  = q1n | q0n;     // OR2   Q1' + Q0'  = (Q1.Q0)'
  wire   r  = q1 | q0n;      // OR3   Q1 + Q0'
  wire   el = q1 ^ p;        // XOR2  = Q1'.Q0
  wire   fl = x  ^ p;        // XOR3  = Q1.Q0
  wire   er = q1 ^ q0n;      // XOR4  = (Q1 xor Q0)'

  //                    a   b   c    d   e   f   g
  assign seg_kiri  = {q1,  n, 1'b1,  p,  el, fl, p};   // 1 d 3 5
  assign seg_kanan = {q1,  p,  n,    r,  er, n, 1'b1}; // b 4 9 2
endmodule