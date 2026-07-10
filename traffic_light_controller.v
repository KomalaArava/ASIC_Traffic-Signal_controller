// =================================================================
// DESIGN UNIT: traffic_light_controller.v
// TYPE: RTL Hardware Description
// ENCODING: IEEE 1364-2001 Verilog Standard
// =================================================================
module traffic_light_controller (
    input wire clk,       // Hardware master clock signal
    input wire rst_n,     // Asynchronous active-low reset signal
    // Outputs representing Main Street and Side Street signal heads
    // Format: [2]=Green, [1]=Yellow, [0]=Red
    output reg [2:0] main_light, 
    output reg [2:0] side_light  
);
    // State Encoding Parameters (Binary Encoding for ASIC efficiency)
    parameter S0 = 2'b00; // Main: Green  | Side: Red
    parameter S1 = 2'b01; // Main: Yellow | Side: Red
    parameter S2 = 2'b10; // Main: Red    | Side: Green
    parameter S3 = 2'b11; // Main: Red    | Side: Yellow
    // State Storage Elements
    reg [1:0] current_state;
    reg [1:0] next_state;
    // Internal timing counter to calculate cycle duration
    reg [3:0] count;
    // ------------------------------------------------------------
    // BLOCK 1: Synchronous/Sequential State & Counter Update
    // Handles asynchronous system reset and sequential ticking.
    // ------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= S0;
            count         <= 4'd0;
        end else begin
            current_state <= next_state;
            // Clear counter on state transition; else increment
            if (current_state != next_state)
                count <= 4'd0;
            else
                count <= count + 1'b1;
        end
    end
    // ------------------------------------------------------------
    // BLOCK 2: Combinational Logic for Next-State Evaluation
    // Configures the duration matrix for each state.
    // ------------------------------------------------------------
    always @(*) begin
        case (current_state)
            S0: begin
                if (count == 4'd5) next_state = S1;
                 else               next_state = S0;
            end
            S1: begin
                if (count == 4'd2) next_state = S2;
                else               next_state = S1;
            end
            S2: begin
                if (count == 4'd4) next_state = S3;
                else               next_state = S2;
            end
            S3: begin
                if (count == 4'd2) next_state = S0;
                else               next_state = S3;
            end
            default: next_state = S0;
        endcase
    end
    // ------------------------------------------------------------
    // BLOCK 3: Combinational Logic for Output Driver Decode
    // Converts state vectors cleanly into physical light control lines.
    // ------------------------------------------------------------
    always @(*) begin
        case (current_state)
            S0: begin
                main_light = 3'b100; // Green
                side_light = 3'b001; // Red
            end
            S1: begin
                main_light = 3'b010; // Yellow
                side_light = 3'b001; // Red
            end
            S2: begin
                main_light = 3'b001; // Red
                side_light = 3'b100; // Green
            end
            S3: begin
                main_light = 3'b001; // Red
                side_light = 3'b010; // Yellow
            end
            default: begin
                main_light = 3'b001; // Fail-safe default
                side_light = 3'b001; 
            end
        endcase
    end
endmodule
