// Memory system (Lab 8): address decoder + data memory + LED interface + switch interface.
// The processor talks to everything through this module.
module addressDecoderTop (
    input         clk,
    input         rst,
    input  [31:0] address,
    input         readEnable,
    input         writeEnable,
    input  [31:0] writeData,
    input  [15:0] switches_in,
    input  [15:0] btns,

    output [31:0] readData,
    output [15:0] leds_out
);
    wire DataMemWrite, DataMemRead, LEDWrite, SwitchReadEnable;
    wire [31:0] dmem_data, switch_data, unused_read;

    AddressDecoder decoder (
        .address(address), .readEnable(readEnable), .writeEnable(writeEnable),
        .DataMemWrite(DataMemWrite), .DataMemRead(DataMemRead),
        .LEDWrite(LEDWrite), .SwitchReadEnable(SwitchReadEnable)
    );

    DataMemory dmem (
        .clk(clk), .MemWrite(DataMemWrite), .address(address),
        .write_data(writeData), .read_data(dmem_data)
    );

    // LED interface (module name "switches" is the Lab 5 name)
    switches led_interface (
        .clk(clk), .rst(rst), .writeData(writeData), .writeEnable(LEDWrite),
        .readEnable(1'b0), .memAddress(address[29:0]), .readData(unused_read), .leds(leds_out)
    );

    // Switch / button interface (module name "leds" is the Lab 5 name)
    leds switch_interface (
        .clk(clk), .rst(rst), .btns(btns), .writeData(writeData), .writeEnable(1'b0),
        .readEnable(SwitchReadEnable), .memAddress(address[29:0]),
        .switches(switches_in), .readData(switch_data)
    );

    assign readData = (DataMemRead) ? dmem_data : switch_data;   // switch_data is 0 unless a switch read
endmodule
