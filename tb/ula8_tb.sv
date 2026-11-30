module ula8_tb();

    //sinais de entrada
    logic [7:0] a;
    logic [7:0] b;
    logic m;                 //modo
    logic [2:0] s;
    
    //sinal de saída
    logic [7:0] f;

    //contadores
    int total = 0;
    int passed = 0;
    int failed = 0;

    ula uu_ula(
        .a(a),
        .b(b),
        .m(m),
        .s(s),
        .f(f)
    );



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

        #5;
        total ++;

        if (f === expected_f) begin
            passed++;
            $display("[PASS] %s", test_name);
        end

        else begin
            failled ++;

            $display("[FAIL] %s", test_name);
            $display("a=%b b=%b m =%b s=%b", a, b, m, s);
            $display("Resultado = %b", f);
            $display("Resultado esperado = %b", expected_f);
        end
    endtask
    
    initial begin
        $dumpfile("ula8.vcd");
        $dumpvars(0, ula8_tb);

        $display("Início dos testes");
        
        
        // Modo Lógico

        // !A

        // Para A = 8'h00
        check("1. NOT A: A = 8'h00", 8'b00000000, '1, 1, 3'b000, 8'b11111111);
        // Para A = 8'h11
        check("2. NOT A: A = 8'h11", 8'b11111111, '1, 1, 3'b000, 8'b00000000);
        // Para A = 8'hAA
        check("3. NOT A: A = 8'hAA", 8'b10101010, '1, 1, 3'b000, 8'b01010101);

        // !(A + B)
        check("1. !(A | B): A = 8'h00 e B = 8'h00", '0, '0, 1, 3'b001, 8'b11111111);
        check("2. !(A | B): A = 8'hFF e B = 8'hFF", '1, '1, 1, 3'b001, 8'b00000000);
        check("3. !(A | B): A = 8'hAA e B = 8'hAA", 8'b10101010, 8'b10101010, 1, 3'b001, 8'b01010101);
        check("4. !(A | B): A = 8'hFF e B = 8'h01", '1, 8'b00000001, 1, 3'b001, 8'b00000000);
        check("5. !(A | B): A = 8'h01 e B = 8'hFF", 8'b00000001, '1, 1, 3'b001, 8'b00000000);
        check("6. !(A | B): A = 8'hFF e B = 8'hFF", '1, '1, 1, 3'b001, 8'b00000000);

        // !(A & B)
        check("1. !(A & B): A = 8'h00 e B = 8'h00", '0, '0, 1, 3'b001, 8'b11111111);
        check("2. !(A & B): A = 8'hFF e B = 8'hFF", '1, '1, 1, 3'b001, 8'b00000000);
        check("3. !(A & B): A = 8'hAA e B = 8'hAA", 8'b10101010, 8'b10101010, 1, 3'b001, 8'b01010101);
        check("4. !(A & B): A = 8'hFF e B = 8'h01", '1, 8'b00000001, 1, 3'b001, 8'b00000000);
        check("5. !(A & B): A = 8'h01 e B = 8'hFF", 8'b00000001, '1, 1, 3'b001, 8'b00000000);
        check("6. !(A & B): A = 8'hFF e B = 8'hFF", '1, '1, 1, 3'b001, 8'b00000000);   


        // !(A ^ B)

        // A & B

        // A | B
        check("1. A | B: A = 8'h00 e B = 8'h00", '0, '0, 1, 3'b001, 8'b00000000);
        check("2. A | B: A = 8'hFF e B = 8'hFF", '1, '1, 1, 3'b001, 8'b11111111);
        check("3. A | B: A = 8'hAA e B = 8'hAA", 8'b10101010, 8'b10101010, 1, 3'b001, 8'b10101010);
        check("4. A | B: A = 8'hFF e B = 8'h01", '1, 8'b00000001, 1, 3'b001, 8'b11111111);
        check("5. A | B: A = 8'h01 e B = 8'hFF", 8'b00000001, '1, 1, 3'b001, 8'b11111111);
        check("6. A | B: A = 8'hFF e B = 8'hFF", '1, '1, 1, 3'b001, 8'b11111111);

        // A ^ B

        // !B


        // Modo Aritmético

        // A + B

        // A - B

        // A * B

        // A / B

        // A - 1

        // B - 1

        // A + !B

        // !A + B



        $display("--------------------------------");
        $display("RELATORIO FINAL");
        $display("Total de testes : %0d", total);
        $display("Testes aprovados: %0d", passed);
        $display("Testes reprovados: %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("VERIFICACAO APROVADA");
        else
            $fatal(1, "VERIFICACAO REPROVADA");

        $finish;

    end
endmodule