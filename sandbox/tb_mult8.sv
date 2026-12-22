module tb_mult8;
    logic signed [7:0] a, b;
    logic signed [15:0] product;

    mult8 uut (
        .a(a),
        .b(b),
        .product(product)
    );

    task automatic check(
        input logic signed [7:0] operand_a,
        input logic signed [7:0] operand_b,
        input logic signed [15:0] expected
    );
        a = operand_a;
        b = operand_b;
        #1;

        if (product !== expected)
            $error("%0d * %0d: expected %0d, got %0d", a, b, expected, product);
        else
            $display("PASS: %0d * %0d = %0d", a, b, product);
    endtask

    initial begin
        check(8'sd3, 8'sd4, 16'sd12);
        check(8'sd15, 8'sd10, 16'sd150);
        check(8'sd0, -8'sd128, 16'sd0);
        check(-8'sd1, -8'sd1, 16'sd1);
        check(8'sd127, 8'sd127, 16'sd16129);
        check(-8'sd128, 8'sd127, -16'sd16256);
        check(-8'sd128, -8'sd128, 16'sd16384);
        $finish;
    end
endmodule
