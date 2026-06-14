module RightShifterDivider_tb();
    logic [7:0] a;
    logic [1:0] num_of_shifts;
    logic [7:0] quotient;

    // Instantiate the DUT (Device Under Test)
    RightShifterDivider DUT(.*);

    logic [7:0] quotient_gold;

    int i;
    initial begin
        // Loop over all shift values
        for (i = 0; i < 4; i++) begin
            #10;
            a = 8'b11110000; // Example input
            num_of_shifts = i;

            // Calculate expected result
            case (num_of_shifts)
                2'b00: quotient_gold = a >> 0;
                2'b01: quotient_gold = a >> 1;
                2'b10: quotient_gold = a >> 2;
                2'b11: quotient_gold = a >> 3;
            endcase

            // Wait for the DUT to process the inputs
            #10;

            // Display the result for verification
            $display("Test case: a=%b, num_of_shifts=%b, quotient=%b, expected=%b", 
                     a, num_of_shifts, quotient, quotient_gold);

            // Check for mismatches
            if (quotient !== quotient_gold) begin
                $display("ERROR: Mismatch detected!");
            end
        end

        // End simulation
        #50;
        $stop();
    end
endmodule

