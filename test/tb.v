`timescale 1ns/1ps
module tb_async;
  reg clk = 0, clr_n = 1;
  wire [6:0] kiri, kanan;
  top_async uut(.clk(clk), .clr_n(clr_n), .seg_kiri(kiri), .seg_kanan(kanan));

  always #5 clk = ~clk;  

  reg [6:0] exp_l [0:3];
  reg [6:0] exp_r [0:3];
  reg [6:0] exp_g [0:3];  
  integer i, errors;

  task cek(input integer s);
    begin
      if (kiri !== exp_l[s] || kanan !== exp_r[s] ||
          {uut.or1, uut.or2, uut.or3, uut.or4, uut.and1, uut.and2, uut.and3} !== exp_g[s]) begin
        errors = errors + 1;
        $display("SALAH  t=%0t state=%0d kiri=%b kanan=%b gerbang=%b%b%b%b%b%b%b", $time, s,
                 kiri, kanan, uut.or1, uut.or2, uut.or3, uut.or4, uut.and1, uut.and2, uut.and3);
      end else
        $display("OK     t=%0t state=%b%b kiri=%b kanan=%b gerbang=%b%b%b%b%b%b%b", $time,
                 uut.q1, uut.q0, kiri, kanan,
                 uut.or1, uut.or2, uut.or3, uut.or4, uut.and1, uut.and2, uut.and3);
    end
  endtask

  initial begin
    exp_l[0]=7'b0110000; exp_r[0]=7'b0011111; exp_g[0]=7'b1011001; 
    exp_l[1]=7'b0111101; exp_r[1]=7'b0110011; exp_g[1]=7'b1100100; 
    exp_l[2]=7'b1111001; exp_r[2]=7'b1111011; exp_g[2]=7'b1110000;
    exp_l[3]=7'b1011011; exp_r[3]=7'b1101101; exp_g[3]=7'b0111010; 
    errors = 0;
    $dumpfile("tb_async.vcd"); $dumpvars(0, tb_async);

    #1  clr_n = 0;
    #11 clr_n = 1;          
    #1;                     

    for (i = 0; i < 9; i = i + 1) begin
      cek(i % 4);
      @(negedge clk); #1;
    end

    if (errors == 0) $display("semua 9 percobaan benar");
    else             $display("ada %0d kesalahan", errors);
    $finish;
  end
endmodule