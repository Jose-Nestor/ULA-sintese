`timescale 1ns/1ps

module ula8_tb();

    // Sinais de entrada
    logic [7:0] a;
    logic [7:0] b;
    logic m;
    logic [2:0] s;

    // Sinal de saida
    logic [7:0] f;

    // Parametros da simulacao
    parameter time SETTLE_TIME = 5;
    parameter logic [7:0] DIV_ZERO_RESULT = 8'h00;

    // Contadores
    int total = 0;
    int passed = 0;
    int failed = 0;

    // Instanciacao do DUT
    ula8 uu_ula(
        .a(a),
        .b(b),
        .m(m),
        .s(s),
        .f(f)
    );

    // Task de verificacao
    task automatic check(
        input string test_name,
        input logic [7:0] a_test,
        input logic [7:0] b_test,
        input logic m_test,
        input logic [2:0] s_test,
        input logic [7:0] expected_f
    );

        a = a_test;
        b = b_test;
        m = m_test;
        s = s_test;

        #SETTLE_TIME;

        total++;

        if (f === expected_f) begin
            passed++;

            $display("[PASS] %s A=%02h B=%02h M=%b S=%b F=%02h",
                     test_name, a, b, m, s, f);
        end

        else begin
            failed++;

            $display("[FAIL] %s", test_name);
            $display("A=%02h B=%02h M=%b S=%b", a, b, m, s);
            $display("Resultado obtido   = %02h", f);
            $display("Resultado esperado = %02h", expected_f);
        end

    endtask

    initial begin

        $dumpfile("ula8.vcd");
        $dumpvars(0, ula8_tb);

        $display("Inicio dos testes");

        // ========================================
        // MODO LOGICO - M = 1
        // ========================================

        $display("-------- MODO LOGICO --------");

        // 000: NOT A - ~A

        check("NOT A", 8'h00, 8'hFF, 1'b1, 3'b000, 8'hFF);
        check("NOT A", 8'hFF, 8'hFF, 1'b1, 3'b000, 8'h00);
        check("NOT A", 8'hAA, 8'h00, 1'b1, 3'b000, 8'h55);
        check("NOT A", 8'hAA, 8'hFF, 1'b1, 3'b000, 8'h55);
        check("NOT A", 8'hAA, 8'hCC, 1'b1, 3'b000, 8'h55);
        check("NOT A", 8'h55, 8'h01, 1'b1, 3'b000, 8'hAA);


        // 001: NOR - ~(A | B)

        check("NOR", 8'h00, 8'h00, 1'b1, 3'b001, 8'hFF);
        check("NOR", 8'hFF, 8'hFF, 1'b1, 3'b001, 8'h00);
        check("NOR", 8'h00, 8'hFF, 1'b1, 3'b001, 8'h00);
        check("NOR", 8'hFF, 8'h00, 1'b1, 3'b001, 8'h00);
        check("NOR", 8'hAA, 8'h55, 1'b1, 3'b001, 8'h00);
        check("NOR", 8'hAA, 8'hCC, 1'b1, 3'b001, 8'h11);


        // 010: NAND - ~(A & B)

        check("NAND", 8'h00, 8'h00, 1'b1, 3'b010, 8'hFF);
        check("NAND", 8'hFF, 8'hFF, 1'b1, 3'b010, 8'h00);
        check("NAND", 8'h00, 8'hFF, 1'b1, 3'b010, 8'hFF);
        check("NAND", 8'hFF, 8'h00, 1'b1, 3'b010, 8'hFF);
        check("NAND", 8'hAA, 8'h55, 1'b1, 3'b010, 8'hFF);
        check("NAND", 8'hAA, 8'hCC, 1'b1, 3'b010, 8'h77);


        // 011: XNOR - ~(A ^ B)

        check("XNOR", 8'h00, 8'h00, 1'b1, 3'b011, 8'hFF);
        check("XNOR", 8'hFF, 8'hFF, 1'b1, 3'b011, 8'hFF);
        check("XNOR", 8'h00, 8'hFF, 1'b1, 3'b011, 8'h00);
        check("XNOR", 8'hFF, 8'h00, 1'b1, 3'b011, 8'h00);
        check("XNOR", 8'hAA, 8'h55, 1'b1, 3'b011, 8'h00);
        check("XNOR", 8'hAA, 8'hCC, 1'b1, 3'b011, 8'h99);


        // 100: AND - A & B

        check("AND", 8'h00, 8'h00, 1'b1, 3'b100, 8'h00);
        check("AND", 8'hFF, 8'hFF, 1'b1, 3'b100, 8'hFF);
        check("AND", 8'h00, 8'hFF, 1'b1, 3'b100, 8'h00);
        check("AND", 8'hFF, 8'h00, 1'b1, 3'b100, 8'h00);
        check("AND", 8'hAA, 8'h55, 1'b1, 3'b100, 8'h00);
        check("AND", 8'hAA, 8'hCC, 1'b1, 3'b100, 8'h88);


        // 101: OR - A | B

        check("OR", 8'h00, 8'h00, 1'b1, 3'b101, 8'h00);
        check("OR", 8'hFF, 8'hFF, 1'b1, 3'b101, 8'hFF);
        check("OR", 8'h00, 8'hFF, 1'b1, 3'b101, 8'hFF);
        check("OR", 8'hFF, 8'h00, 1'b1, 3'b101, 8'hFF);
        check("OR", 8'hAA, 8'h55, 1'b1, 3'b101, 8'hFF);
        check("OR", 8'hAA, 8'hCC, 1'b1, 3'b101, 8'hEE);


        // 110: XOR - A ^ B

        check("XOR", 8'h00, 8'h00, 1'b1, 3'b110, 8'h00);
        check("XOR", 8'hFF, 8'hFF, 1'b1, 3'b110, 8'h00);
        check("XOR", 8'h00, 8'hFF, 1'b1, 3'b110, 8'hFF);
        check("XOR", 8'hFF, 8'h00, 1'b1, 3'b110, 8'hFF);
        check("XOR", 8'hAA, 8'h55, 1'b1, 3'b110, 8'hFF);
        check("XOR", 8'hAA, 8'hCC, 1'b1, 3'b110, 8'h66);


        // 111: NOT B - ~B

        check("NOT B", 8'hFF, 8'h00, 1'b1, 3'b111, 8'hFF);
        check("NOT B", 8'hFF, 8'hFF, 1'b1, 3'b111, 8'h00);
        check("NOT B", 8'h00, 8'hAA, 1'b1, 3'b111, 8'h55);
        check("NOT B", 8'hFF, 8'hAA, 1'b1, 3'b111, 8'h55);
        check("NOT B", 8'hCC, 8'hAA, 1'b1, 3'b111, 8'h55);
        check("NOT B", 8'h01, 8'h55, 1'b1, 3'b111, 8'hAA);


        // ========================================
        // MODO ARITMETICO - M = 0
        // ========================================

        $display("-------- MODO ARITMETICO --------");


        // 000: SOMA - A + B

        check("SOMA", 8'h00, 8'h00, 1'b0, 3'b000, 8'h00);
        check("SOMA", 8'h05, 8'h03, 1'b0, 3'b000, 8'h08);
        check("SOMA", 8'hFF, 8'h01, 1'b0, 3'b000, 8'h00);
        check("SOMA", 8'hFF, 8'hFF, 1'b0, 3'b000, 8'hFE);
        check("SOMA", 8'h7F, 8'h01, 1'b0, 3'b000, 8'h80);
        check("SOMA", 8'hAA, 8'h55, 1'b0, 3'b000, 8'hFF);


        // 001: SUBTRACAO - A - B

        check("SUB", 8'h00, 8'h00, 1'b0, 3'b001, 8'h00);
        check("SUB", 8'h05, 8'h03, 1'b0, 3'b001, 8'h02);
        check("SUB", 8'h03, 8'h05, 1'b0, 3'b001, 8'hFE);
        check("SUB", 8'h00, 8'h01, 1'b0, 3'b001, 8'hFF);
        check("SUB", 8'hFF, 8'hFF, 1'b0, 3'b001, 8'h00);
        check("SUB", 8'h80, 8'h01, 1'b0, 3'b001, 8'h7F);


        // 010: MULTIPLICACAO - A * B

        check("MULT", 8'h00, 8'hFF, 1'b0, 3'b010, 8'h00);
        check("MULT", 8'hFF, 8'h00, 1'b0, 3'b010, 8'h00);
        check("MULT", 8'h03, 8'h05, 1'b0, 3'b010, 8'h0F);
        check("MULT", 8'h10, 8'h10, 1'b0, 3'b010, 8'h00);
        check("MULT", 8'hFF, 8'hFF, 1'b0, 3'b010, 8'h01);
        check("MULT", 8'h80, 8'h02, 1'b0, 3'b010, 8'h00);


        // 011: DIVISAO - A / B

        check("DIV", 8'h00, 8'h05, 1'b0, 3'b011, 8'h00);
        check("DIV", 8'h07, 8'h02, 1'b0, 3'b011, 8'h03);
        check("DIV", 8'hFF, 8'h02, 1'b0, 3'b011, 8'h7F);
        check("DIV", 8'h03, 8'h05, 1'b0, 3'b011, 8'h00);
        check("DIV", 8'hFF, 8'h01, 1'b0, 3'b011, 8'hFF);

        check("DIV POR ZERO", 8'h05, 8'h00, 1'b0, 3'b011,
              DIV_ZERO_RESULT);


        // 100: DECREMENTO DE A - A - 1

        check("A - 1", 8'h00, 8'h00, 1'b0, 3'b100, 8'hFF);
        check("A - 1", 8'h01, 8'hFF, 1'b0, 3'b100, 8'h00);
        check("A - 1", 8'hFF, 8'h00, 1'b0, 3'b100, 8'hFE);
        check("A - 1", 8'h80, 8'h00, 1'b0, 3'b100, 8'h7F);
        check("A - 1", 8'h80, 8'hFF, 1'b0, 3'b100, 8'h7F);
        check("A - 1", 8'h55, 8'hAA, 1'b0, 3'b100, 8'h54);


        // 101: DECREMENTO DE B - B - 1

        check("B - 1", 8'h00, 8'h00, 1'b0, 3'b101, 8'hFF);
        check("B - 1", 8'hFF, 8'h01, 1'b0, 3'b101, 8'h00);
        check("B - 1", 8'h00, 8'hFF, 1'b0, 3'b101, 8'hFE);
        check("B - 1", 8'h00, 8'h80, 1'b0, 3'b101, 8'h7F);
        check("B - 1", 8'hFF, 8'h80, 1'b0, 3'b101, 8'h7F);
        check("B - 1", 8'hAA, 8'h55, 1'b0, 3'b101, 8'h54);


        // 110: A + ~B

        check("A + ~B", 8'h00, 8'h00, 1'b0, 3'b110, 8'hFF);
        check("A + ~B", 8'hFF, 8'h00, 1'b0, 3'b110, 8'hFE);
        check("A + ~B", 8'h00, 8'hFF, 1'b0, 3'b110, 8'h00);
        check("A + ~B", 8'h05, 8'h03, 1'b0, 3'b110, 8'h01);
        check("A + ~B", 8'h03, 8'h05, 1'b0, 3'b110, 8'hFD);
        check("A + ~B", 8'hAA, 8'h55, 1'b0, 3'b110, 8'h54);


        // 111: ~A + B

        check("~A + B", 8'h00, 8'h00, 1'b0, 3'b111, 8'hFF);
        check("~A + B", 8'h00, 8'hFF, 1'b0, 3'b111, 8'hFE);
        check("~A + B", 8'hFF, 8'h00, 1'b0, 3'b111, 8'h00);
        check("~A + B", 8'h05, 8'h03, 1'b0, 3'b111, 8'hFD);
        check("~A + B", 8'h03, 8'h05, 1'b0, 3'b111, 8'h01);
        check("~A + B", 8'hAA, 8'h55, 1'b0, 3'b111, 8'hAA);


        // ========================================
        // RELATORIO FINAL
        // ========================================

        $display("--------------------------------");
        $display("RELATORIO FINAL");
        $display("Total de testes : %0d", total);
        $display("Testes aprovados: %0d", passed);
        $display("Testes reprovados: %0d", failed);
        $display("--------------------------------");

        if (total != 96 || total != passed + failed || failed != 0)
            $fatal(1, "VERIFICACAO REPROVADA");
        else
            $display("VERIFICACAO APROVADA");

        $finish;

    end

endmodule