module sar_clocks (
    input  wire clk_in,     // 40 MHz master clock (25 ns period)
    input  wire rst_clk_n,  // Active-low synchronous reset
    output reg  clk_sar,    // 100 ns high, 150 ns low in every 250 ns slot
    output reg  clk_sh,     // Sample/Hold control (high in P0)
    output reg  clk_cdac,
    output reg  rst_n       // Active-low frame reset to SAR logic (triggered in P0 only)
);

reg [3:0] counter;  // 0 to 9: clock cycles within a slot
reg [3:0] slot;     // 0 to 8: P0 to P8

always @(posedge clk_in) begin
    if (!rst_clk_n) begin
        counter <= 0;
        slot    <= 0;
        clk_sar <= 0;
        clk_sh  <= 0;
		clk_cdac <= 0;
        rst_n   <= 0;
    end
    else begin
        clk_sar <= (counter < 4);
        clk_sh  <= ((slot == 0) && (counter < 4));
		clk_cdac <= (counter < 5);
		rst_n   <= ((slot != 0) || (counter < 4));

        if (counter == 9) begin
            counter <= 0;
            if (slot == 8)
                slot <= 0;
            else
                slot <= slot + 1;
        end
        else begin
            counter <= counter + 1;
        end
    end
end
endmodule
