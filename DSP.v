module DSP48A1 #(
    // Parameters with default values
    parameter A0REG = 0,
    parameter A1REG = 1,
    parameter B0REG = 0,
    parameter B1REG = 1,
    parameter CREG = 1,
    parameter DREG = 1,
    parameter MREG = 1,
    parameter PREG = 1,
    parameter CARRYINREG = 1,
    parameter CARRYOUTREG = 1,
    parameter OPMODEREG = 1,
    parameter CARRYINSEL = "OPMODE5",
    parameter B_INPUT = "DIRECT",
    parameter RSTTYPE = "SYNC"
) (
    // Clock and Control
    input CLK,
    
    // Data Inputs
    input [17:0] A,
    input [17:0] B,
    input [47:0] C,
    input [17:0] D,
    input CARRYIN,
    
    // Cascade Inputs
    input [17:0] BCIN,
    input [47:0] PCIN,
    
    // Control Input
    input [7:0] OPMODE,
    
    // Clock Enables
    input CEA,
    input CEB,
    input CEC,
    input CECARRYIN,
    input CED,
    input CEM,
    input CEOPMODE,
    input CEP,
    
    // Resets
    input RSTA,
    input RSTB,
    input RSTC,
    input RSTCARRYIN,
    input RSTD,
    input RSTM,
    input RSTOPMODE,
    input RSTP,
    
    // Data Outputs
    output [35:0] M,
    output [47:0] P,
    output CARRYOUT,
    output CARRYOUTF,
    
    // Cascade Outputs
    output [17:0] BCOUT,
    output [47:0] PCOUT
);

    // Internal signals
    reg [17:0] A0_reg, A1_reg;
    reg [17:0] B0_reg, B1_reg;
    reg [47:0] C_reg;
    reg [17:0] D_reg;
    reg [7:0] OPMODE_reg;
    reg CARRYIN_reg;
    reg [35:0] M_reg;
    reg [47:0] P_reg;
    reg CARRYOUT_reg;
    
    wire [17:0] A0_out, A1_out;
    wire [17:0] B0_out, B1_out;
    wire [47:0] C_out;
    wire [17:0] D_out;
    wire [7:0] OPMODE_out;
    wire CARRYIN_out;
    wire [35:0] M_out;
    wire [47:0] P_out;
    wire CARRYOUT_out;
    
    // Pre-adder/subtractor signals
    wire [17:0] B_selected;
    wire [17:0] pre_add_sub_out;
    wire pre_subtract;
    
    // Multiplier signals
    wire [35:0] mult_out;
    
    // Post-adder/subtractor signals
    wire [47:0] X_mux_out, Z_mux_out;
    wire [47:0] post_add_sub_out;
    wire post_subtract;
    wire carry_out_internal;
    
    // Concatenated D:A:B
    wire [47:0] DAB_concat;
    
    // A0 Register Logic
    generate
        if (A0REG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTA) begin
                    if (RSTA)
                        A0_reg <= 18'b0;
                    else if (CEA)
                        A0_reg <= A;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTA)
                        A0_reg <= 18'b0;
                    else if (CEA)
                        A0_reg <= A;
                end
            end
            assign A0_out = A0_reg;
        end else begin
            assign A0_out = A;
        end
    endgenerate
    
    // A1 Register Logic
    generate
        if (A1REG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTA) begin
                    if (RSTA)
                        A1_reg <= 18'b0;
                    else if (CEA)
                        A1_reg <= A0_out;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTA)
                        A1_reg <= 18'b0;
                    else if (CEA)
                        A1_reg <= A0_out;
                end
            end
            assign A1_out = A1_reg;
        end else begin
            assign A1_out = A0_out;
        end
    endgenerate
    
    // B Input Selection
    assign B_selected = (B_INPUT == "DIRECT") ? B : 
                       (B_INPUT == "CASCADE") ? BCIN : 18'b0;
    
    // B0 Register Logic
    generate
        if (B0REG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTB) begin
                    if (RSTB)
                        B0_reg <= 18'b0;
                    else if (CEB)
                        B0_reg <= B_selected;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTB)
                        B0_reg <= 18'b0;
                    else if (CEB)
                        B0_reg <= B_selected;
                end
            end
            assign B0_out = B0_reg;
        end else begin
            assign B0_out = B_selected;
        end
    endgenerate
    
    // B1 Register Logic
    generate
        if (B1REG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTB) begin
                    if (RSTB)
                        B1_reg <= 18'b0;
                    else if (CEB)
                        B1_reg <= B0_out;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTB)
                        B1_reg <= 18'b0;
                    else if (CEB)
                        B1_reg <= B0_out;
                end
            end
            assign B1_out = B1_reg;
        end else begin
            assign B1_out = B0_out;
        end
    endgenerate
    
    // C Register Logic
    generate
        if (CREG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTC) begin
                    if (RSTC)
                        C_reg <= 48'b0;
                    else if (CEC)
                        C_reg <= C;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTC)
                        C_reg <= 48'b0;
                    else if (CEC)
                        C_reg <= C;
                end
            end
            assign C_out = C_reg;
        end else begin
            assign C_out = C;
        end
    endgenerate
    
    // D Register Logic
    generate
        if (DREG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTD) begin
                    if (RSTD)
                        D_reg <= 18'b0;
                    else if (CED)
                        D_reg <= D;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTD)
                        D_reg <= 18'b0;
                    else if (CED)
                        D_reg <= D;
                end
            end
            assign D_out = D_reg;
        end else begin
            assign D_out = D;
        end
    endgenerate
    
    // OPMODE Register Logic
    generate
        if (OPMODEREG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTOPMODE) begin
                    if (RSTOPMODE)
                        OPMODE_reg <= 8'b0;
                    else if (CEOPMODE)
                        OPMODE_reg <= OPMODE;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTOPMODE)
                        OPMODE_reg <= 8'b0;
                    else if (CEOPMODE)
                        OPMODE_reg <= OPMODE;
                end
            end
            assign OPMODE_out = OPMODE_reg;
        end else begin
            assign OPMODE_out = OPMODE;
        end
    endgenerate
    
    // CARRYIN Register Logic
    generate
        if (CARRYINREG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTCARRYIN) begin
                    if (RSTCARRYIN)
                        CARRYIN_reg <= 1'b0;
                    else if (CECARRYIN)
                        CARRYIN_reg <= (CARRYINSEL == "CARRYIN") ? CARRYIN : 
                                       (CARRYINSEL == "OPMODE5") ? OPMODE_out[5] : 1'b0;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTCARRYIN)
                        CARRYIN_reg <= 1'b0;
                    else if (CECARRYIN)
                        CARRYIN_reg <= (CARRYINSEL == "CARRYIN") ? CARRYIN : 
                                       (CARRYINSEL == "OPMODE5") ? OPMODE_out[5] : 1'b0;
                end
            end
            assign CARRYIN_out = CARRYIN_reg;
        end else begin
            assign CARRYIN_out = (CARRYINSEL == "CARRYIN") ? CARRYIN : 
                                (CARRYINSEL == "OPMODE5") ? OPMODE_out[5] : 1'b0;
        end
    endgenerate
    
    // Pre-adder/subtractor
    assign pre_subtract = OPMODE_out[6];
    assign pre_add_sub_out = pre_subtract ? (D_out - B1_out) : (D_out + B1_out);
    
    // Multiplier
    assign mult_out = A1_out * (OPMODE_out[4] ? pre_add_sub_out : B1_out);
    
    // M Register Logic
    generate
        if (MREG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTM) begin
                    if (RSTM)
                        M_reg <= 36'b0;
                    else if (CEM)
                        M_reg <= mult_out;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTM)
                        M_reg <= 36'b0;
                    else if (CEM)
                        M_reg <= mult_out;
                end
            end
            assign M_out = M_reg;
        end else begin
            assign M_out = mult_out;
        end
    endgenerate
    
    // D:A:B Concatenation
    assign DAB_concat = {D_out[11:0], A1_out, B1_out};
    
    // X Multiplexer
    assign X_mux_out = (OPMODE_out[1:0] == 2'b00) ? 48'b0 :
                       (OPMODE_out[1:0] == 2'b01) ? {{12{M_out[35]}}, M_out} :
                       (OPMODE_out[1:0] == 2'b10) ? P_out :
                       (OPMODE_out[1:0] == 2'b11) ? DAB_concat : 48'b0;
    
    // Z Multiplexer
    assign Z_mux_out = (OPMODE_out[3:2] == 2'b00) ? 48'b0 :
                       (OPMODE_out[3:2] == 2'b01) ? PCIN :
                       (OPMODE_out[3:2] == 2'b10) ? P_out :
                       (OPMODE_out[3:2] == 2'b11) ? C_out : 48'b0;
    
    // Post-adder/subtractor
    assign post_subtract = OPMODE_out[7];
    assign {carry_out_internal, post_add_sub_out} = post_subtract ? 
                                                   (Z_mux_out - (X_mux_out + CARRYIN_out)) :
                                                   (Z_mux_out + X_mux_out + CARRYIN_out);
    
    // P Register Logic
    generate
        if (PREG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTP) begin
                    if (RSTP)
                        P_reg <= 48'b0;
                    else if (CEP)
                        P_reg <= post_add_sub_out;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTP)
                        P_reg <= 48'b0;
                    else if (CEP)
                        P_reg <= post_add_sub_out;
                end
            end
            assign P_out = P_reg;
        end else begin
            assign P_out = post_add_sub_out;
        end
    endgenerate
    
    // CARRYOUT Register Logic
    generate
        if (CARRYOUTREG == 1) begin
            if (RSTTYPE == "ASYNC") begin
                always @(posedge CLK or posedge RSTCARRYIN) begin
                    if (RSTCARRYIN)
                        CARRYOUT_reg <= 1'b0;
                    else if (CECARRYIN)
                        CARRYOUT_reg <= carry_out_internal;
                end
            end else begin
                always @(posedge CLK) begin
                    if (RSTCARRYIN)
                        CARRYOUT_reg <= 1'b0;
                    else if (CECARRYIN)
                        CARRYOUT_reg <= carry_out_internal;
                end
            end
            assign CARRYOUT_out = CARRYOUT_reg;
        end else begin
            assign CARRYOUT_out = carry_out_internal;
        end
    endgenerate
    
    // Output assignments
    assign M = M_out;
    assign P = P_out;
    assign PCOUT = P_out;
    assign CARRYOUT = CARRYOUT_out;
    assign CARRYOUTF = CARRYOUT_out;
    assign BCOUT = B1_out;

endmodule