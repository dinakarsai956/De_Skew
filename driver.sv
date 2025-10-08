////////////////////////////////////////
//
//
//
//
//
//
//
//
//
///////////////////////////////////////

class driver;
  transaction tr;
  mailbox #(transaction) mbx;
  virtual de_skew des;

  function new(mailbox #(transaction) mbx, virtual de_skew des);
    this.des = des;
    this.mbx = mbx;
  endfunction

  task main();
    tr = new();
    forever begin
     @(posedge des.i_clk);
      mbx.get(tr);
       
      des.cb.i_stream1 <= tr.i_stream1;
      des.cb.i_stream2 <= tr.i_stream2;
      tr.display("DRV");
    end
  endtask
endclass
