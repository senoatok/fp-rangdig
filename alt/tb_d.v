`timescale 1ns/1ps
module tb_d;
  reg clk = 0, clr_n = 0;
  wire [6:0] kiri, kanan;
  top_d uut(.clk(clk), .clr_n(clr_n), .seg_kiri(kiri), .seg_kanan(kanan));

  always #5 clk = ~clk;   // periode 10 ns, tepi naik di 5, 15, 25, ... ns

  reg [6:0] exp_l [0:3];
  reg [6:0] exp_r [0:3];
  integer i, errors;

  task cek(input integer s);
    begin
      if (kiri !== exp_l[s] || kanan !== exp_r[s]) begin
        errors = errors + 1;
        $display("SALAH  t=%0t state=%0d kiri=%b kanan=%b", $time, s, kiri, kanan);
      end else
        $display("OK     t=%0t state=%b%b kiri=%b kanan=%b",
                 $time, uut.q1, uut.q0, kiri, kanan);
    end
  endtask

  initial begin
    exp_l[0]=7'b0110000; exp_r[0]=7'b0011111; // 1 b
    exp_l[1]=7'b0111101; exp_r[1]=7'b0110011; // d 4
    exp_l[2]=7'b1111001; exp_r[2]=7'b1111011; // 3 9
    exp_l[3]=7'b1011011; exp_r[3]=7'b1101101; // 5 2
    errors = 0;
    $dumpfile("tb_d.vcd"); $dumpvars(0, tb_d);

    // Bagian 1: reset ditahan melewati tepi naik pertama (5 ns), lalu dilepas
    #12 clr_n = 1;
    #1;                                 // t = 13 ns
    // Bagian 2: urutan state, dicek 1 ns setelah tiap tepi naik
    for (i = 0; i < 9; i = i + 1) begin
      cek(i % 4);
      @(posedge clk); #1;
    end
    // Bagian 3: tes reset asinkron. Reset ditekan di antara dua tepi clock
    // dan output harus langsung kembali ke 1b tanpa menunggu clock.
    #2 clr_n = 0;
    #1 cek(0);
    #2 clr_n = 1;

    if (errors == 0) $display("SEMUA BENAR: urutan 1b d4 39 52 dan reset asinkron");
    else             $display("ADA %0d KESALAHAN", errors);
    $finish;
  end
endmodule