// mac_unit.sv

module mac_unit (
    input logic clk,
    input logic rst,
    input logic clear,
    input logic en,
    input logic signed [7:0] a,
    input logic signed [7:0] b,
    output logic signed [31:0] acc
);
    logic signed [15:0] product;

    assign product = a * b;

    always_ff @(posedge clk) begin
        if (rst) begin
            acc <= 32'sd0;
        end else if (clear) begin
            acc <= 32'sd0;
        end else if (en) begin
            acc <= acc + {{16{product[15]}}, product}; // Sign-extend product to 32 bits
        end
    end

endmodule
