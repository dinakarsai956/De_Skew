//////////////////////////////////////////////////////////////////////////
// Monitor class recieves the inputs through interface and they are sending
// data to scoreboard class and reference class
////////////////////////////////////////////////////////////////////////////

class monitor;
  virtual de_skew des;
  transaction tr;
  mailbox #(transaction) mbx1;
  mailbox #(transaction) mbx2;
  
  function new(virtual de_skew des, mailbox #(transaction) mbx1, mailbox #(transaction) mbx2);
    this.des = des;
    this.mbx1 = mbx1;
    this.mbx2 = mbx2;
  endfunction

  task main();
    tr = new();
    forever begin
      @(posedge des.i_clk);
      tr.i_stream1 = des.mon_cb.i_stream1;
      tr.i_stream2 = des.mon_cb.i_stream2;
      tr.o_stream = des.mon_cb.o_stream;
      tr.o_aligned = des.mon_cb.o_aligned;
      mbx1.put(tr);
      mbx2.put(tr);
      tr.display("MON");
    end
  endtask
endclass
