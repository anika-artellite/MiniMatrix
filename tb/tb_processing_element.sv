// MiniMatrix: self-checking tests for PE forwarding and MAC accumulation.
module tb_processing_element;
    logic clk;
    logic rst;
    logic clear;
    logic signed [7:0] a_in, b_in;
    logic a_valid_in, b_valid_in;
    logic signed [7:0] a_out, b_out;
    logic a_valid_out, b_valid_out;
    logic signed [31:0] acc;
    logic signed [7:0] prev_a, prev_b;
    logic prev_av, prev_bv;
    int expected = 0;
    logic [18:0] random_bits;

    processing_element uut (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .a_in(a_in),
        .a_valid_in(a_valid_in),
        .b_in(b_in),
        .b_valid_in(b_valid_in),
        .a_out(a_out),
        .a_valid_out(a_valid_out),
        .b_out(b_out),
        .b_valid_out(b_valid_out),
        .acc(acc)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task automatic step(
        input logic signed [7:0] x,
        input logic signed [7:0] y,
        input logic av,
        input logic bv,
        input logic c
    );
        @(negedge clk);
        a_in = x;
        b_in = y;
        a_valid_in = av;
        b_valid_in = bv;
        clear = c;

        #1;
        if (a_out !== prev_a || a_valid_out !== prev_av ||
            b_out !== prev_b || b_valid_out !== prev_bv)
            $error("outputs changed before clock edge: got a=%0d av=%0b b=%0d bv=%0b; expected a=%0d av=%0b b=%0d bv=%0b",
                   a_out, a_valid_out, b_out, b_valid_out,
                   prev_a, prev_av, prev_b, prev_bv);

        @(posedge clk);
        #1;
        if (c)
            expected = 0;
        else if (av && bv)
            expected += x * y;

        if (a_out !== x || a_valid_out !== av ||
            b_out !== y || b_valid_out !== bv)
            $error("forwarding mismatch: a=%0d av=%0b b=%0d bv=%0b; got a=%0d av=%0b b=%0d bv=%0b",
                   x, av, y, bv, a_out, a_valid_out, b_out, b_valid_out);
        if (acc !== expected)
            $error("acc mismatch: a=%0d b=%0d av=%0b bv=%0b clear=%0b; got %0d, expected %0d",
                   x, y, av, bv, c, acc, expected);

        prev_a = x;
        prev_b = y;
        prev_av = av;
        prev_bv = bv;
    endtask

    initial begin
        rst = 1'b1;
        clear = 1'b0;
        a_in = 8'sd9;
        b_in = -8'sd7;
        a_valid_in = 1'b1;
        b_valid_in = 1'b1;

        @(posedge clk);
        #1;
        if (a_out !== 8'sd0 || a_valid_out !== 1'b0 ||
            b_out !== 8'sd0 || b_valid_out !== 1'b0 || acc !== 32'sd0)
            $error("reset mismatch: a=%0d av=%0b b=%0d bv=%0b acc=%0d",
                   a_out, a_valid_out, b_out, b_valid_out, acc);

        prev_a = 8'sd0;
        prev_b = 8'sd0;
        prev_av = 1'b0;
        prev_bv = 1'b0;

        @(negedge clk);
        rst = 1'b0;
        a_in = 8'sd0;
        b_in = 8'sd0;
        a_valid_in = 1'b0;
        b_valid_in = 1'b0;

        step(8'sd3, 8'sd4, 1'b1, 1'b1, 1'b0);
        step(-8'sd3, 8'sd4, 1'b1, 1'b1, 1'b0);
        step(8'sd3, -8'sd4, 1'b1, 1'b1, 1'b0);
        step(8'sd9, -8'sd2, 1'b1, 1'b0, 1'b0);
        step(-8'sd128, 8'sd127, 1'b0, 1'b1, 1'b0);
        step(-8'sd128, -8'sd128, 1'b1, 1'b1, 1'b0);
        step(8'sd7, 8'sd8, 1'b1, 1'b1, 1'b1);
        step(8'sd5, 8'sd6, 1'b0, 1'b0, 1'b0);

        for (int i = 0; i < 100; i++) begin
            random_bits = 19'($urandom);
            step(random_bits[7:0], random_bits[15:8],
                 random_bits[16], random_bits[17], random_bits[18]);
        end

        $display("tb_processing_element: all checks passed");
        $finish;
    end
endmodule
