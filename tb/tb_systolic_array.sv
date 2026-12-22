// MiniMatrix: self-checking tests for the 2x2 systolic array.
module tb_systolic_array;
    localparam N = 2;

    logic clk, rst, clear;
    logic signed [7:0] a_in [N];
    logic a_valid_in [N];
    logic signed [7:0] b_in [N];
    logic b_valid_in [N];
    logic signed [31:0] acc_out [N][N];
    logic signed [7:0] A [N][N];
    logic signed [7:0] B [N][N];
    logic signed [7:0] random_bits;
    int expected;

    systolic_array #(.N(N)) u_array (
        .clk(clk),
        .rst(rst),
        .clear(clear),
        .a_in(a_in),
        .a_valid_in(a_valid_in),
        .b_in(b_in),
        .b_valid_in(b_valid_in),
        .acc_out(acc_out)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task automatic run;
        @(negedge clk);
        clear = 1'b1;
        for (int i = 0; i < N; i++) begin
            a_in[i] = '0;
            a_valid_in[i] = 1'b0;
            b_in[i] = '0;
            b_valid_in[i] = 1'b0;
        end

        @(negedge clk);
        clear = 1'b0;
        for (int t = 0; t < 2*N; t++) begin
            for (int i = 0; i < N; i++) begin
                a_valid_in[i] = (t >= i) && (t < i + N);
                if (a_valid_in[i])
                    a_in[i] = A[i][t-i];
                else
                    a_in[i] = '0;

                b_valid_in[i] = (t >= i) && (t < i + N);
                if (b_valid_in[i])
                    b_in[i] = B[t-i][i];
                else
                    b_in[i] = '0;
            end
            @(negedge clk);
        end

        for (int i = 0; i < N; i++) begin
            for (int j = 0; j < N; j++) begin
                expected = int'(A[i][0]) * int'(B[0][j])
                         + int'(A[i][1]) * int'(B[1][j]);
                if (acc_out[i][j] !== expected)
                    $error("C[%0d][%0d]: got %0d, expected %0d",
                           i, j, acc_out[i][j], expected);
            end
        end
    endtask

    initial begin
        rst = 1'b1;
        clear = 1'b0;
        for (int i = 0; i < N; i++) begin
            a_in[i] = '0;
            a_valid_in[i] = 1'b0;
            b_in[i] = '0;
            b_valid_in[i] = 1'b0;
        end

        repeat (2) @(negedge clk);
        rst = 1'b0;

        A[0][0] = 1; A[0][1] = 2;
        A[1][0] = 3; A[1][1] = 4;
        B[0][0] = 5; B[0][1] = 6;
        B[1][0] = 7; B[1][1] = 8;
        run();

        if (acc_out[0][0] !== 32'sd19 ||
            acc_out[0][1] !== 32'sd22 ||
            acc_out[1][0] !== 32'sd43 ||
            acc_out[1][1] !== 32'sd50)
            $error("known matrix product did not match [[19,22],[43,50]]");

        for (int trial = 0; trial < 100; trial++) begin
            for (int i = 0; i < N; i++) begin
                for (int j = 0; j < N; j++) begin
                    random_bits = 8'($urandom);
                    A[i][j] = random_bits;
                    random_bits = 8'($urandom);
                    B[i][j] = random_bits;
                end
            end
            run();
        end

        $display("tb_systolic_array: all checks passed");
        $finish;
    end
endmodule
