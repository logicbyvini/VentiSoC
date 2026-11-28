module top (
    input  wire       clk,      // 100 MHz
    input  wire       sw0,
    output wire [1:0] led
);
    reg [26:0] cnt = 0;
    always @(posedge clk) cnt <= (cnt == 27'd49_999_999) ? 0 : cnt + 1;
    reg blink = 0;
    always @(posedge clk) if (cnt == 0) blink <= ~blink;
    assign led[0] = blink;
    assign led[1] = sw0;
endmodule
