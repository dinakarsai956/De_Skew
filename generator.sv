////////////////////////////////////////////////////////////////////////////////
// Generating random inputs from transaction class by creating a object handle
// from transaction class by using mailbox we are putting the inputs to driver
// class. Here we created the custom constructor by using mailbox to connect
// the classes . 
//////////////////////////////////////////////////////////////////////////////



class generator;
  transaction tr;
  mailbox #(transaction) mbx;
 
  function new(mailbox #(transaction) mbx);  
    this.mbx = mbx;
  endfunction

  task main();
    for(int i = 0; i < 90; i++)begin
    tr = new();
    tr.randomize();

      if ($urandom_range(0,2) == 0) tr.i_stream1 = 4'hA;
      if ($urandom_range(0,2) == 0) tr.i_stream2 = 4'hA;

    mbx.put(tr);
    end
    
  endtask
endclass
