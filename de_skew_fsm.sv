////////////////////////////////////////////////////////////////////
//  Design of De_skew module by taking two input streams whereas which stream
//  goes input as 'A' in two streams will be considered at LSB position and
//  they have to concatenate them when condition that both streams get A at
//  max of two skew cycles . 
////////////////////////////////////////////////////////////////////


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
