module FA (input logic a, b, ci, output logic s, co);             
    assign s = (a^b)^ci;                    
    assign co = ((a^b)&ci)|(a&b);  
endmodule


module FA_4bit (input [3:0] a, b, input ci, output [3:0] s, output cout);
    wire [2:0] cio;
    FA i0(.a(a[0]), .b(b[0]), .ci(ci), .s(s[0]), .co(cio[0]));
    FA i1(.a(a[1]), .b(b[1]), .ci(cio[0]), .s(s[1]), .co(cio[1]));
    FA i2(.a(a[2]), .b(b[2]), .ci(cio[1]), .s(s[2]), .co(cio[2]));
    FA i3(.a(a[3]), .b(b[3]), .ci(cio[2]), .s(s[3]), .co(cout));
endmodule

module fa_4bit_tb4 ();
    logic [3:0] a;
    logic [3:0] b;
    logic ci;
    logic [3:0] s;
    logic cout;

    FA_4bit DUT(.*);

    logic co_gold; logic [3:0] s_gold;

    int i, k;
    initial begin
        for (i = 0; i<16; i++) begin
            ci = 1'b0;
            for (k = 0; k<16; k++) begin
                #10
                a = i;
                b = k;
                {co_gold,s_gold} = a + b + ci;
            end
        end

        #50
        ci = 1'b1;
        for (i = 0; i<16; i++) begin
            ci = 1'b0;
            for (k = 0; k<16; k++) begin
                #10
                a = i;
                b = k;
                {co_gold,s_gold} = a + b +ci;
            end
        end

        #50
        $stop();
    end 
endmodule
