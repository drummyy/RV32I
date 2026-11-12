`timescale 1ns / 1ps

module tb_mux2;
    logic [31:0] d0, d1, y;
    logic b0, b1, z;
    logic        s0, s1;
    logic expected;

    mux2 #(32) dut (.a(d0), .b(d1), .sel(s0), .out(y));
    mux2 #(1) dut2 (.a(b0), .b(b1), .sel(s1), .out(z));

    int errors = 0;
     
    task automatic check(input[31:0] expected, input string msg);
      if (y !== expected) begin
          $error("%s: expected %h, got %h", msg, expected, y);
          errors++;
      end
    endtask 

    initial begin
      
      fork
      begin
      //32-bit test
      s0 = 0; #10;
      d0 = 32'hAAAAAAAA; #10;
      d1 = 32'hFAAAAAAA; #10;
      check(d0, "sel = 0");
      
      s0 = 1; #10;
      check(d1, "sel = 1");

      d0 = 32'hFFFFFFFF; #10;
      check(d1, "unexpected input changed");
        
      d1 = 32'hFAFAFAFA; #10;
      check(d1, "making sure output follows");
      end 

      begin
      //1-bit test
      for(int i = 0; i < 8; i++)begin
        {b0, b1, s1} = i[2:0];
        expected = s1 ? b1 : b0;
        #10;
        
        if(z !== expected) begin
          $error("got: %b, expected %b", z, expected);
          errors++;
        end
      end

      end

      join

      if(errors == 0) begin
        $display("PASS");
      end else begin
        $display("FAIL");
      end

      $finish;
    end
    
      


    
endmodule
