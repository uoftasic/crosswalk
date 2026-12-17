/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_uoftasic_crosswalk_digital (
    input  wire [7:0] ui_in,    // ui_in[0] = comp (comparator decision)
    output wire [7:0] uo_out,   // final_code[7:0], the result
    input  wire [7:0] uio_in,   // XXX
    output wire [7:0] uio_out,  // trial[7:0] or input to CDAC
    output wire [7:0] uio_oe,   // all uio pins are outputs
    input  wire       ena,      // always 1 when the design is powered
    input  wire       clk,      // 40MHz input clock
    input  wire       rst_n     // reset_n - low to reset
);

wire clk_sar, clk_sh, clk_cdac, sar_rst_n;
wire [7:0] trial, final_code;
wire busy, eoc;


sar_clocks u_clocks (
	.clk_in (clk),
	.rst_clk_n (rst_n),
	.clk_sar (clk_sar),
	.clk_sh (clk_sh),
	.clk_cdac (clk_cdac),
	.rst_n (sar_rst_n)

);

sar_logic #(.N(8)) u_sar (
	.clk (clk_sar),
	.rst_n (sar_rst_n),
	.comp (ui_in[0]),
	.trial (trial),
	.final_code (final_code),
	.busy (busy),
	.eoc (eoc)
);



  // All output pins must be assigned. If not used, assign to 0.
  assign uo_out  = final_code;
  assign uio_out = trial;
  assign uio_oe  = 8'hFF;

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, ui_in[7:1], uio_in, clk_sh, clk_cdac, busy, eoc, 1'b0};

endmodule

`default_nettype wire
