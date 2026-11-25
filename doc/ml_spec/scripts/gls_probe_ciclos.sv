`timescale 1ns/1ps
// Sonda passiva: lê só pinos de tb_gls.dut. Conta, na janela 0, os ciclos em que
// busy==0 e o host NÃO pede byte (en&&valid_in==0) entre o 1o bit7 e valid_out.
module probe;
  int started=0, idle_gap=0, nbyte=0; longint c=0, c_first=0;
  always @(posedge tb_gls.clk) begin
    if (tb_gls.rst_n) begin
      if (!started && tb_gls.valid_in && !tb_gls.busy) begin started=1; c_first=c; end
      if (started && !tb_gls.busy && !(tb_gls.en && tb_gls.valid_in)) begin
        idle_gap++; $display("PROBE gap #%0d at cycle %0d (rel %0d), bytes started=%0d", idle_gap, c, c-c_first, nbyte); end
      if (started && !tb_gls.busy && tb_gls.valid_in) nbyte++;
      if (started && tb_gls.valid_out) begin
        $display("PROBE window0: first-bit7..TX_OUT inclusive = %0d cycles, idle gaps = %0d, bytes = %0d", c-c_first+1, idle_gap, nbyte);
        $finish; end
    end
    c++;
  end
endmodule
