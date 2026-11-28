ula_tb();

    logic [7:0] a;
    logic [7:0] b;
    logic m;
    logic [2:0] s;
    logic [7:0] f;

    ula uu_ula(
        .a(a),
        .b(b),
        .m(m),
        .s(s),
        .f(f)
    );



    task automatic check(
        input logic [7:0] a_test,
        input logic [7:0] b_test,
        input logic m_test,
        input logic [2:0] s_test,
        input logic [7:0] f_test
    );

    

    endtask
    
    initial begin

    end
