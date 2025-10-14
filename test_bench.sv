/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//In this testbench environment we are testing the with different inputs here we included two files a package it consists of 
//generator class, driver, monitor,scoreboard, environment class and design of
//de_skew also included in it. we call environment class in testbench.
//
////////////////////////////////////////////////////////////

`include"package.sv"
`include"de_skew_fsm.sv"
module tb;
  environment env;
  parameter WIDTH = 4;
  logic i_clk, i_rstn;
  de_skew #(WIDTH)des();
  de_skew_fsm #(.WIDTH(WIDTH)) dut(.i_clk(des.i_clk), .i_rstn(des.i_rstn), .i_stream1(des.i_stream1), .i_stream2(des.i_stream2), .o_stream(des.o_stream));

  initial begin
    env = new(des);
    env.main();
  end
  initial begin
   
    des.i_clk = 1;
    //des.i_rstn = 0;
  end
  always #5 des.i_clk = ~des.i_clk;
  initial begin
   des.i_rstn = 0;
   #30;
   des.i_rstn = 1;
   #50;
   
   
  end
  initial begin
  #1000;
     $finish;
  end
endmodule
