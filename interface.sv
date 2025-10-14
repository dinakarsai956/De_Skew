//////////////////////////////////
//Interface created based on inputs and outputs are present whereas we have
//clocking block as well as modports to driver and monitor.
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

clocking drv_cb @(posedge i_clk);
    output i_stream1, i_stream2, i_test_mode, i_force_skew;
    input  o_stream, o_aligned, shreg1, shreg2;
  endclocking
  
   clocking mon_cb @(posedge i_clk);
    input i_stream1, i_stream2, i_test_mode, i_force_skew;
    input o_stream, o_aligned, shreg1, shreg2;
  endclocking
  modport DRV (clocking drv_cb, input i_rstn);
  modport MON (clocking mon_cb, input i_rstn);
  endinterface
