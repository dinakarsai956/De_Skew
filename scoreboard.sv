///////////////////////////////////////////////////////////////////////
// scoreboard recieves the input from monitor and reference class and compares
// the expected result and final result will compares here.
/////////////////////////////////////////////////////////////////////


class scoreboard;
  mailbox #(transaction) mbx1;
  mailbox #(transaction) mbx2;
  transaction etr;
  transaction tr;
  function new(mailbox #(transaction) mbx1, mbx2);
    this.mbx1 = mbx1;
    this.mbx2 = mbx2;
  endfunction

  task main();
    etr = new();
    tr = new();
    forever begin
      mbx1.get(tr);
      mbx2.get(etr);
      if((etr.o_stream == tr.o_stream) || (etr.o_aligned == tr.o_aligned) || (etr.o_error == tr.o_error))
           $display("Time : %0t  Matches  o_stream =%h \t o_aligned = %h \t o_error = %h t.o_stream = %h \t t.o_aligned = %h \t t.o_error = %h", 
          $time, etr.o_stream, etr.o_aligned, etr.o_error, tr.o_stream, tr.o_aligned,tr.o_error);
      
      else
       $display("Time : %0t  Mis Matches  o_stream =%0h \t o_aligned = %0h \t o_error = %0h ", 
          $time, etr.o_stream, etr.o_aligned, etr.o_error,tr.o_stream, tr.o_aligned, tr.o_error);
        
    end
    endtask
endclass
