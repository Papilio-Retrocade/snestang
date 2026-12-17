module smc_parser(
    input clk,
    input resetn,

    // Raw ROM bytes streamed from file offset 0 (no pre-extracted header).
    // header_finished is asserted immediately so all bytes go to SDRAM.
    // The SNES internal header is located in the stream and parsed in-place.
    input [7:0] rom_d,
    input rom_strb,

    // ROM meta-data output
    output reg [7:0] rom_type,
    output reg [23:0] rom_mask,
    output reg [23:0] ram_mask,
    output reg [3:0] rom_size,
    output reg [3:0] ram_size,

    output reg header_finished
);

// LoROM internal header title starts at file offset 0x7FC0; the first
// mapped field (map mode) is at 0x7FD5 = 0x7FC0+0x15.
// (HiROM is at 0x1FFC0 — add support later if needed.)
localparam [22:0] LOROM_HDR = 23'h7FC0;

// Stream byte counter (23-bit covers up to 8MB).
reg [22:0] byte_cnt;
// Position within the 64-byte header block (0..63).
reg [5:0]  hdr_cnt;
// True while we are inside the header block.
reg        in_header;

reg [7:0] mapper_header;
reg [7:0] company_header;
reg [7:0] rom_type_header;

always @(posedge clk) begin
    if (~resetn) begin
        byte_cnt        <= 0;
        hdr_cnt         <= 0;
        in_header       <= 0;
        // Assert header_finished immediately so every byte is written to SDRAM
        // starting at SDRAM address 0, matching the raw file layout.
        header_finished <= 1;
        // Safe LoROM 4MB defaults; overwritten once the header block is parsed.
        rom_type        <= 8'h00;
        rom_mask        <= 24'h3FFFFF;
        ram_mask        <= 24'h000000;
        rom_size        <= 4'd12;
        ram_size        <= 4'd0;
        mapper_header   <= 8'h00;
        company_header  <= 8'h00;
        rom_type_header <= 8'h00;
    end else if (rom_strb) begin

        // Arm header capture one byte before the header block begins so that
        // in_header is asserted by the time the first header byte arrives.
        if (byte_cnt == LOROM_HDR - 23'd1)
            in_header <= 1;

        if (in_header) begin
            case (hdr_cnt)
            6'h15: mapper_header   <= rom_d;
            6'h16: rom_type_header <= rom_d;
            6'h17: rom_size        <= rom_d[3:0];
            6'h18: ram_size        <= rom_d[3:0];
            6'h1A: company_header  <= rom_d;
            6'h3F: begin
                in_header <= 0;
                rom_mask  <= (24'd1024 << ((rom_size < 4'd7) ? 4'hC : rom_size)) - 1'd1;
                ram_mask  <= (ram_size != 0) ? (24'd1024 << ram_size) - 1'd1 : 24'd0;
            end
            default: ;
            endcase
            hdr_cnt <= (hdr_cnt == 6'h3F) ? 6'h0 : hdr_cnt + 6'h1;
        end

        byte_cnt <= byte_cnt + 23'd1;
    end

    // Derive rom_type after mapper_header has been captured (at hdr_cnt == 0x15).
    // Mirrors the original logic that ran at cnt == 6'h20.
    if (in_header && hdr_cnt == 6'h20) begin
        rom_type <= {6'b0, mapper_header[1:0]};
        //DSP3
        if (mapper_header == 8'h30 && rom_type_header == 8'd5 && company_header == 8'hB2)
            rom_type[7:4] <= 4'hA;
        //DSP1
        else if (((mapper_header == 8'h20 || mapper_header == 8'h21) && rom_type_header == 8'd3) ||
                 (mapper_header == 8'h30 && rom_type_header == 8'd5) ||
                 (mapper_header == 8'h31 && (rom_type_header == 8'd3 || rom_type_header == 8'd5)))
            rom_type[7] <= 1'b1;
        //DSP2
        else if (mapper_header == 8'h20 && rom_type_header == 8'd5)
            rom_type[7:4] <= 4'h9;
        //DSP4
        else if (mapper_header == 8'h30 && rom_type_header == 8'd3)
            rom_type[7:4] <= 4'hB;
        //OBC1
        else if (mapper_header == 8'h30 && rom_type_header == 8'h25)
            rom_type[7:4] <= 4'hC;
        //SDD1
        else if (mapper_header == 8'h32 && (rom_type_header == 8'h43 || rom_type_header == 8'h45))
            rom_type[7:4] <= 4'h5;
        //ST0XX
        else if (mapper_header == 8'h30 && rom_type_header == 8'hf6) begin
            rom_type[7:3] <= {4'h8, 1'b1};
            if (rom_size < 4'd10) rom_type[5] <= 1'b1;
        end
        //GSU
        else if (mapper_header == 8'h20 &&
                 (rom_type_header == 8'h13 || rom_type_header == 8'h14 ||
                  rom_type_header == 8'h15 || rom_type_header == 8'h1a)) begin
            rom_type[7:4] <= 4'h7;
            ram_mask <= (24'd1024 << 4'd6) - 1'd1;
        end
        //SA1
        else if (mapper_header == 8'h23 &&
                 (rom_type_header == 8'h32 || rom_type_header == 8'h34 || rom_type_header == 8'h35))
            rom_type[7:4] <= 4'h6;
        //SPC7110
        else if (mapper_header == 8'h3a && (rom_type_header == 8'hf5 || rom_type_header == 8'hf9)) begin
            rom_type[7:4] <= 4'hD;
            rom_type[3]   <= rom_type_header[3];
        end
        //CX4
        else if (mapper_header == 8'h20 && rom_type_header == 8'hf3)
            rom_type[7:4] <= 4'h4;
    end
end

endmodule
