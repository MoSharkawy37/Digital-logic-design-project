module sub_4bit_tb4 ();
    logic [3:0] a;
    logic [3:0] b;
    logic [3:0] s;
    logic cout;

    Sub_4bit DUT(.*);

    logic co_gold; logic [3:0] s_gold;

    int i, k;
    initial begin
        for (i = 0; i<16; i++) begin
            for (k = 0; k<16; k++) begin
                #10
                a = i;
                b = k;
                {co_gold,s_gold} = a - b;
            end
        end

        #50
        $stop();
    end 
endmodule

