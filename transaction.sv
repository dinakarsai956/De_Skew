//////////////////////////////////////////////////////////////////////////////////////////////////////
//   The transaction class defines a single operation used to verify the stream alignment logic.
//It encapsulates both randomized input signals and DUT output responses for one test scenario.The class includes two input data streams (i_stream1, i_stream2), con//trol signals to configure test behavior (i_force_skew, i_test_mode, and skew), and output fields (o_stream, o_aligned, o_error) that capture DUT results.
//Random cyclic generation (randc) is applied to the input streams to ensure exhaustive pattern coverage, while constraints maintain specific relationships when i_ //  force_skew exceeds a threshold.
//  The display() method is provided to print the transaction details for debugging and analysis
/////////////////////////////////////////////////////////////////////////////////////////////////

class transaction #(parameter WIDTH = 4);
  randc bit[WIDTH-1:0] i_stream1;
  randc bit[WIDTH-1:0] i_stream2;
       bit[2*WIDTH-1:0] o_stream;
  rand bit [1:0]skew;
  rand bit i_force_skew;
  rand bit i_test_mode;
       bit o_aligned;
       bit o_error;
    constraint data{if(i_force_skew > 2)i_stream1 == 4'hA ; if(i_force_skew > 2)i_stream2 == 4'hA;}
       function void display(input string tag);
          $display("Value of i_stream1 : %h \t i_stream2 : %h \t o_stream : %h \t o_aligned : %h \t o_error : %h", i_stream1, i_stream2, o_stream, o_aligned, o_error);
       endfunction
endclass
