// =================================================================
// VERIFICATION UNIT: tb_traffic_light_controller.v
// TYPE: Behavioral Testbench Environment
// =================================================================
`timescale 1ns/1ps
module tb_traffic_light_controller;
    // Registers to generate driver inputs
    reg clk;
    reg rst_n;
    // Wires to capture design-under-test outputs
    wire [2:0] main_light;
    wire [2:0] side_light;
    // Unit Under Test (UUT) Instantiation via Port Mapping
    traffic_light_controller uut (
        .clk(clk),
        .rst_n(rst_n),
        .main_light(main_light),
        .side_light(side_light)
    );
    // Clock Generator Loop: 10ns Clock Period (5ns High, 5ns Low)
    always begin
        #5 clk = ~clk;
    end
    // Stimulus Pattern Block
    initial begin
        // Initialize lines
        clk = 0;
        rst_n = 0; // Engage active-low reset asset
        // Hold reset active for 20ns to verify initialization states
        #20 rst_n = 1; // Release reset
        // Execute simulation for 200ns to trace full FSM cycle execution
        #200;
        $display("[VERIFICATION] Simulation timeline completed successfully.");
        $finish;
    end
    // Console Logging Block
    initial begin
        $monitor("Time=%0dns | Reset=%b | Main Light(G-Y-R)=%b | Side Light(G-Y-R)=%b", 
                 $time, rst_n, main_light, side_light);
    end
    // Value Change Dump (VCD) Generation for Waveform Interaction
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_traffic_light_controller);
    end
endmodule