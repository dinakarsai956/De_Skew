//////////////////////////////////////////
//
//
//
//
//
//
//
//
/////////////////////////////////////////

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
      tr.i_stream1 = des.cb.i_stream1;
      tr.i_stream2 = des.cb.i_stream2;
     // tr.i_test_mode <= des.cb.i_test_mode;
     // tr.i_force_skew <= des.cb.i_force_skew;
      tr.o_stream = des.cb.o_stream;
      tr.o_aligned = des.cb.o_aligned;
      //tr.o_error = des.cb.o_error;
      mbx1.put(tr);
      mbx2.put(tr);
      tr.display("MON");
    end
  endtask
endclass
