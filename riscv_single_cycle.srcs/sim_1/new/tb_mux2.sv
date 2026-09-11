`timescale 1ns / 1ps

module tb_mux2;
    logic[31:0] a, b, out;
    logic sel;
    
    mux2 dut (.a(a), .b(b), .sel(sel), .out(out));
    
initial begin
    // directed test
    a = 32'd2; b = 32'd5; sel = 1'b0; #10;
    check_output();
    a = 32'd2; b = 32'd5; sel = 1'b1; #10;
    check_output();
    $finish;
    end
    
    
task check_output();
    if (sel == 0 && out !== a)
        $error("Mismatch: a=%0d b=%0d sel=%0b out=%0d (Expected: %0d)", a, b, sel, out, a);
    else if (sel == 1 && out !== b)
        $error("Mismatch: a=%0d b=%0d sel=%0b out=%0d (Expected: %0d)", a, b, sel, out, b);
endtask

endmodule
