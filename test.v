module DSP48A1_tb();

    // Parameters (using default values as specified)
    parameter A0REG = 0;
    parameter A1REG = 1;
    parameter B0REG = 0;
    parameter B1REG = 1;
    parameter CREG = 1;
    parameter DREG = 1;
    parameter MREG = 1;
    parameter PREG = 1;
    parameter CARRYINREG = 1;
    parameter CARRYOUTREG = 1;
    parameter OPMODEREG = 1;
    parameter CARRYINSEL = "OPMODE5";
    parameter B_INPUT = "DIRECT";
    parameter RSTTYPE = "SYNC";
    
    // Clock period
    parameter CLK_PERIOD = 10; // 100MHz
    
    // Testbench signals
    reg CLK;
    reg [17:0] A, B, D;
    reg [47:0] C;
    reg CARRYIN;
    reg [17:0] BCIN;
    reg [47:0] PCIN;
    reg [7:0] OPMODE;
    
    // Clock enables
    reg CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP;
    
    // Resets
    reg RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP;
    
    // Outputs
    wire [35:0] M;
    wire [47:0] P;
    wire CARRYOUT, CARRYOUTF;
    wire [17:0] BCOUT;
    wire [47:0] PCOUT;
    
    // Expected values for self-checking
    reg [35:0] expected_M;
    reg [47:0] expected_P;
    reg expected_CARRYOUT;
    reg [17:0] expected_BCOUT;
    reg [47:0] prev_P;
    reg prev_CARRYOUT;
    
    // Test case counter
    integer test_case = 0;
    
    // DUT instantiation
    DSP48A1 #(
        .A0REG(A0REG),
        .A1REG(A1REG),
        .B0REG(B0REG),
        .B1REG(B1REG),
        .CREG(CREG),
        .DREG(DREG),
        .MREG(MREG),
        .PREG(PREG),
        .CARRYINREG(CARRYINREG),
        .CARRYOUTREG(CARRYOUTREG),
        .OPMODEREG(OPMODEREG),
        .CARRYINSEL(CARRYINSEL),
        .B_INPUT(B_INPUT),
        .RSTTYPE(RSTTYPE)
    ) dut (
        .CLK(CLK),
        .A(A),
        .B(B),
        .C(C),
        .D(D),
        .CARRYIN(CARRYIN),
        .BCIN(BCIN),
        .PCIN(PCIN),
        .OPMODE(OPMODE),
        .CEA(CEA),
        .CEB(CEB),
        .CEC(CEC),
        .CECARRYIN(CECARRYIN),
        .CED(CED),
        .CEM(CEM),
        .CEOPMODE(CEOPMODE),
        .CEP(CEP),
        .RSTA(RSTA),
        .RSTB(RSTB),
        .RSTC(RSTC),
        .RSTCARRYIN(RSTCARRYIN),
        .RSTD(RSTD),
        .RSTM(RSTM),
        .RSTOPMODE(RSTOPMODE),
        .RSTP(RSTP),
        .M(M),
        .P(P),
        .CARRYOUT(CARRYOUT),
        .CARRYOUTF(CARRYOUTF),
        .BCOUT(BCOUT),
        .PCOUT(PCOUT)
    );
    
    // Clock generation
    initial begin
        CLK = 0;
        forever #(CLK_PERIOD/2) CLK = ~CLK;
    end
    
    // Function to display test results
    reg test_pass;
    
    // Main test sequence
    initial begin
        $display("Starting DSP48A1 Testbench");
        
        // Initialize all inputs
        A = 0; B = 0; C = 0; D = 0;
        CARRYIN = 0; BCIN = 0; PCIN = 0;
        OPMODE = 0;
        CEA = 0; CEB = 0; CEC = 0; CECARRYIN = 0;
        CED = 0; CEM = 0; CEOPMODE = 0; CEP = 0;
        RSTA = 0; RSTB = 0; RSTC = 0; RSTCARRYIN = 0;
        RSTD = 0; RSTM = 0; RSTOPMODE = 0; RSTP = 0;
        
        // Wait for a few clock cycles
        repeat(5) @(negedge CLK);
        
        // ========================================
        // 2.1 Verify Reset Operation
        // ========================================
        $display("\n=== Test Case 2.1: Reset Operation ===");
        test_case = 1;
        
        // Assert all reset signals
        RSTA = 1; RSTB = 1; RSTC = 1; RSTCARRYIN = 1;
        RSTD = 1; RSTM = 1; RSTOPMODE = 1; RSTP = 1;
        
        // Drive remaining inputs with arbitrary values
        A = $random; B = $random; C = $random; D = $random;
        CARRYIN = $random; BCIN = $random; PCIN = $random;
        OPMODE = $random;
        
        @(negedge CLK);
        
        // Check that all outputs are zero
        if (M !== 36'h0 || P !== 48'h0 || CARRYOUT !== 1'b0 || BCOUT !== 18'h0) begin
            $display("ERROR in Reset Test:");
            $display("  Expected: M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     36'h0, 48'h0, 1'b0, 18'h0);
            $display("  Actual:   M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 0;
        end else begin
            $display("PASS: Reset Test");
            $display("  M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 1;
        end
        
        // Deassert all resets and assert all clock enables
        RSTA = 0; RSTB = 0; RSTC = 0; RSTCARRYIN = 0;
        RSTD = 0; RSTM = 0; RSTOPMODE = 0; RSTP = 0;
        CEA = 1; CEB = 1; CEC = 1; CECARRYIN = 1;
        CED = 1; CEM = 1; CEOPMODE = 1; CEP = 1;
        
        // ========================================
        // 2.2 Verify DSP Path 1
        // ========================================
        $display("\n=== Test Case 2.2: DSP Path 1 ===");
        test_case = 2;
        
        // OPMODE = 8'b11011101 (pre-subtractor, multiplier through Mux X, C through Mux Z)
        OPMODE = 8'b11011101;
        A = 20; B = 10; C = 350; D = 25;
        BCIN = $random; PCIN = $random; CARRYIN = $random;
        
        // Wait for four negative clock edges
        repeat(4) @(negedge CLK);
        
        // Expected outputs: BCOUT = 'ha (B1_out=B=10), M = 'h12c, P = PCOUT = 'h32, CARRYOUT = 0
        if (M !== 36'h12c || P !== 48'h32 || CARRYOUT !== 1'b0 || BCOUT !== 18'ha) begin
            $display("ERROR in Path 1 Test:");
            $display("  Expected: M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     36'h12c, 48'h32, 1'b0, 18'ha);
            $display("  Actual:   M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 0;
        end else begin
            $display("PASS: Path 1 Test");
            $display("  M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 1;
        end
        
        // ========================================
        // 2.3 Verify DSP Path 2
        // ========================================
        $display("\n=== Test Case 2.3: DSP Path 2 ===");
        test_case = 3;
        
        // OPMODE = 8'b00010000 (pre-addition, zeros through Mux X and Z)
        OPMODE = 8'b00010000;
        A = 20; B = 10; C = 350; D = 25;
        BCIN = $random; PCIN = $random; CARRYIN = $random;
        
        // Wait for three negative edges
        repeat(3) @(negedge CLK);
        
        // Expected outputs: BCOUT = 'ha (B1_out=B=10), M = 'h2bc, P = PCOUT = 0, CARRYOUT = 0
        if (M !== 36'h2bc || P !== 48'h0 || CARRYOUT !== 1'b0 || BCOUT !== 18'ha) begin
            $display("ERROR in Path 2 Test:");
            $display("  Expected: M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     36'h2bc, 48'h0, 1'b0, 18'ha);
            $display("  Actual:   M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 0;
        end else begin
            $display("PASS: Path 2 Test");
            $display("  M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 1;
        end
        
        // ========================================
        // 2.4 Verify DSP Path 3
        // ========================================
        $display("\n=== Test Case 2.4: DSP Path 3 ===");
        test_case = 4;
        
        // Store previous P value for feedback test
        prev_P = P;
        prev_CARRYOUT = CARRYOUT;
        
        // OPMODE = 8'b00001010 (no pre-add/sub, P feedback through Mux X and Z)
        OPMODE = 8'b00001010;
        A = 20; B = 10; C = 350; D = 25;
        BCIN = $random; PCIN = $random; CARRYIN = $random;
        
        // Wait for three negative edges
        repeat(3) @(negedge CLK);
        
        // Expected outputs: BCOUT = 'ha, M = 'hc8, P = past value, CARRYOUT = past value
        if (M !== 36'hc8 || P !== prev_P || CARRYOUT !== prev_CARRYOUT || BCOUT !== 18'ha) begin
            $display("ERROR in Path 3 Test:");
            $display("  Expected: M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     36'hc8, prev_P, prev_CARRYOUT, 18'ha);
            $display("  Actual:   M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 0;
        end else begin
            $display("PASS: Path 3 Test");
            $display("  M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 1;
        end
        
        // ========================================
        // 2.5 Verify DSP Path 4
        // ========================================
        $display("\n=== Test Case 2.5: DSP Path 4 ===");
        test_case = 5;
        
        // OPMODE = 8'b10100111 (no pre-add/sub, D:A:B concatenated through Mux X, PCIN through Mux Z)
        OPMODE = 8'b10100111;
        A = 5; B = 6; C = 350; D = 25;
        PCIN = 3000;
        BCIN = $random; CARRYIN = $random;
        
        // Wait for three negative edges
        repeat(3) @(negedge CLK);
        
        // Expected outputs: BCOUT = 'h6, M = 'h1e, P = PCOUT = 'hfe6fffec0bb1, CARRYOUT = 1
        if (M !== 36'h1e || P !== 48'hfe6fffec0bb1 || CARRYOUT !== 1'b1 || BCOUT !== 18'h6) begin
            $display("ERROR in Path 4 Test:");
            $display("  Expected: M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     36'h1e, 48'hfe6fffec0bb1, 1'b1, 18'h6);
            $display("  Actual:   M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 0;
        end else begin
            $display("PASS: Path 4 Test");
            $display("  M=0x%h, P=0x%h, CARRYOUT=%b, BCOUT=0x%h", 
                     M, P, CARRYOUT, BCOUT);
            test_pass = 1;
        end
        
        // ========================================
        // End of Test
        // ========================================
        $display("\n=== DSP48A1 Testbench Complete ===");
        $display("All test cases executed. Check results above.");
        
        // Wait a few more cycles and finish
        repeat(10) @(negedge CLK);
        $finish;
    end
    
    // Monitor important signals
    initial begin
        $monitor("Time=%0t, OPMODE=%b, A=%d, B=%d, C=%d, D=%d, M=%h, P=%h, CARRYOUT=%b, BCOUT=%h", 
                 $time, OPMODE, A, B, C, D, M, P, CARRYOUT, BCOUT);
    end

endmodule