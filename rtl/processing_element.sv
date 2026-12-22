// MiniMatrix: register operand/valid inputs and accumulate valid products.
module processing_element (
    input logic clk,
    input logic rst,
    input logic clear,
    input logic signed [7:0] a_in,
    input logic a_valid_in,
    input logic signed [7:0] b_in,
    input logic b_valid_in,
    output logic signed [7:0] a_out,
    output logic a_valid_out,
    output logic signed [7:0] b_out,
    output logic b_valid_out,
    output logic signed [31:0] acc
);
    mac_unit mac_inst (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .en(a_valid_in && b_valid_in),
        .a(a_in),
        .b(b_in),
        .acc(acc)
    );

    always_ff @(posedge clk) begin
        if (rst) begin
            a_out <= 8'sd0;
            a_valid_out <= 1'b0;
            b_out <= 8'sd0;
            b_valid_out <= 1'b0;
        end else begin
            a_out <= a_in;
            a_valid_out <= a_valid_in;
            b_out <= b_in;
            b_valid_out <= b_valid_in;
        end
    end
endmodule
