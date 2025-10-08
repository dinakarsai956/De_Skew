///////////////////////////////////////////
//
//
//
//
//
//
//////////////////////////////////////////


/*class reference;
  transaction tr;
  transaction etr;
  
  mailbox #(transaction) mbx1;
  mailbox #(transaction) mbx2;

  function new(mailbox #(transaction) mbx1, mailbox #(transaction) mbx2);
    this.mbx1 = mbx1;
    this.mbx2 = mbx2;
  endfunction

  task main();
    tr = new();
    etr = new();
    forever begin
      mbx1.get(tr);
      if(etr.i_stream1 == 4'hA)begin
        case(etr.skew)
	 2'b00 : etr.o_stream = {etr.i_stream2, etr.i_stream1};
	 2'b01 : etr.o_stream = {
	endcase
	etr.o_aligned = 1'b1;
	etr.o_error = 1'b0;
	end
      else if(etr.i_stream2 == 4'hA)begin
        etr.o_stream = {etr.i_stream1, etr.i_stream2};
	etr.o_aligned = 1'b1;
	etr.o_error = 1'b0;
	end
      else if(etr.i_force_skew > 2)begin
        etr.o_error = 1'b1;
	etr.o_aligned = 1'b0;
	end
      mbx2.put(etr);
      tr.display("REF");
    end
  endtask
endclass */


class reference #(parameter WIDTH = 4, SKEW = 2);
  transaction tr;
  transaction etr;
  logic [WIDTH-1:0] shreg1[SKEW-1:0];
  logic [WIDTH-1:0] shreg2[SKEW-1:0];
  //logic [WIDTH-1:0] prev_shreg1[1:0];
  //logic[WIDTH-1:0] prev_shreg2[1:0];
  logic i_A1, i_A2;
  logic [1:0] skew;
  int i;
  logic first_i_stream1;
  mailbox #(transaction) mbx1;
  mailbox #(transaction) mbx2;
 
  /*  task test();
      shreg1[1] = prev_shreg1[1];
      shreg1[0] = prev_shreg1[0];
      shreg2[1] = prev_shreg2[1];
      shreg2[0] = prev_shreg2[0];
    endtask*/
  function new(mailbox #(transaction) mbx1, mailbox #(transaction) mbx2);
    this.mbx1 = mbx1;
    this.mbx2 = mbx2;
  endfunction

  task main();
    forever begin
      mbx1.get(tr);

      // create a fresh copy for expected transaction
      etr = new tr;  // clone/copy constructor, or manually assign fields
       for( i = 0; i <= SKEW; i++)begin
         shreg1[i] <= shreg1[i-1];
	 shreg2[i] <= shreg2[i-1];
       end
      if(i_A1 && i_A2)begin
        etr.o_aligned = 1'b1; 
      if (first_i_stream1) begin
          case(skew)
	   2'b00:etr.o_stream = {etr.i_stream2, etr.i_stream1};
	  2'b01 : etr.o_stream = {etr.i_stream2, shreg1[i]};
	   2'b10 : etr.o_stream = {etr.i_stream2,shreg1[i-1]};
	 endcase
      end
      if(!first_i_stream1)begin
          case(skew)
	 2'b00: etr.o_stream = {etr.i_stream1, etr.i_stream2};
	 2'b01 : etr.o_stream = {etr.i_stream1,shreg2[i]};
	 2'b10 : etr.o_stream = {etr.i_stream1, shreg2[i-1]};
	 endcase
      end
               etr.o_aligned = 1'b1;
        

      end/* else if (etr.i_force_skew > 2) begin
        etr.o_error   = 1'b1;
        etr.o_aligned = 1'b0;

      end else begin
        etr.o_stream  = '0;
        etr.o_aligned = 1'b0;
        etr.o_error   = 1'b1;
      end*/

      mbx2.put(etr);

      etr.display("REF");
    end
  endtask
endclass

