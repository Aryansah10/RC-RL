
`timescale 1ns / 1ps
// Simple streaming pipeline wrapper connecting all 4 cores.
// This module does NOT include UART or BRAM controllers.
// You can hook "in_data / in_valid" to a BRAM reader that scans a 128x128 RGB image,
// and hook "out_data / out_valid" to a BRAM writer / UART TX.
module image_pipeline_top (
    input  wire         clk,
    input  wire         rst_n,

    // Input stream: 128x128 RGB888 pixels (from BRAM0 reader)
    input  wire [23:0]  in_data,
    input  wire         in_valid,

    // Output stream: 64x64 blurred grayscale pixels (to UART / BRAM)
    output wire [7:0]   out_data,
    output wire         out_valid
);
    // Stage 1: resizer (RGB in -> RGB out)
    wire [23:0] res_data_out;
    wire        res_valid, res_write, res_inc;
    wire        res_frame_done;

    resizer_core u_resizer (
        .clk1       (clk),
        .rst_n      (rst_n),
        .data       (in_data),
        .read       (in_valid),
        .data_out   (res_data_out),
        .valid      (res_valid),
        .write      (res_write),
        .inc_endptr2(res_inc),
        .frame_done (res_frame_done)
    );

    // Stage 2: grayscale (RGB -> 8-bit)
    wire [7:0] gray_data_out;
    wire       gray_valid, gray_write, gray_inc;

    grayscale_core u_gray (
        .clk1       (clk),
        .rst_n      (rst_n),
        .data       (res_data_out),
        .read       (res_valid),
        .data_out   (gray_data_out),
        .valid      (gray_valid),
        .write      (gray_write),
        .inc_endptr2(gray_inc)
    );

    // Stage 3: Sobel
    wire [7:0] sobel_data_out;
    wire       sobel_valid, sobel_write, sobel_inc;

    sobel_core u_sobel (
        .clk1       (clk),
        .rst_n      (rst_n),
        .data       (gray_data_out),
        .read       (gray_valid),
        .data_out   (sobel_data_out),
        .valid      (sobel_valid),
        .write      (sobel_write),
        .inc_endptr2(sobel_inc)
    );

    // Stage 4: Box blur
    wire [7:0] blur_data_out;
    wire       blur_valid, blur_write, blur_inc;

    boxblur_core u_blur (
        .clk1       (clk),
        .rst_n      (rst_n),
        .data       (sobel_data_out),
        .read       (sobel_valid),
        .data_out   (blur_data_out),
        .valid      (blur_valid),
        .write      (blur_write),
        .inc_endptr2(blur_inc)
    );

    assign out_data  = blur_data_out;
    assign out_valid = blur_valid;
endmodule
