module mux4 (
    input wire [1:0] sel,
    input wire [31:0] a, b, c, d,
    output reg [31:0] y
);
    always @(*) begin
        case (sel)
            2'b00: y = a;
            2'b01: y = b;
            2'b10: y = c;
            2'b11: y = d;
            default: y = 32'b0;
        endcase
    end
endmodule