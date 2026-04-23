module DSP48A1 #(
    parameter A0REG = 0,
    parameter A1REG = 1,
    parameter B0REG = 0,
    parameter B1REG = 1,
    parameter CREG = 1,   
    parameter DREG = 1,    
    parameter MREG = 1,       
    parameter PREG = 1,       
    parameter OPMODEREG = 1,       
    parameter CARRYINREG = 1,       
    parameter CARRYOUTREG = 1,      
    parameter CARRYINSEL = "OPMODE5",      
    parameter B_INPUT = "DIRECT",
    parameter RSTTYPE = "SYNC"
) (
    // Inputs declaration 
    input [17:0] A, B, D,   
    input [47:0] C, PCIN,
    input [7:0] OPMODE,
    input [17:0] BCIN,
    // Control signals
    input RSTA, RSTB, RSTC, RSTD, RSTM, RSTP, RSTCARRYIN, RSTOPMODE,
    input CLK,
    input CARRYIN,
    input CEA, CEB, CEC, CED, CEM, CEP, CECARRYIN, CEOPMODE,

    // Outputs declaration
    output [17:0] BCOUT,
    output [47:0] P, PCOUT,
    output [35:0] M,
    output CARRYOUT, CARRYOUTF 
);
    wire [17:0] A0_OUT, A1_OUT, B0_IN, B0_OUT, B1_IN, B1_OUT, D_OUT;
    wire [47:0] C_OUT;
    wire [7:0] OPMODE_OUT; 
    wire [17:0] PRE_ADD_SUB_OUT; 
    wire [35:0] MULTIPLIER_OUT; 
    wire [47:0] Z_MUX, X_MUX, P_INTERNAL;
    wire CYI_IN, CIN; 
    wire [47:0] POST_ADD_SUB_OUT; 

    //D REG
    FFTOMUX #(.REG(DREG), .RSTTYPE(RSTTYPE), .WIDTH(18)) DFF(.din(D), .clk(CLK), .clk_en(CED), .rst(RSTD), .dout(D_OUT));

    //B REG with its select
    assign B0_IN = (B_INPUT == "DIRECT") ? B :
                  (B_INPUT == "CASCADE") ? BCIN : 0; 
    FFTOMUX #(.REG(B0REG), .RSTTYPE(RSTTYPE), .WIDTH(18)) B0FF(.din(B0_IN), .clk(CLK), .clk_en(CEB), .rst(RSTB), .dout(B0_OUT)); 

    // A1 REG
    FFTOMUX #(.REG(A0REG), .RSTTYPE(RSTTYPE), .WIDTH(18)) A0FF(.din(A), .clk(CLK), .clk_en(CEA), .rst(RSTA), .dout(A0_OUT)); 

    //C REG
    FFTOMUX #(.REG(CREG), .RSTTYPE(RSTTYPE), .WIDTH(48)) CFF(.din(C), .clk(CLK), .clk_en(CEC), .rst(RSTC), .dout(C_OUT)); 

    // OPMODE REG
    FFTOMUX #(.REG(OPMODEREG), .RSTTYPE(RSTTYPE), .WIDTH(8)) OPMODEFF(.din(OPMODE), .clk(CLK), .clk_en(CEOPMODE), .rst(RSTOPMODE), .dout(OPMODE_OUT)); 

    // Pre-Adder/Subtractor
    assign PRE_ADD_SUB_OUT = (OPMODE_OUT[6]) ? D_OUT - B0_OUT : D_OUT + B0_OUT; 

    // B1 REG and its preceeding MUX, and assignment of BCOUT
    assign B1_IN = (OPMODE_OUT[4]) ? PRE_ADD_SUB_OUT : B0_OUT;
    FFTOMUX #(.REG(B1REG), .RSTTYPE(RSTTYPE), .WIDTH(18)) B1FF(.din(B1_IN), .clk(CLK), .clk_en(CEB), .rst(RSTB), .dout(B1_OUT)); 
    assign BCOUT = B1_OUT;

    // A1 REG
    FFTOMUX #(.REG(A1REG), .RSTTYPE(RSTTYPE), .WIDTH(18)) A1FF(.din(A0_OUT), .clk(CLK), .clk_en(CEA), .rst(RSTA), .dout(A1_OUT)); 

    // Multiplier and its register
    assign MULTIPLIER_OUT = B1_OUT * A1_OUT;
    FFTOMUX #(.REG(MREG), .RSTTYPE(RSTTYPE), .WIDTH(36)) MFF(.din(MULTIPLIER_OUT), .clk(CLK), .clk_en(CEM), .rst(RSTM), .dout(M));

    //X MUX 
    assign X_MUX = (OPMODE_OUT[1:0] == 2'b00) ? 0 : 
                   (OPMODE_OUT[1:0] == 2'b01) ? {{12{M[35]}}, M} :
                   (OPMODE_OUT[1:0] == 2'b10) ? P_INTERNAL : {D_OUT[11:0], A1_OUT[17:0], B1_IN[17:0]};  

    // Z MUX
    assign Z_MUX = (OPMODE_OUT[3:2] == 2'b00) ? 0 : 
                   (OPMODE_OUT[3:2] == 2'b01) ? PCIN :
                   (OPMODE_OUT[3:2] == 2'b10) ? P_INTERNAL : C_OUT;

    // CYI REG
    assign CYI_IN = (CARRYINSEL == "OPMODE5") ? OPMODE_OUT[5] : 
                    (CARRYINSEL == "CARRYIN") ? CARRYIN : 0;
    FFTOMUX #(.REG(CARRYINREG), .RSTTYPE(RSTTYPE), .WIDTH(1)) CYI(.din(CYI_IN), .clk(CLK), .clk_en(CECARRYIN), .rst(RSTCARRYIN), .dout(CIN)); 

    // Post-Adder/Subtractor
    assign POST_ADD_SUB_OUT = (OPMODE_OUT[7]) ? (Z_MUX-(X_MUX + CIN)) : (X_MUX + Z_MUX + CIN); 

    //CYO REG
    FFTOMUX #(.REG(CARRYOUTREG), .RSTTYPE(RSTTYPE), .WIDTH(1)) CYO(.din(POST_ADD_SUB_OUT[47]), .clk(CLK), .clk_en(CECARRYIN), .rst(RSTCARRYIN), .dout(CARRYOUT)); 
    assign CARRYOUTF = CARRYOUT;

    //P REG and assignment of PCOUT
    FFTOMUX #(.REG(PREG), .RSTTYPE(RSTTYPE), .WIDTH(48)) PFF(.din(POST_ADD_SUB_OUT), .clk(CLK), .clk_en(CEP), .rst(RSTP), .dout(P_INTERNAL)); 
    assign P = P_INTERNAL;
    assign PCOUT = P;

endmodule