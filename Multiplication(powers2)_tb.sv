module LeftShifter_4bit (
    input logic [3:0] a,        
    input logic shift,          
    output logic [3:0] y        
);
    logic not_shift;            // NOT of the shift signal

    // Generate NOT of shift
    assign not_shift = ~shift;

 
    assign y[0] = (a[0] & not_shift) | (1'b0 & shift);
    assign y[1] = (a[1] & not_shift) | (a[0] & shift);
    assign y[2] = (a[2] & not_shift) | (a[1] & shift);
    assign y[3] = (a[3] & not_shift) | (a[2] & shift);

endmodule

module LeftShifter_4bit_tb ();
    logic [3:0] a;
    logic shift;
    logic [3:0] y;

    LeftShifter_4bit DUT(.*);

    logic [3:0] y_gold;

    int i;
    initial begin
        for (i = 0; i < 16; i++) begin
            #10
            a = i;
            shift = 1'b0;
            y_gold = a; // No shift, output equals input
            #10
            if (y !== y_gold) 
                $display("Error: Mismatch for a=%b, shift=%b. Expected=%b, Got=%b", a, shift, y_gold, y);

            shift = 1'b1;
            y_gold = a << 1; // Perform left shift
            #10
            if (y !== y_gold) 
                $display("Error: Mismatch for a=%b, shift=%b. Expected=%b, Got=%b", a, shift, y_gold, y);
        end

        #50
        $stop();
    end
endmodule



