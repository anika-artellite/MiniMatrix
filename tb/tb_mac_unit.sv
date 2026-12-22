module tb_mac_unit;
    logic clk;
    logic rst;
    logic clear;
    logic en;
    logic signed [7:0] a, b;
    logic signed [31:0] acc;
    int expected = 0;
    logic [17:0] random_bits;

    mac_unit uut (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .en(en),
        .a(a),
        .b(b),
        .acc(acc)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    task automatic step(
        input logic signed [7:0] x,
        input logic signed [7:0] y,
        input logic e,
        input logic c
    );
        a = x;
        b = y;
        en = e;
        clear = c;
        @(negedge clk);

        if (c)
            expected = 0;
        else if (e)
            expected += x * y;

        if (acc !== expected)
            $error("a=%0d b=%0d en=%0b clr=%0b: acc=%0d, expected %0d",
                   x, y, e, c, acc, expected);
    endtask

    initial begin
        rst = 1;
        clear = 0;
        en = 0;
        a = 0;
        b = 0;

        @(negedge clk);
        rst = 0;
        if (acc !== expected)
            $error("after reset: acc=%0d, expected %0d", acc, expected);

        step(8'sd3, 8'sd4, 1'b1, 1'b0);
        step(8'sd2, 8'sd5, 1'b1, 1'b0);
        step(-8'sd3, 8'sd4, 1'b1, 1'b0);
        step(8'sd3, -8'sd4, 1'b1, 1'b0);

        step(8'sd7, 8'sd9, 1'b0, 1'b0);
        step(-8'sd11, 8'sd13, 1'b0, 1'b0);
        step(8'sd127, -8'sd128, 1'b0, 1'b0);

        step(8'sd1, 8'sd1, 1'b1, 1'b1);
        step(-8'sd128, -8'sd128, 1'b1, 1'b0);
        for (int i = 1; i < 200; i++)
            step(-8'sd128, -8'sd128, 1'b1, 1'b0);

        for (int i = 0; i < 100; i++) begin
            random_bits = 18'($urandom);
            step(random_bits[7:0], random_bits[15:8],
                 random_bits[16], random_bits[17]);
        end

        $display("tb_mac_unit: all checks passed");
        $finish;
    end
endmodule
