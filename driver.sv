///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Driver class acts as an interface between generator and DUT, It receives transaction objects from the generator through a mailbox, extracts the input fields, and// drives them onto the DUT input signals using a virtual interface.
///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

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
       
      des.mon_cb.i_stream1 <= tr.i_stream1;
      des.mon_cb.i_stream2 <= tr.i_stream2;
      tr.display("DRV");
    end
  endtask
endclass
