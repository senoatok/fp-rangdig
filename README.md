uji coba fp untuk rtl dan sintesis

keterangan folder
alt: folder untuk dff sinkronus (top sama testbench)
src: folder buat jkff asinkronus (rangkaian utama)
test: folder buat tb rangkaian jkff asinkronus (testbench utama)

keterangan file
tb_d.v: file verilog untuk testbench dff 
top_d.v: file verilog buat rangkaian dff

top.v: filve verilog untuk rangkaian jkff
tb.v: file verilog buat testbench hasil rangkaian jkff

command.text: alur command buat sintesis rtl dan waveform

rtl / rtl_d .dot untuk dotting/ deskripsi graf
rtl / rtl_d .svg hasil sintesis svg dari dot

sim / simd file buat menghasilkan saat menjalankan vvp sim, tb / tb_d vcd file yang nanti buat menampilkan waveform