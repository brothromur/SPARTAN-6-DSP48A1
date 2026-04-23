module FFTOMUX(din, dout, rst, clk, clk_en);
    parameter REG = 0;
    parameter RSTTYPE = "SYNC"; 
    parameter WIDTH = 18;

    input [WIDTH-1:0] din;
    input clk, clk_en, rst;
    output reg [WIDTH-1:0] dout; 

    reg [WIDTH-1:0] din_reg_sync, din_reg_async;
 
    // SYNCHRONOUS RESET
    always @(posedge clk) begin
        if(rst) begin
            din_reg_sync <= 0;
        end

        else if (clk_en) begin
            din_reg_sync <= din;
        end 
    end

    // ASYNCHRONOUS RESET
    always @(posedge clk or posedge rst) begin
        if(rst) begin
            din_reg_async <= 0;
        end

        else if (clk_en) begin
            din_reg_async <= din;
        end
    end 

    
    // MUX & RESET LOGIC
    always @(*) begin
        if(REG) begin
            case(RSTTYPE) 
                "SYNC": dout = din_reg_sync;
                "ASYNC": dout = din_reg_async;
                default: dout = 0; 
            endcase
        end
        else begin
            dout = din;
        end
    end
endmodule