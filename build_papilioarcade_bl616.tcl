# build_papilioarcade_bl616.tcl — Gowin build script for snestang on Papilio Retrocade
#                                  using iosys_bl616 (UART) instead of iosys_retrocade (SPI)
#
# Target: GW2A-LV18PG256C8/I7 (GW2A-18C, Tang Primer 20K core)
# IO System: ESP32-S3 UART at 2 Mbps via FPGA pins E14 (uart_rx) / C9 (uart_tx)
# SDRAM: IS42S16160J-7, 16-bit, 32MB, 3-channel
# Config: MCU_BL616, SDRAM_3CH, CHIP_DSPn, CONTROLLER_DS2 (defined in config_bl616.v)
#
# Usage:
#   gw_sh build_papilioarcade_bl616.tcl
#
# Output: impl/pnr/snestang_papilioarcade_bl616.fs

cd [file dirname [file normalize [info script]]]

set_device GW2A-LV18PG256C8/I7 -device_version C

# Board config: defines MCU_BL616, SDRAM_3CH, CHIP_DSPn, CONTROLLER_DS2, PLL_R
add_file -type verilog "src/papilioarcade/config_bl616.v"
add_file -type cst     "src/papilioarcade/snestang_bl616.cst"
add_file -type sdc     "src/snestang.sdc"

# PLLs — papilioarcade-specific (GW2A-18C rPLL)
add_file -type verilog "src/papilioarcade/gowin_pll_27.v"
add_file -type verilog "src/papilioarcade/gowin_pll_hdmi.v"
add_file -type verilog "src/papilioarcade/gowin_pll_snes.v"
add_file -type verilog "src/papilioarcade/sdram_cl2_3ch.v"

# BL616 UART IO system and support modules (replaces iosys_retrocade + SPI misc)
add_file -type verilog "src/iosys/iosys_bl616.v"
add_file -type verilog "src/iosys/textdisp.v"
add_file -type verilog "src/iosys/uart_fractional.v"
add_file -type verilog "src/iosys/uart_fixed.v"
add_file -type verilog "src/iosys/gowin_dpb_menu.v"
add_file -type verilog "src/iosys/crc16.v"

# 65C816 CPU
add_file -type verilog "src/65C816/ALU.v"
add_file -type verilog "src/65C816/AddSubBCD.v"
add_file -type verilog "src/65C816/AddrGen.v"
add_file -type verilog "src/65C816/BCDAdder.v"
add_file -type verilog "src/65C816/P65C816.v"
add_file -type verilog "src/65C816/adder4.v"
add_file -type verilog "src/65C816/bit_adder.v"
add_file -type verilog "src/65C816/common.sv"
add_file -type verilog "src/65C816/mcode.sv"

# DSP chip support
add_file -type verilog "src/chip/DSP/DSP_LHRomMap.v"
add_file -type verilog "src/chip/DSP/DSPn.v"
add_file -type verilog "src/chip/DSP/OBC1.v"
add_file -type verilog "src/chip/DSP/SRTC.v"
add_file -type verilog "src/chip/dsp/dsp_data_ram.v"

# Controllers
add_file -type verilog "src/controller_adapter.sv"
add_file -type verilog "src/controller_ds2.sv"
add_file -type verilog "src/controller_snes.v"
add_file -type verilog "src/dualshock_controller.v"

# SNES core
add_file -type verilog "src/CEGen.v"
add_file -type verilog "src/cpu.v"
add_file -type verilog "src/dsp.v"
add_file -type verilog "src/dual_clk_fifo.v"
add_file -type verilog "src/gowin_dpb_cgram.v"
add_file -type verilog "src/gowin_dpb_hoam.v"
add_file -type verilog "src/gowin_dpb_oam.v"
add_file -type verilog "src/main.v"
add_file -type verilog "src/ppu.v"
add_file -type verilog "src/ppucgram.v"
add_file -type verilog "src/ppuhoam.v"
add_file -type verilog "src/ppuoam.v"
add_file -type verilog "src/smc_parser.v"
add_file -type verilog "src/smp.v"
add_file -type verilog "src/snes.v"
add_file -type verilog "src/snes2hdmi_nano.v"
add_file -type verilog "src/snestang_top.v"
add_file -type verilog "src/swram.v"
add_file -type verilog "src/uart_tx_V2.v"

# SPC700 sound processor
add_file -type verilog "src/spc700/_spc700_package.v"
add_file -type verilog "src/spc700/addrgen.v"
add_file -type verilog "src/spc700/addsub.v"
add_file -type verilog "src/spc700/alu.v"
add_file -type verilog "src/spc700/bcdadj.v"
add_file -type verilog "src/spc700/mcode.v"
add_file -type verilog "src/spc700/muldiv.v"
add_file -type verilog "src/spc700/spc700.v"

# HDMI
add_file -type verilog "src/hdmi2/audio_clock_regeneration_packet.sv"
add_file -type verilog "src/hdmi2/audio_info_frame.sv"
add_file -type verilog "src/hdmi2/audio_sample_packet.sv"
add_file -type verilog "src/hdmi2/auxiliary_video_information_info_frame.sv"
add_file -type verilog "src/hdmi2/hdmi.sv"
add_file -type verilog "src/hdmi2/packet_assembler.sv"
add_file -type verilog "src/hdmi2/packet_picker.sv"
add_file -type verilog "src/hdmi2/serializer.sv"
add_file -type verilog "src/hdmi2/source_product_description_info_frame.sv"
add_file -type verilog "src/hdmi2/tmds_channel.sv"

set_option -synthesis_tool gowinsynthesis
set_option -top_module snestang_top
set_option -verilog_std sysv-2017
set_option -use_mspi_as_gpio 1
set_option -use_sspi_as_gpio 1
set_option -output_base_name snestang_papilioarcade_bl616

run all
