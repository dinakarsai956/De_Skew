//////////////////////////////////
//
//
//
//
//
//
//
//
//
//////////////////////////////////
interface de_skew #(parameter WIDTH = 4)();
  logic i_clk;
  logic i_rstn;
  logic [WIDTH-1:0]i_stream1;
  logic [WIDTH-1:0]i_stream2;
  logic [2*WIDTH-1:0] o_stream;
  logic [WIDTH-1:0] shreg1[1:0];
  logic [WIDTH-1:0] shreg2[1:0];
  logic i_test_mode;
 logic [1:0]i_force_skew;
  logic o_aligned;
  //logic o_error;

  clocking cb @(posedge i_clk);
    input o_stream, o_aligned;
    output i_force_skew, i_test_mode,i_stream1, i_stream2,  shreg1, shreg2;
  endclocking
  modport DRV(clocking cb);
  modport MON(clocking cb);
endinterface
