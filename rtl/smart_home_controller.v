// smart_home_controller.v
// Smart Home Automation Controller with FSM, priority logic, and energy-save timer.
// Designed for FPGA implementation and simulation.

module smart_home_controller (
    input  logic clk,
    input  logic rst_n,            // Active low reset

    // Sensor inputs (1 = active)
    input  logic motion_sensor,
    input  logic light_sensor,     // 1 = low light
    input  logic temp_high,
    input  logic door_open,

    // Manual override inputs (1 = force ON)
    input  logic manual_light,
    input  logic manual_fan,
    input  logic manual_ac,
    input  logic manual_alarm,

    // Mode controls
    input  logic security_mode,
    input  logic energy_save_en,

    // Appliance control outputs
    output logic light_ctrl,
    output logic fan_ctrl,
    output logic ac_ctrl,
    output logic alarm_ctrl,

    // Status indicator
    output logic energy_save_status
);

    // FSM state encoding
    typedef enum logic [1:0] {
        NORMAL   = 2'b00,
        ALARM    = 2'b01,
        SAVE     = 2'b10
    } state_t;

    state_t current_state, next_state;

    // Energy-save timer parameters
    parameter int TIMEOUT_CYCLES = 5;  // 5 clock cycles of no motion before entering SAVE
    logic [$clog2(TIMEOUT_CYCLES+1)-1:0] no_motion_counter;
    logic timeout_flag;  // High when timer expired

    // -------------------------------
    // Sequential block: State register and counter
    // -------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= NORMAL;
            no_motion_counter <= '0;
        end else begin
            current_state <= next_state;

            // No-motion timer
            if (!motion_sensor && energy_save_en && current_state == NORMAL) begin
                if (no_motion_counter < TIMEOUT_CYCLES)
                    no_motion_counter <= no_motion_counter + 1;
            end else begin
                no_motion_counter <= '0;
            end
        end
    end

    // -------------------------------
    // Timeout flag generation (combinational)
    // -------------------------------
    assign timeout_flag = (no_motion_counter >= TIMEOUT_CYCLES);

    // -------------------------------
    // FSM next state logic
    // -------------------------------
    always_comb begin
        next_state = current_state;
        case (current_state)
            NORMAL: begin
                if (security_mode && door_open)
                    next_state = ALARM;
                else if (energy_save_en && timeout_flag)
                    next_state = SAVE;
                else
                    next_state = NORMAL;
            end
            ALARM: begin
                // Return to normal when door closed or security mode off
                if (!door_open || !security_mode)
                    next_state = NORMAL;
            end
            SAVE: begin
                // Exit energy save if motion detected, energy save disabled, or manual override active
                if (motion_sensor || !energy_save_en || manual_light || manual_fan || manual_ac || manual_alarm)
                    next_state = NORMAL;
            end
            default: next_state = NORMAL;
        endcase
    end

    // -------------------------------
    // Output logic with priority
    // -------------------------------
    // Internal signals for automation
    logic auto_light, auto_fan, auto_ac, auto_alarm;

    // Automation rules (sensor-based, only applicable in NORMAL state)
    assign auto_light = (current_state == NORMAL) ? (motion_sensor && light_sensor) : 1'b0;
    assign auto_fan   = (current_state == NORMAL) ? temp_high : 1'b0;
    assign auto_ac    = (current_state == NORMAL) ? temp_high : 1'b0;
    assign auto_alarm = (current_state == ALARM) ? 1'b1 : 1'b0;

    // Priority multiplexer: manual override > alarm (from FSM) > automation > energy save (all off)
    always_comb begin
        // Light
        if (manual_light)
            light_ctrl = 1'b1;
        else if (current_state == SAVE)
            light_ctrl = 1'b0;
        else
            light_ctrl = auto_light;

        // Fan
        if (manual_fan)
            fan_ctrl = 1'b1;
        else if (current_state == SAVE)
            fan_ctrl = 1'b0;
        else
            fan_ctrl = auto_fan;

        // AC
        if (manual_ac)
            ac_ctrl = 1'b1;
        else if (current_state == SAVE)
            ac_ctrl = 1'b0;
        else
            ac_ctrl = auto_ac;

        // Alarm: manual_alarm has ultimate priority, even over FSM alarm
        if (manual_alarm)
            alarm_ctrl = 1'b1;
        else if (current_state == SAVE)
            alarm_ctrl = 1'b0;
        else
            alarm_ctrl = auto_alarm;
    end

    // Energy save status LED
    assign energy_save_status = (current_state == SAVE);

endmodule