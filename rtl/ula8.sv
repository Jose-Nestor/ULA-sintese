`timescale 1ns/1ps

module ula8(
    input logic [7:0] a,
    input logic [7:0] b,
    input logic m,
    input logic [2:0] s,
    output logic [7:0] f
);

   always @(*) begin
        if(m) begin
            case(s)
                3'b000: f = ~a;
                3'b001: f = ~(a | b);
                3'b010: f = ~(a & b);
                3'b011: f = ~(a ^ b);
                3'b100: f = a & b;
                3'b101: f = a | b;
                3'b110: f = a ^ b;
                3'b111: f = ~b;

                default: begin
                    f = 8'h00;
                end
            endcase
        end

        else begin
            case(s)
                3'b000: f = a + b;
                3'b001: f = a - b;
                3'b010: f = a * b;
                3'b011: f = (b != '0) ? (a / b) : 8'h00;
                3'b100: f = a - 8'b1;
                3'b101: f = b - 8'b1;
                3'b110: f = a + ~b;
                3'b111: f = ~a + b;

                default: begin
                    f = 8'h00;
                end
            endcase
        end 
   end

endmodule