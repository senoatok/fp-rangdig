`timescale 1ns/1ps
module tb;
  reg clk = 0, clr_n = 0;
  wire [6:0] kiri, kanan;
  top uut(.clk(clk), .clr_n(clr_n), .seg_kiri(kiri), .seg_kanan(kanan));

  always #5 clk = ~clk;   // periode 10 ns

  reg [6:0] exp_l [0:3];
  reg [6:0] exp_r [0:3];
  integer i, errors;

  initial begin
    exp_l[0]=7'b0110000; exp_r[0]=7'b0011111; // 1 b
    exp_l[1]=7'b0111101; exp_r[1]=7'b0110011; // d 4
    exp_l[2]=7'b1111001; exp_r[2]=7'b1111011; // 3 9
    exp_l[3]=7'b1011011; exp_r[3]=7'b1101101; // 5 2
    errors = 0;
    $dumpfile("tb.vcd"); $dumpvars(0, tb);

    #12 clr_n = 1;          // lepas reset (clock sedang LOW, setelah tepi turun pertama)
    #3;
    for (i = 0; i < 9; i = i + 1) begin
      if (kiri !== exp_l[i%4] || kanan !== exp_r[i%4]) begin
        errors = errors + 1;
        $display("SALAH  state=%0d kiri=%b kanan=%b", i%4, kiri, kanan);
      end else
        $display("OK     t=%0t state=%b%b kiri=%b kanan=%b",
                 $time, uut.q1, uut.q0, kiri, kanan);
      @(negedge clk); #1;   // tunggu tepi turun, lalu cek 1 ns sesudahnya
    end
    if (errors == 0) $display("SEMUA STATE BENAR (1b d4 39 52)");
    else             $display("ADA %0d KESALAHAN", errors);
    $finish;
  end
endmodule