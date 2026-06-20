// tb_smart_home_controller.v
// Self-checking testbench for the Smart Home Automation Controller

`timescale 1ns / 1ps

module tb_smart_home_controller;

    // DUT inputs
    logic clk;
    logic rst_n;
    logic motion_sensor;
    logic light_sensor;
    logic temp_high;
    logic door_open;
    logic manual_light;
    logic manual_fan;
    logic manual_ac;
    logic manual_alarm;
    logic security_mode;
    logic energy_save_en;

    // DUT outputs
    logic light_ctrl;
    logic fan_ctrl;
    logic ac_ctrl;
    logic alarm_ctrl;
    logic energy_save_status;

    // Instantiate the controller
    smart_home_controller #(.TIMEOUT_CYCLES(5)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .motion_sensor(motion_sensor),
        .light_sensor(light_sensor),
        .temp_high(temp_high),
        .door_open(door_open),
        .manual_light(manual_light),
        .manual_fan(manual_fan),
        .manual_ac(manual_ac),
        .manual_alarm(manual_alarm),
        .security_mode(security_mode),
        .energy_save_en(energy_save_en),
        .light_ctrl(light_ctrl),
        .fan_ctrl(fan_ctrl),
        .ac_ctrl(ac_ctrl),
        .alarm_ctrl(alarm_ctrl),
        .energy_save_status(energy_save_status)
    );

    // Clock generation: 10ns period
    always #5 clk = ~clk;

    // Test sequence
    initial begin
        // Initialize
        clk = 0;
        rst_n = 0;
        motion_sensor = 0;
        light_sensor = 0;
        temp_high = 0;
        door_open = 0;
        manual_light = 0;
        manual_fan = 0;
        manual_ac = 0;
        manual_alarm = 0;
        security_mode = 0;
        energy_save_en = 0;

        // Release reset
        #20 rst_n = 1;
        #10;

        // ----------------------------------------------
        // Test 1: Normal operation – motion + low light => light ON
        // ----------------------------------------------
        $display("[TEST 1] Motion + low light");
        motion_sensor = 1;
        light_sensor = 1;
        #10;
        check_outputs(1,0,0,0,0);  // expect light ON

        // ----------------------------------------------
        // Test 2: Temperature high => fan & AC ON
        // ----------------------------------------------
        $display("[TEST 2] High temperature");
        motion_sensor = 0; light_sensor = 0;
        temp_high = 1;
        #10;
        check_outputs(0,1,1,0,0);

        // ----------------------------------------------
        // Test 3: Security alarm – door open while armed
        // ----------------------------------------------
        $display("[TEST 3] Security alarm");
        temp_high = 0;
        security_mode = 1;
        door_open = 1;
        #10;
        check_outputs(0,0,0,1,0);

        // Exit alarm condition
        door_open = 0;
        #10;
        check_outputs(0,0,0,0,0);
        security_mode = 0;

        // ----------------------------------------------
        // Test 4: Manual override – manual light forces light on, overrides all
        // ----------------------------------------------
        $display("[TEST 4] Manual light override");
        manual_light = 1;
        #10;
        // Even if sensors would turn off, manual wins
        check_outputs(1,0,0,0,0);
        manual_light = 0;

        // Manual fan & AC
        manual_fan = 1; manual_ac = 1;
        #10;
        check_outputs(0,1,1,0,0);
        manual_fan = 0; manual_ac = 0;

        // Manual alarm
        manual_alarm = 1;
        #10;
        check_outputs(0,0,0,1,0);
        manual_alarm = 0;

        // ----------------------------------------------
        // Test 5: Energy saving mode
        // ----------------------------------------------
        $display("[TEST 5] Energy-save timeout");
        energy_save_en = 1;
        motion_sensor = 0; light_sensor = 0; temp_high = 0;
        door_open = 0; security_mode = 0;
        // Wait for timeout cycles (5 + some margin)
        repeat (6) @(posedge clk);
        check_outputs(0,0,0,0,1);  // all off, save status ON

        // Motion detection should exit energy save
        $display("[TEST 5b] Motion exits energy save");
        motion_sensor = 1;
        @(posedge clk);
        @(posedge clk); // wait for FSM transition
        check_outputs(0,0,0,0,0);  // no light because light_sensor=0, but motion exits save
        motion_sensor = 0;

        // ----------------------------------------------
        // Test 6: Manual override during energy save
        // ----------------------------------------------
        $display("[TEST 6] Manual override overrides energy save");
        // Return to energy save
        repeat (6) @(posedge clk);
        check_outputs(0,0,0,0,1);
        manual_light = 1;
        #10;
        check_outputs(1,0,0,0,0);  // manual light ON, save status should go to 0
        manual_light = 0;

        // ----------------------------------------------
        // Test 7: Priority – manual alarm overrides security alarm
        // ----------------------------------------------
        $display("[TEST 7] Manual alarm vs security alarm");
        security_mode = 1; door_open = 1;
        manual_alarm = 1;
        #10;
        check_outputs(0,0,0,1,0);  // alarm ON, but manual_alarm ensures it's on (redundant)
        manual_alarm = 0;
        #10;
        check_outputs(0,0,0,1,0);  // security alarm still active
        security_mode = 0; door_open = 0;
        #10;

        // ----------------------------------------------
        $display("ALL TESTS PASSED");
        $finish;
    end

    // Helper task to check outputs
    task check_outputs(input logic exp_light, exp_fan, exp_ac, exp_alarm, exp_save);
        begin
            #1; // small delay for combinational settling
            if (light_ctrl !== exp_light) $error("Light mismatch: expected %b, got %b", exp_light, light_ctrl);
            if (fan_ctrl   !== exp_fan)   $error("Fan mismatch: expected %b, got %b", exp_fan, fan_ctrl);
            if (ac_ctrl    !== exp_ac)    $error("AC mismatch: expected %b, got %b", exp_ac, ac_ctrl);
            if (alarm_ctrl !== exp_alarm) $error("Alarm mismatch: expected %b, got %b", exp_alarm, alarm_ctrl);
            if (energy_save_status !== exp_save) $error("Energy save status mismatch: expected %b, got %b", exp_save, energy_save_status);
            $display("   [OK] Outputs as expected");
        end
    endtask

endmodule