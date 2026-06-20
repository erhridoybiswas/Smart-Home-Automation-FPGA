# Basys3 Master XDC – example constraint file for the Smart Home Controller.
# Assumes:
#   clk      -> W5  (100 MHz onboard)
#   rst_n    -> V17 (btnC) – active low
#   Sensors & manual switches mapped to slide switches
#   Outputs mapped to LEDs

## Clock signal
set_property -dict {PACKAGE_PIN W5 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Reset (active low from button)
set_property -dict {PACKAGE_PIN V17 IOSTANDARD LVCMOS33} [get_ports rst_n]

## Sensor inputs (switches SW0-SW3)
set_property -dict {PACKAGE_PIN V16 IOSTANDARD LVCMOS33} [get_ports motion_sensor]   # SW0
set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports light_sensor]    # SW1
set_property -dict {PACKAGE_PIN E19 IOSTANDARD LVCMOS33} [get_ports temp_high]       # SW2
set_property -dict {PACKAGE_PIN U19 IOSTANDARD LVCMOS33} [get_ports door_open]       # SW3

## Manual override switches (SW4-SW7)
set_property -dict {PACKAGE_PIN V19 IOSTANDARD LVCMOS33} [get_ports manual_light]    # SW4
set_property -dict {PACKAGE_PIN T18 IOSTANDARD LVCMOS33} [get_ports manual_fan]      # SW5
set_property -dict {PACKAGE_PIN R17 IOSTANDARD LVCMOS33} [get_ports manual_ac]       # SW6
set_property -dict {PACKAGE_PIN R18 IOSTANDARD LVCMOS33} [get_ports manual_alarm]    # SW7

## Mode switches (SW8, SW9)
set_property -dict {PACKAGE_PIN U18 IOSTANDARD LVCMOS33} [get_ports security_mode]   # SW8
set_property -dict {PACKAGE_PIN T14 IOSTANDARD LVCMOS33} [get_ports energy_save_en]  # SW9

## Output LEDs
set_property -dict {PACKAGE_PIN U16 IOSTANDARD LVCMOS33} [get_ports light_ctrl]      # LED0
set_property -dict {PACKAGE_PIN E19 IOSTANDARD LVCMOS33} [get_ports fan_ctrl]        # LED1
set_property -dict {PACKAGE_PIN U19 IOSTANDARD LVCMOS33} [get_ports ac_ctrl]         # LED2
set_property -dict {PACKAGE_PIN V19 IOSTANDARD LVCMOS33} [get_ports alarm_ctrl]      # LED3
set_property -dict {PACKAGE_PIN T18 IOSTANDARD LVCMOS33} [get_ports energy_save_status] # LED4