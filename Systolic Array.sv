module systolic_array #(
  parameter integer DATA_WIDTH = 16,
  parameter integer N_SIZE = 5
) (
  input clk,
  input rst_n,
  input valid_in,
  input [DATA_WIDTH-1:0] matrix_a_in [N_SIZE-1:0],
  input [DATA_WIDTH-1:0] matrix_b_in [N_SIZE-1:0],

  output reg valid_out,
  output reg [(2*DATA_WIDTH)-1:0] matrix_c_out [N_SIZE-1:0]
);

integer i;

localparam int count_max_bits = $clog2(3*N_SIZE);
localparam int count_out_bits = $clog2(N_SIZE);
  
reg [(2*DATA_WIDTH)-1:0] pe [N_SIZE-1:0] [N_SIZE-1:0];
reg [(DATA_WIDTH)-1:0] pe_a_temp [N_SIZE-1:0] [N_SIZE-1:0];
reg [(DATA_WIDTH)-1:0] pe_b_temp [N_SIZE-1:0] [N_SIZE-1:0];

wire [DATA_WIDTH-1:0] a_delayed_out [N_SIZE-2:0];
wire [DATA_WIDTH-1:0] b_delayed_out [N_SIZE-2:0];

reg [count_max_bits:0] edge_count;
reg [count_out_bits:0] out_count;
reg out_flag;
genvar j;
generate
  for (j = 1; j < N_SIZE; j++) 
  begin : delay_gen
    reg [DATA_WIDTH-1:0] a_delayed [j-1:0];
    reg [DATA_WIDTH-1:0] b_delayed [j-1:0];

    assign a_delayed_out [j-1] = a_delayed [j-1];
    assign b_delayed_out [j-1] = b_delayed [j-1];

    always @ (posedge clk or negedge rst_n)
begin
  if (~rst_n)
  begin
    for (i = 0; i<j; i++)
    begin
        a_delayed[i] <= 'd0;
        b_delayed[i] <= 'd0;
    end
  end
  else if (valid_in)
  begin
        a_delayed[0] <= matrix_a_in [j];
        b_delayed[0] <= matrix_b_in [j];
        for (i = 1; i<j; i++)
        begin
          a_delayed[i] <= a_delayed[i-1];
          b_delayed[i] <= b_delayed[i-1];
        end
  end

  else
  begin
          a_delayed[0] <= 'd0;
          b_delayed[0] <= 'd0;
        for (i = 1; i<j; i++)
        begin
          a_delayed[i] <= a_delayed[i-1];
          b_delayed[i] <= b_delayed[i-1];
        end
  end
  end
end
 
endgenerate

always @ (posedge clk or negedge rst_n)
begin
  if (~rst_n)
  begin
    for (i = 0; i<N_SIZE; i++)
    begin
      for (int k = 0; k<N_SIZE; k++)
      begin
        pe [i][k] <= 'd0;
        pe_a_temp [i][k] <= 'd0;
        pe_b_temp [i][k] <= 'd0;
      end
    end
  end

  else if (valid_in)
  begin
    pe [0][0] <= pe [0][0] + (matrix_a_in [0] * matrix_b_in[0]);
    pe_a_temp [0][0] <= matrix_a_in[0];
    pe_b_temp [0][0] <= matrix_b_in[0];
    for (i = 1; i<N_SIZE; i++)
    begin
      pe_a_temp [i][0] <= a_delayed_out[i-1];
      pe_b_temp [0][i] <= b_delayed_out[i-1];
    end

 
   for (i = 0; i<N_SIZE; i++)
    begin
      for (int k = 1; k<N_SIZE; k++)
      begin
        pe_a_temp [i][k] <= pe_a_temp [i][k-1];
        pe_b_temp [k][i] <= pe_b_temp [k-1][i];
      end
    end


    for (i = 1; i<N_SIZE; i++)
    begin
      pe [0][i] <= pe [0][i] + (pe_a_temp [0][i-1] * b_delayed_out[i-1]);
      pe [i][0] <= pe [i][0] + (a_delayed_out[i-1] * pe_b_temp [i-1][0]);
    end

 for (i = 1; i<N_SIZE; i++)
    begin
      for (int k = 1; k<N_SIZE; k++)
      begin
        pe [i][k] <= pe [i][k] + (pe_a_temp [i][k-1] * pe_b_temp[i-1][k]);
      end
    end
  end

  else
  begin
    for (i = 0; i<N_SIZE; i++)
    begin
     // pe_a_temp [i][0] <= 'd0;
     // pe_b_temp [0][i] <= 'd0;
    end
    for (i = 1; i<N_SIZE; i++)
    begin
      pe_a_temp [i][0] <= a_delayed_out[i-1];
      pe_b_temp [0][i] <= b_delayed_out[i-1];
    end

    //should be also if not valid_in
    for (i = 0; i<N_SIZE; i++)
    begin
      for (int k = 1; k<N_SIZE; k++)
      begin
        pe_a_temp [i][k] <= pe_a_temp [i][k-1];
        pe_b_temp [k][i] <= pe_b_temp [k-1][i];
      end
    end


  for (i = 1; i<N_SIZE; i++)
    begin
      pe [0][i] <= pe [0][i] + (pe_a_temp [0][i-1] * b_delayed_out[i-1]);
      pe [i][0] <= pe [i][0] + (a_delayed_out[i-1] * pe_b_temp [i-1][0]);
    end

   for (i = 1; i<N_SIZE; i++)
    begin
      for (int k = 1; k<N_SIZE; k++)
      begin
        pe [i][k] <= pe [i][k] + (pe_a_temp [i][k-1] * pe_b_temp[i-1][k]);
      end
    end

    if (edge_count == ((3*N_SIZE)-1))
    begin
      for (i = 0; i<N_SIZE; i++)
    begin
      for (int k = 0; k<N_SIZE; k++)
      begin
        pe [i][k] <= 'd0;
        pe_a_temp [i][k] <= 'd0;
        pe_b_temp [i][k] <= 'd0;
      end
    end

    end
end
end

always @ (posedge clk or negedge rst_n)
begin
  if(~rst_n)
  begin
    edge_count <='d0;
    out_count <='d0;
    valid_out <='b0;
  end

   else if (edge_count == ((3*N_SIZE)-1))
  begin
    edge_count <='d0; 
    out_count <='d0;
    valid_out <='b0;
  end

  else if (valid_in)
  begin
    edge_count <= edge_count + 1;
  end

  else if (edge_count >= (2*N_SIZE)-1)
  begin
    edge_count <= edge_count + 1;
    valid_out <='b1;
    if (valid_out)
    out_count <=out_count+1;
  end

  else
  begin
    edge_count <= edge_count + 1;
  end
end

always @ (*)
begin
for (i =0 ;i<N_SIZE ;i++ ) begin
   matrix_c_out [i] = pe[out_count][i];
end
end
endmodule