// config_bl616.v — Papilio Retrocade config for snestang + BL616 UART iosys
//
// Same as papilioarcade/config.v but with MCU_BL616 defined so that
// snestang_top.v uses iosys_bl616 (UART) instead of iosys_retrocade (SPI).
// IO is handled by ESP32-S3 over UART at 2 Mbps: GPIO43(TX)→E14, GPIO44(RX)←C9.

`define CONFIG_V
`define PLL_R
`define SDRAM_3CH
`define CHIP_DSPn
// `define CHIP_GSU
// `define CONTROLLER_SNES
`define CONTROLLER_DS2
`define MCU_BL616           // Selects iosys_bl616 (UART) in snestang_top.v

package configPackage;

localparam SDRAM_DATA_WIDTH = 16;
localparam SDRAM_ROW_WIDTH = 13;

endpackage
