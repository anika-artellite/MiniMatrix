// MiniMatrix: parameterized output-stationary systolic array.
module systolic_array #(parameter N = 2) (
    input  logic clk, rst, clear,
    input  logic signed [7:0] a_in [N],
    input  logic a_valid_in [N],
    input  logic signed [7:0] b_in [N],
    input  logic b_valid_in [N],
    output logic signed [31:0] acc_out [N][N]
);
    logic signed [7:0] a_bus [N][N+1];
    logic signed [7:0] b_bus [N+1][N];
    logic av_bus [N][N+1];
    logic bv_bus [N+1][N];

    genvar r, c;
    generate
        for (r = 0; r < N; r++) begin : feed_a
            assign a_bus[r][0] = a_in[r];
            assign av_bus[r][0] = a_valid_in[r];
        end
        for (c = 0; c < N; c++) begin : feed_b
            assign b_bus[0][c] = b_in[c];
            assign bv_bus[0][c] = b_valid_in[c];
        end

        for (r = 0; r < N; r++) begin : row
            for (c = 0; c < N; c++) begin : col
                processing_element u_pe (
                    .clk(clk),
                    .rst(rst),
                    .clear(clear),
                    .a_in(a_bus[r][c]),
                    .a_valid_in(av_bus[r][c]),
                    .a_out(a_bus[r][c+1]),
                    .a_valid_out(av_bus[r][c+1]),
                    .b_in(b_bus[r][c]),
                    .b_valid_in(bv_bus[r][c]),
                    .b_out(b_bus[r+1][c]),
                    .b_valid_out(bv_bus[r+1][c]),
                    .acc(acc_out[r][c])
                );
            end
        end
    endgenerate
endmodule
