module Systolic_Array_tb ();

parameter integer DATA_WIDTH = 16;
  parameter integer N_SIZE = 4;

reg clk_tb;
  reg rst_n_tb;
  reg valid_in_tb;
  reg [DATA_WIDTH-1:0] matrix_a_in_tb [N_SIZE-1:0];
  reg [DATA_WIDTH-1:0] matrix_b_in_tb [N_SIZE-1:0];

  wire valid_out_tb;
  wire [(2*DATA_WIDTH)-1:0] matrix_c_out_tb [N_SIZE-1:0];


localparam int clock_period  = 10;

always # (clock_period/2) clk_tb=~clk_tb;
systolic_array #(.N_SIZE(N_SIZE))dut(
  .clk(clk_tb),
  .rst_n(rst_n_tb),
  .valid_in(valid_in_tb),
  .matrix_a_in(matrix_a_in_tb),
  .matrix_b_in(matrix_b_in_tb),
  .valid_out(valid_out_tb),
  .matrix_c_out(matrix_c_out_tb)
);

initial begin
  clk_tb = 1'b0;
  rst_n_tb =1'b0;
  valid_in_tb = 1'b0;

#clock_period
  rst_n_tb = 1'b1;
#clock_period
  valid_in_tb = 1'b1;

   matrix_a_in_tb [0] = 'd1;
   matrix_a_in_tb [1] = 'd3;
   matrix_a_in_tb [2] = 'd2;
   matrix_a_in_tb [3] = 'd1;

   matrix_b_in_tb [0] = 'd2;
   matrix_b_in_tb [1] = 'd1;
   matrix_b_in_tb [2] = 'd0;
   matrix_b_in_tb [3] = 'd3;

#clock_period
  
   matrix_a_in_tb [0] = 'd2;
   matrix_a_in_tb [1] = 'd1;
   matrix_a_in_tb [2] = 'd0;
   matrix_a_in_tb [3] = 'd2;

   matrix_b_in_tb [0] = 'd1;
   matrix_b_in_tb [1] = 'd2;
   matrix_b_in_tb [2] = 'd1;
   matrix_b_in_tb [3] = 'd0;

#clock_period
  
   matrix_a_in_tb [0] = 'd0;
   matrix_a_in_tb [1] = 'd2;
   matrix_a_in_tb [2] = 'd1;
   matrix_a_in_tb [3] = 'd1;

   matrix_b_in_tb [0] = 'd0;
   matrix_b_in_tb [1] = 'd1;
   matrix_b_in_tb [2] = 'd2;
   matrix_b_in_tb [3] = 'd1;

#clock_period
  
   matrix_a_in_tb [0] = 'd1;
   matrix_a_in_tb [1] = 'd0;
   matrix_a_in_tb [2] = 'd3;
   matrix_a_in_tb [3] = 'd2;

   matrix_b_in_tb [0] = 'd3;
   matrix_b_in_tb [1] = 'd0;
   matrix_b_in_tb [2] = 'd1;
   matrix_b_in_tb [3] = 'd2;

#clock_period

valid_in_tb = 1'b0;

# (6*clock_period);

# (6*clock_period);
$stop;

end
endmodule