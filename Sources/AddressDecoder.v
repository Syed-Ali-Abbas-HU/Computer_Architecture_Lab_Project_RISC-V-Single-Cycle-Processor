// Address decoder (Lab 8). Only address[9:8] is used:
//   address 0   - 511 (address[9] = 0)       : data memory
//   address 512 - 767 (address[9:8] = 10)    : LEDs      (write only)
//   address 768 - 1023 (address[9:8] = 11)   : switches  (read only)
module AddressDecoder (
    input  [31:0] address,
    input         readEnable,
    input         writeEnable,
    output        DataMemWrite,
    output        DataMemRead,
    output        LEDWrite,
    output        SwitchReadEnable
);
    wire DataMemSelect = (address[9] == 1'b0);
    wire LEDSelect     = (address[9:8] == 2'b10);
    wire SwitchSelect  = (address[9:8] == 2'b11);

    assign DataMemWrite     = writeEnable & DataMemSelect;
    assign DataMemRead      = readEnable  & DataMemSelect;
    assign LEDWrite         = writeEnable & LEDSelect;
    assign SwitchReadEnable = readEnable  & SwitchSelect;
endmodule
