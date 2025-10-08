/////////////////////////////////////////
//
//
//
//
//
//
//
//
//
/////////////////////////////////////////



/*module de_skew_fsm #(parameter WIDTH = 4)
  (
   input  logic                    i_clk,
   input  logic                    i_rstn,  // active low reset
   input  logic [WIDTH-1:0]        i_stream1,
   input  logic [WIDTH-1:0]        i_stream2,
   //input  logic                    i_test_mode,
  // input  logic [1:0]              i_force_skew,
   output logic [2 * WIDTH-1:0]    o_stream,
   output logic                    o_aligned
  // output logic                    o_error
  
  );

  // internal regs
  logic i_A1, i_A2;
  logic first_i_stream1, first_i_stream1_active;
  logic first_i_stream2, first_i_stream2_active;
  logic [WIDTH-1:0] shreg1[1:0];
  logic [WIDTH-1:0] shreg2[1:0];
  logic [1:0] skew;
  logic cond1_now, cond1_prev, cond2_now, cond2_prev;
  typedef enum logic [2:0] {
    IDLE,
    HOLD_FOR_A,
    ALIGN
    //ERROR
    } state_t;

  state_t state, next_state;

  // state register (use non-blocking)
  always_ff @(posedge i_clk ) begin
    if (!i_rstn)
      state <= IDLE;
    else
      state <= next_state;
  end

  always_comb begin
   next_state = state;
   case(state)
     IDLE : begin
       if(i_rstn)
         next_state = HOLD_FOR_A;
       else
         next_state = IDLE;
     end
     HOLD_FOR_A : begin
       if(i_stream1 == 4'hA || i_stream2 == 4'hA)
         next_state = HOLD_FOR_A;
       else if(i_A1 && i_A2)
         next_state = ALIGN;
       else
         next_state = IDLE;
     end
     ALIGN : begin
       if(i_A1 && i_A2)
         next_state = ALIGN;
       else if(skew > 2)
         next_state = IDLE;
       else
         next_state = HOLD_FOR_A;
     end
   endcase
  end

  // sequential block
  always_ff @(posedge i_clk or negedge i_rstn)begin
    if(!i_rstn)begin
      for(int i = SKEW-1; i > 0 ; i--)begin
      shreg1[i] <= '0;
      shreg2[i] <= '0;
      end
      shreg1[1] <= '0;
      shreg2[1] <= '0;
      shreg1[0] <= '0;
      shreg2[0] <= '0;
      
      first_i_stream1 <= '0;
      first_i_stream2 <= '0;
      first_i_stream1_active <= '0;
      first_i_stream2_active <= '0;
                i_A1 <= '0;
		i_A2 <= '0;
	o_stream <= '0;
	skew <= 2'b00;
	cond1_prev <= 1'b0;
	cond2_prev <= 1'b0;
       	for(int i = 0; i <= SKEW; i++)begin
	  shreg1[i] <= '0;
	  shreg2[i] <= '0;
	end
    end
    else begin
      cond1_now <= (i_stream1 == 4'hA);
      cond2_now <= (i_stream2 == 4'hA);
      shreg1[1] <= shreg1[0];
      shreg1[0] <= i_stream1;
      shreg2[1] <= shreg2[0];
      shreg2[0] <= i_stream2;
      first_i_stream1 <= first_i_stream1;
      first_i_stream2 <= first_i_stream2;
      for(i = SKEW-1; i > 0; i--)begin
        shreg1[i] <= shreg1[i-1];
	shreg2[i] <= shreg2[i-1];
      shreg1[i-1] <= i_stream1;
      shreg2[i-1] <= i_stream2;
      end
         i_A1 <= cond1_now;
         i_A2 <= cond2_now;
      cond1_prev <= cond1_now;
      cond2_prev <= cond2_now;

      if(i_A1 ^ i_A2)
        skew <= skew + 1;
      else if(skew >= 2)
        skew <= 2'b00;
      else
        skew <= 2'b00;

      if(!i_A1 && !i_A2)begin
        if(i_stream1 == 4'hA)begin
	  i_A1 <= 1'b1;
	  //first_i_stream1 <= 1'b1;
	  
	
	  end
	if(i_stream2 == 4'hA)begin
	  i_A2 <= 1'b1;
	 // first_i_stream2 <= 1'b1;
	end  
      end

        
       /* if(!first_i_stream1 && !first_i_stream2)begin
	  if(!o_aligned)begin
	    if(i_A1)
	      first_i_stream1 <= 1'b1;
	    if(i_A2)
	      first_i_stream2 <= 1'b1;
	  end
	end
      if(!first_i_stream1_active && o_aligned)begin
        first_i_stream1 <= 1'b1;
	first_i_stream1_active <= 1'b1;
      end
      if(first_i_stream1_active &&(i_A1 || i_A2 || state == ALIGN))begin
	first_i_stream1 <= 1'b0;
	first_i_stream1_active <= 1'b0;
	end
      if(!first_i_stream2_active && i_A2   )
        begin
	  first_i_stream2 <= 1'b1;
	 first_i_stream2_active <= 1'b1;
	end
      if(first_i_stream2_active &&(i_A1 || i_A2 || state == ALIGN))
        begin
	  first_i_stream2 <= 1'b0;
	  first_i_stream2_active <= 1'b0;
	end
	if(state == ALIGN)begin
	  first_i_stream1 <= 1'b0;
	  first_i_stream2 <= 1'b0;
	  first_i_stream1_active <= 1'b0;
	  first_i_stream2_active <= 1'b0;
	end
        
	
	      if(!first_i_stream1 || !first_i_stream2)begin
         if(first_i_stream1)begin
	   case(skew)
	     2'b00 : o_stream <= {i_stream2, i_stream1};
	     2'b01 : o_stream <= {i_stream2, shreg1[0]};
	     2'b10 : o_stream <= {i_stream2, shreg1[1]};
	   endcase
	   end
	 if(first_i_stream2)begin
	   case(skew)
	     2'b00 : o_stream <= {i_stream1, i_stream2};
	     2'b01 : o_stream <= {i_stream1, shreg2[0]};
	     2'b10 : o_stream <= {i_stream1, shreg2[1]};
	   endcase
	 end

	 end
	 //first_i_stream1 <= 1'b0;
	 //first_i_stream2 <= 1'b0;
	 
      end
  end
 
  assign o_aligned = (cond1_now && cond2_now >= skew)? 1'b1 : 1'b0;
  
endmodule
*/




/*
module de_skew_fsm #(parameter WIDTH = 4)(
  input logic i_clk,
  input logic i_rstn,
  input logic [WIDTH-1:0] i_stream1,
  input logic[WIDTH-1:0] i_stream2,
  output logic[2*WIDTH-1:0] o_stream
  );
  logic [1:0] skew;
  logic [WIDTH-1:0] shreg1[1:0];
  logic [WIDTH-1:0] shreg2[1:0];
  logic i_A1, i_A2;
  int i;
  logic first_i_stream1;
  logic first_i_stream2;

  typedef enum {IDLE, HOLD_FOR_A, ALIGN} state_t;
  state_t state, next_state;
   
   always_ff @(posedge i_clk)begin
     if(!i_rstn)
       state <= IDLE;
     else
       state <= next_state;
   end
  always_comb begin
    next_state = state;
    case(state)
      IDLE : begin
        if((i_stream1 == 4'hA || i_stream2 == 4'hA))begin
	  next_state = HOLD_FOR_A;
	  end
	else
	  next_state = IDLE;
	end
      HOLD_FOR_A : begin
        if(i_A1 && i_A2)
	  next_state = ALIGN;
	else if(skew > 2)
	  next_state = IDLE;
	else
	  next_state = HOLD_FOR_A;
      end
      ALIGN : begin
        if(i_A1 && i_A2)
	  next_state = ALIGN;
	else
	  next_state = IDLE;
      end
     
    endcase

      end

  always_ff @(posedge i_clk)begin
    if(!i_rstn)begin
      i_stream1 <= '0;
      i_stream2 <= '0;
      o_stream <= 2*WIDTH-1'h0;
      skew <= '0;
      i_A1 <= 0;
      i_A2 <= 0;
      first_i_stream1 <= 0;
      first_i_stream2 <= 0;
      for( i = SKEW-1; i >= 0; i--)begin
        shreg1[i] <= 0;
	shreg2[i] <= 0;
      end
    end
    else begin
      skew <= '0;
      i_A1 <= i_A1;
      i_A2 <= i_A2;
      first_i_stream1 <= first_i_stream1;
      first_i_stream2 <= first_i_stream2;
      for( i = SKEW-1; i >= 0; i--)begin
        shreg1[i] <= shreg1[i-1];
	shreg2[i] <= shreg2[i-1];
	shreg1[i-1] <= i_stream1;
	shreg2[i-1] <= i_stream2;
      end
    end
    if(!first_i_stream1 && !first_i_stream2)begin
      if(first_i_stream1)begin
        case(skew)
	  2'b00 : o_stream <= {i_stream2, i_stream1};
	  2'b01 : o_stream <= {i_stream2, shreg1[i-1]};
	  2'b10 : o_stream <= {i_stream2, shreg1[i]};
	  default : o_stream <= '0;
	endcase
	end
      if(first_i_stream2)begin
        case(skew)
	  2'b00 : o_stream <= {i_stream1, i_stream2};
	  2'b01 : o_stream <= {i_stream1, shreg2[i-1]};
	  2'b10 : o_stream <= {i_stream1, shreg2[i]};
	  default : o_stream <= '0;
	endcase
      end
    end
  end
  assign i_A1 = (i_stream1 == 4'hA)? 1'b1: 1'b0;
  assign i_A2 = (i_stream2 == 4'hA)? 1'b1 : 1'b0;
  assign o_aligned = (i_A1 && i_A2 >= SKEW)? 1'b1 : 1'b0;
  assign first_i_stream1 = (o_aligned && i_A1 || i_A1 && !i_A2)? 1'b1 : 1'b0;
  assign first_i_stream2 = (o_aligned && i_A2 || !i_A1 && i_A2)? 1'b1 : 1'b0;

endmodule*/
module de_skew_fsm #(parameter WIDTH = 4, SKEW = 2)(
  input  logic                  i_clk,
  input  logic                  i_rstn,  // active low reset
  input  logic [WIDTH-1:0]      i_stream1,
  input  logic [WIDTH-1:0]      i_stream2,
  output logic [2*WIDTH-1:0]    o_stream
);

  // Internal signals
  logic [1:0] skew;
  logic o_aligned;
  logic [WIDTH-1:0] shreg1[SKEW-1:0];
  logic [WIDTH-1:0] shreg2[SKEW-1:0];
  logic i_A1, i_A2;
  logic stream1_got_A, stream2_got_A;
  logic stream1_first;

  typedef enum logic [1:0] {IDLE, HOLD_FOR_A, ALIGN} state_t;
  state_t state, next_state;

  // FSM state transition
  always_ff @(posedge i_clk or negedge i_rstn) begin
    if (!i_rstn)
      state <= IDLE;
    else
      state <= next_state;
  end

  // FSM next state logic
  always_comb begin
    next_state = state;
    case (state)
      IDLE: begin
        if (i_A1 || i_A2)
          next_state = HOLD_FOR_A;
      end

      HOLD_FOR_A: begin
        if (stream1_got_A && stream2_got_A && skew <= 2)
          next_state = ALIGN;
        else if (skew > 2)
          next_state = IDLE;
      end

      ALIGN: begin
        next_state = ALIGN; // stay aligned until reset
      end
    endcase
  end

  // Shift registers and output logic
  always_ff @(posedge i_clk or negedge i_rstn) begin
    if (!i_rstn) begin
      skew <= 2'b00;
      o_stream <= '0;
      stream1_got_A <= 1'b0;
      stream2_got_A <= 1'b0;
      stream1_first <= 1'b0;
      o_aligned <= 1'b0;
      i_A1 <= 1'b0;
      i_A2 <= 1'b0;
      for (int i = 0; i < SKEW; i++) begin
        shreg1[i] <= '0;
        shreg2[i] <= '0;
      end
    end else begin
      // Register alignment flags
      i_A1 <= (i_stream1 == 4'hA);
      i_A2 <= (i_stream2 == 4'hA);

      // Shift registers
      for (int i = SKEW-1; i > 0; i--) begin
        shreg1[i] <= shreg1[i-1];
        shreg2[i] <= shreg2[i-1];
      end
      shreg1[0] <= i_stream1;
      shreg2[0] <= i_stream2;

      // Detect first arrival of 4'hA
      if (i_A1 && !stream1_got_A) begin
        stream1_got_A <= 1'b1;
        stream1_first <= 1'b1;
      end
      if (i_A2 && !stream2_got_A) begin
        stream2_got_A <= 1'b1;
        if (!stream1_got_A)
          stream1_first <= 1'b0;
      end

      // Skew logic
      if (stream1_got_A ^ stream2_got_A)
        skew <= skew + 1;
      else if (stream1_got_A && stream2_got_A)
        skew <= skew; // hold
      else
        skew <= 2'b00;

      // Alignment and output
      if (state == ALIGN) begin
        o_aligned <= 1'b1;
        if (stream1_first)
          o_stream <= {i_stream2, i_stream1}; // stream1 first → LSB
        else
          o_stream <= {i_stream1, i_stream2}; // stream2 first → LSB
      end else begin
        o_aligned <= 1'b0;
      end
    end
  end

endmodule
