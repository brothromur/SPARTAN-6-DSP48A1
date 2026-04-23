module DSP48A1_tb();
    // Parameters not included as they're unchanged

    // Inputs
    reg [17:0] A, B, D;
    reg [47:0] C, PCIN;
    reg [7:0] OPMODE;
    reg [17:0] BCIN;
    // Control signals
    reg RSTA, RSTB, RSTC, RSTD, RSTM, RSTP, RSTCARRYIN, RSTOPMODE;
    reg CLK;
    reg CARRYIN;
    reg CEA, CEB, CEC, CED, CEM, CEP, CECARRYIN, CEOPMODE; 

    // Outputs 
    wire [17:0] BCOUT;
    wire [47:0] P, PCOUT;
    wire [35:0] M;
    wire CARRYOUT, CARRYOUTF;

    // Expected Outputs
    reg [17:0] BCOUT_ex;
    reg [47:0] P_ex, PCOUT_ex;
    reg [35:0] M_ex;
    reg CARRYOUT_ex, CARRYOUTF_ex;

    // Module instantization
    DSP48A1 DUT(
    .A(A), .B(B), .D(D),
    .C(C), .PCIN(PCIN),
    .OPMODE(OPMODE),
    .BCIN(BCIN),
    .RSTA(RSTA), .RSTB(RSTB), .RSTC(RSTC), .RSTD(RSTD),
    .RSTM(RSTM), .RSTP(RSTP), .RSTCARRYIN(RSTCARRYIN), .RSTOPMODE(RSTOPMODE),
    .CLK(CLK),
    .CARRYIN(CARRYIN),
    .CEA(CEA), .CEB(CEB), .CEC(CEC), .CED(CED),
    .CEM(CEM), .CEP(CEP), .CECARRYIN(CECARRYIN), .CEOPMODE(CEOPMODE),
    .BCOUT(BCOUT),
    .P(P), .PCOUT(PCOUT),
    .M(M),
    .CARRYOUT(CARRYOUT), .CARRYOUTF(CARRYOUTF));

    // Clock 
    initial begin
        CLK = 0;
        forever begin
            #1 CLK = ~CLK;
        end
    end

    // Task to print out the results, repeating the display statements 4 times would cause the testbench to be large
    // for nothing
    task display_results;
    input [27*8-1:0] path_name;
        begin
            $display("\n=== %s ===", path_name);
            $display("P      : got %h | exp %h", P,         P_ex);
            $display("PCOUT  : got %h | exp %h", PCOUT,      PCOUT_ex);
            $display("M      : got %h | exp %h", M,          M_ex);
            $display("BCOUT  : got %h | exp %h", BCOUT,      BCOUT_ex);
            $display("CARRYOUT  : got %b | exp %b", CARRYOUT,  CARRYOUT_ex);
            $display("CARRYOUTF : got %b | exp %b", CARRYOUTF, CARRYOUTF_ex);
            $display("=======================\n");
        end
    endtask

    // Testbench beginning 
    initial begin
        // Reset verification
        RSTA = 1; RSTB = 1; RSTC = 1; RSTD = 1; RSTM = 1; RSTP = 1; RSTCARRYIN = 1; RSTOPMODE = 1;
        A = $random; B = $random; C = $random; D = $random; OPMODE = $random;
        P_ex = 0; PCOUT_ex = 0; M_ex = 0; BCOUT_ex = 0; CARRYOUT_ex = 0; CARRYOUTF_ex = 0;
        @(negedge CLK);
        if(P !== P_ex || PCOUT !== PCOUT_ex || M !== M_ex || BCOUT !== BCOUT_ex || CARRYOUT !== CARRYOUT_ex || CARRYOUTF !== CARRYOUTF_ex)
            $error("FAILED: P=%h P_ex=%h | M=%h M_ex=%h | BCOUT=%h BCOUT_ex=%h | CARRYOUT=%b CARRYOUTF=%b", P, P_ex, M, M_ex, BCOUT, BCOUT_ex, CARRYOUT, CARRYOUTF);
        else
           display_results("RESET VERIFICATION RESULTS");

        // Setting resets to 0 and enabling clocks
        RSTA = 0; RSTB = 0; RSTC = 0; RSTD = 0; RSTM = 0; RSTP = 0; RSTCARRYIN = 0; RSTOPMODE = 0;
        CEA = 1; CEB = 1; CEC = 1; CED = 1; CEM = 1; CEP = 1; CECARRYIN = 1; CEOPMODE = 1; 

        // Path 1 Verification
        A = 18'd20; B = 18'd10; C = 48'd350; D = 18'd25; OPMODE = 8'b11011101;
        BCIN = $random; PCIN = $random; CARRYIN = $random;
        BCOUT_ex  = 'hf; M_ex = 'h12c; P_ex = 'h32; PCOUT_ex = P_ex; CARRYOUT_ex = 0; CARRYOUTF_ex = CARRYOUT_ex;
        repeat(4) @(negedge CLK);
        if(P !== P_ex ||PCOUT != PCOUT_ex || M !== M_ex || BCOUT !== BCOUT_ex || CARRYOUT !== CARRYOUT_ex || CARRYOUTF !== CARRYOUTF_ex)
            $error("FAILED: P=%h P_ex=%h | M=%h M_ex=%h | BCOUT=%h BCOUT_ex=%h | CARRYOUT=%b CARRYOUTF=%b", P, P_ex, M, M_ex, BCOUT, BCOUT_ex, CARRYOUT, CARRYOUTF);
        else
            display_results("PATH 1 VERIFICATION RESULTS"); 

        // Path 2 verification
        OPMODE = 8'b00010000;
        BCOUT_ex  = 'h23; M_ex = 'h2bc; P_ex = 0; PCOUT_ex = P_ex; CARRYOUT_ex = 0; CARRYOUTF_ex = CARRYOUT_ex; 
        BCIN = $random; PCIN = $random; CARRYIN = $random;
        repeat(3) @(negedge CLK);
        if(P !== P_ex ||PCOUT != PCOUT_ex || M !== M_ex || BCOUT !== BCOUT_ex || CARRYOUT !== CARRYOUT_ex || CARRYOUTF !== CARRYOUTF_ex)
            $error("FAILED: P=%h P_ex=%h | M=%h M_ex=%h | BCOUT=%h BCOUT_ex=%h | CARRYOUT=%b CARRYOUTF=%b", P, P_ex, M, M_ex, BCOUT, BCOUT_ex, CARRYOUT, CARRYOUTF);
        else
            display_results("PATH 2 VERIFICATION RESULTS");  

        // Path 3 verification
        OPMODE = 8'b00001010; 
        BCIN = $random; PCIN = $random; CARRYIN = $random;
        BCOUT_ex  = 'ha; M_ex = 'hc8; 
        repeat(3) @(negedge CLK);
        if(P !== P_ex ||PCOUT != PCOUT_ex || M !== M_ex || BCOUT !== BCOUT_ex || CARRYOUT !== CARRYOUT_ex || CARRYOUTF !== CARRYOUTF_ex)
            $error("FAILED: P=%h P_ex=%h | M=%h M_ex=%h | BCOUT=%h BCOUT_ex=%h | CARRYOUT=%b CARRYOUTF=%b", P, P_ex, M, M_ex, BCOUT, BCOUT_ex, CARRYOUT, CARRYOUTF);
        else
            display_results("PATH 3 VERIFICATION RESULTS"); 

        // Path 4 verification
        A = 18'd5; B = 18'd6; C = 48'd350; D = 18'd25; PCIN = 48'd3000; OPMODE = 8'b10100111; 
        BCIN = $random; CARRYIN = $random;
        BCOUT_ex  = 'h6; M_ex = 'h1e; P_ex = 'hfe6fffec0bb1; PCOUT_ex = P_ex; CARRYOUT_ex = 1; CARRYOUTF_ex = CARRYOUT_ex; 
        repeat(3) @(negedge CLK);
        if(P !== P_ex ||PCOUT != PCOUT_ex || M !== M_ex || BCOUT !== BCOUT_ex || CARRYOUT !== CARRYOUT_ex || CARRYOUTF !== CARRYOUTF_ex)
            $error("FAILED: P=%h P_ex=%h | M=%h M_ex=%h | BCOUT=%h BCOUT_ex=%h | CARRYOUT=%b CARRYOUTF=%b", P, P_ex, M, M_ex, BCOUT, BCOUT_ex, CARRYOUT, CARRYOUTF);
        else
            display_results("PATH 4 VERIFICATION RESULTS"); 
        $stop;
    end
endmodule 

