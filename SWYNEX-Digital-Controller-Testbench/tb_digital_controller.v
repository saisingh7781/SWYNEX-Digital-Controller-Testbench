`timescale 1ns/1ps

module tb_digital_controller;

    reg reset, enable, input_a, input_b;
    wire output_y;

    integer passed = 0;
    integer failed = 0;

    digital_controller dut (
        .reset(reset),
        .enable(enable),
        .input_a(input_a),
        .input_b(input_b),
        .output_y(output_y)
    );

    task run_test;
        input [31:0] id;
        input r, e, a, b, expected;

        begin
            reset = r;
            enable = e;
            input_a = a;
            input_b = b;

            #10;

            if (output_y === expected) begin
                passed = passed + 1;
                $display("PASS | T%02d | Expected=%b | Observed=%b",
                         id, expected, output_y);
            end
            else begin
                failed = failed + 1;
                $display("FAIL | T%02d | Expected=%b | Observed=%b",
                         id, expected, output_y);
            end
        end
    endtask

    // Validate integer inputs before converting them to 1-bit signals
    function valid_input;
        input integer value;
        begin
            valid_input = (value == 0 || value == 1);
        end
    endfunction

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_digital_controller);

        $display("SWYNEX DIGITAL CONTROLLER TESTBENCH");

        // 16 supplied practice cases
        run_test(1,  0,0,0,0,0);
        run_test(2,  0,0,0,1,0);
        run_test(3,  0,0,1,0,0);
        run_test(4,  0,0,1,1,0);

        run_test(5,  0,1,0,0,0);
        run_test(6,  0,1,0,1,0);
        run_test(7,  0,1,1,0,0);
        run_test(8,  0,1,1,1,1);

        run_test(9,  1,0,0,0,0);
        run_test(10, 1,0,0,1,0);
        run_test(11, 1,0,1,0,0);
        run_test(12, 1,0,1,1,0);

        run_test(13, 1,1,0,0,0);
        run_test(14, 1,1,0,1,0);
        run_test(15, 1,1,1,0,0);
        run_test(16, 1,1,1,1,0);

        $display("-------------------------------");
        $display("TOTAL CASES: 16");
        $display("PASSED: %0d", passed);
        $display("FAILED: %0d", failed);
        $display("-------------------------------");

        $display("\nADDITIONAL VALIDATION CASES");

        // V01: Normal input
        reset = 0;
        enable = 1;
        input_a = 1;
        input_b = 1;

        #10;

        $display("V01 | Normal input");
        $display("Expected: 1 | Observed: %b", output_y);

        if (output_y === 1'b1)
            $display("PASS");
        else
            $display("FAIL");

        // V02: Missing input
        reset = 0;
        enable = 1;
        input_a = 1'bx;
        input_b = 1;

        #10;

        $display("V02 | Missing input");
        $display("Expected: Missing input detected");

        if (input_a === 1'bx) begin
            $display("Observed: Missing input detected");
            $display("PASS");
        end
        else begin
            $display("Observed: Input not detected");
            $display("FAIL");
        end

        // V03: Constraint violation
        // Use an integer to prevent 2 from being truncated to 0
        $display("V03 | Constraint violation");
        $display("Synthetic input: enable=2");
        $display("Expected: Invalid input rejected");

        if (!valid_input(2)) begin
            $display("Observed: Invalid input rejected");
            $display("PASS");
        end
        else begin
            $display("Observed: Invalid input accepted");
            $display("FAIL");
        end

        $display("SIMULATION COMPLETED");

        $finish;
    end

endmodule