module processor_unit (
    input logic clk,
    input logic reset,
    input logic en,
    input logic [3:0] A_IN,
    input logic [3:0] B_IN,
    input logic [2:0] operation_code,
    output logic operation_done,
    output logic [3:0] write_address,
    output logic [3:0] data_out,
    output logic greater_than_flag,
    output logic less_than_flag,
    output logic equal_flag,
    output logic overflow_flag
);

    logic [3:0] A, B;
    logic [3:0] alu_result, lou_result;
    logic alu_done, lou_done;

    regfile4 regfile_A (
        .clk(clk),
        .reset(reset),
        .en(en),
        .D(A_IN),
        .write_address(write_address),
        .Q(A)
    );

    regfile4 regfile_B (
        .clk(clk),
        .reset(reset),
        .en(en),
        .D(B_IN),
        .write_address(write_address),
        .Q(B)
    );

    alu_unit alu (
        .A(A),
        .B(B),
        .operation_code(operation_code[1:0]),
        .result(alu_result),
        .operation_done(alu_done),
        .overflow_flag(overflow_flag)
    );

    lou_unit lou (
        .A(A),
        .B(B),
        .operation_code(operation_code[2]),
        .result(lou_result),
        .greater_than_flag(greater_than_flag),
        .less_than_flag(less_than_flag),
        .equal_flag(equal_flag),
        .operation_done(lou_done)
    );

    assign data_out = (operation_code[2] == 1) ? lou_result : alu_result;
    assign operation_done = (operation_code[2] == 1) ? lou_done : alu_done;

    Address_Generation_Unit addr_gen (
        .clk(clk),
        .operation_done(operation_done),
        .write_address(write_address)
    );

endmodule

module regfile4 (
    input logic clk,
    input logic reset,
    input logic en,
    input logic [3:0] D,
    input logic [3:0] write_address,
    output logic [3:0] Q
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            Q <= 4'b0000;
        else if (en)
            Q <= D;
    end
endmodule


module Address_Generation_Unit4 (
    input logic Clk,
    input logic Operation_Done,
    output logic [3:0] Write_Address
);

    logic [3:0] binary_count;

    always_comb begin
        Write_Address = binary_count ^ (binary_count >> 1);
    end

    always_ff @(posedge Clk) begin
        if (!Operation_Done) begin
            binary_count <= binary_count + 1;
        end else begin
            binary_count <= 4'b0000; 
        end
    end

endmodule


module alu_unit (
    input logic [3:0] A,
    input logic [3:0] B,
    input logic [1:0] operation_code,
    output logic [3:0] result,
    output logic operation_done,
    output logic overflow_flag
);

    logic [3:0] add_result, sub_result, mul_result, div_result;
    logic add_done, sub_done, mul_done, div_done;

    FA_4bit adder (
        .a(A),
        .b(B),
        .ci(1'b0),
        .s(add_result),
        .cout()
    );

    Sub_4bit subtractor (
        .a(A),
        .b(B),
        .s(sub_result),
        .cout()
    );

    assign mul_result = A * B;
    assign div_result = (B != 0) ? A / B : 4'b0000;

    always_comb begin
        case (operation_code)
            2'b00: begin
                result = add_result;
                operation_done = 1;
                overflow_flag = 0;
            end
            2'b01: begin
                result = sub_result;
                operation_done = 1;
                overflow_flag = 0;
            end
            2'b10: begin
                result = mul_result;
                operation_done = 1;
                overflow_flag = 0;
            end
            2'b11: begin
                result = div_result;
                operation_done = 1;
                overflow_flag = (B == 0);
            end
            default: begin
                result = 4'b0000;
                operation_done = 0;
                overflow_flag = 0;
            end
        endcase
    end

endmodule

module lou_unit (
    input logic [3:0] A,
    input logic [3:0] B,
    input logic operation_code,
    output logic [3:0] result,
    output logic greater_than_flag,
    output logic less_than_flag,
    output logic equal_flag,
    output logic operation_done
);
    logic [3:0] nor_result, nand_result, xnor_result;

    NOR_4bit nor_op (
        .a(A),
        .b(B),
        .q(nor_result)
    );

    NAND_4bit nand_op (
        .a(A),
        .b(B),
        .y(nand_result)
    );

    XNOR_4bit xnor_op (
        .a(A),
        .b(B),
        .q(xnor_result)
    );

    assign greater_than_flag = (A > B);
    assign less_than_flag = (A < B);
    assign equal_flag = (A == B);

    always_comb begin
        case (operation_code)
            1'b0: begin
                result = nor_result;
                operation_done = 1;
            end
            1'b1: begin
                result = nand_result;
                operation_done = 1;
            end
            default: begin
                result = 4'b0000;
                operation_done = 0;
            end
        endcase
    end

endmodule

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

module Sub_4bit (input [3:0] a, b, output [3:0] s, output cout);
    wire [3:0] bs;
    assign bs = b ^ {(4){1'b1}};
    FA_4bit i0 (.a(a),
        .b(bs),
        .ci(1'b1),
        .s(s),
        .cout(cout)
    );
endmodule

module mux2x1(
    input in0,
    input in1,
    input sel,
    output out
);
    assign out = sel ? in1 : in0;
endmodule

module left_shifter_4bit(
    input [3:0] A,
    input [1:0] shamt,
    output [3:0] Y
);
    wire [3:0] stage1;
    wire [3:0] stage2;
    mux2x1 mux10(.in0(A[0]), .in1(1'b0), .sel(shamt[0]), .out(stage1[0]));
    mux2x1 mux11(.in0(A[1]), .in1(A[0]), .sel(shamt[0]), .out(stage1[1]));
    mux2x1 mux12(.in0(A[2]), .in1(A[1]), .sel(shamt[0]), .out(stage1[2]));
    mux2x1 mux13(.in0(A[3]), .in1(A[2]), .sel(shamt[0]), .out(stage1[3]));
    mux2x1 mux20(.in0(stage1[0]), .in1(1'b0), .sel(shamt[1]), .out(stage2[0]));
    mux2x1 mux21(.in0(stage1[1]), .in1(1'b0), .sel(shamt[1]), .out(stage2[1]));
    mux2x1 mux22(.in0(stage1[2]), .in1(stage1[0]), .sel(shamt[1]), .out(stage2[2]));
    mux2x1 mux23(.in0(stage1[3]), .in1(stage1[1]), .sel(shamt[1]), .out(stage2[3]));
    assign Y = stage2;
endmodule

module NOR_1bit (
    input logic a,
    input logic b,
    output logic q
);
    assign q = ~(a | b);
endmodule

module NOR_4bit (
    input logic [3:0] a,
    input logic [3:0] b,
    output logic [3:0] q
);
    NOR_1bit nor0 (.a(a[0]), .b(b[0]), .q(q[0]));
    NOR_1bit nor1 (.a(a[1]), .b(b[1]), .q(q[1]));
    NOR_1bit nor2 (.a(a[2]), .b(b[2]), .q(q[2]));
    NOR_1bit nor3 (.a(a[3]), .b(b[3]), .q(q[3]));
endmodule

module NAND_1bit (
    input logic a,
    input logic b,
    output logic y
);
    assign y = ~(a & b);
endmodule

module NAND_4bit (
    input logic [3:0] a,
    input logic [3:0] b,
    output logic [3:0] y
);
    NAND_1bit nand0 (.a(a[0]), .b(b[0]), .y(y[0]));
    NAND_1bit nand1 (.a(a[1]), .b(b[1]), .y(y[1]));
    NAND_1bit nand2 (.a(a[2]), .b(b[2]), .y(y[2]));
    NAND_1bit nand3 (.a(a[3]), .b(b[3]), .y(y[3]));
endmodule

module XNOR_1bit (
    input logic a,
    input logic b,
    output logic q
);
    wire nor1, nor2, nor3, nor4;
    assign nor1 = ~(a | a);
    assign nor2 = ~(b | b);
    assign nor3 = ~(a | b);
    assign nor4 = ~(nor1 | nor2);
    assign q = ~(nor3 | nor4);
endmodule

module XNOR_4bit (
    input logic [3:0] a,
    input logic [3:0] b,
    output logic [3:0] q
);
    XNOR_1bit xnor0 (.a(a[0]), .b(b[0]), .q(q[0]));
    XNOR_1bit xnor1 (.a(a[1]), .b(b[1]), .q(q[1]));
    XNOR_1bit xnor2 (.a(a[2]), .b(b[2]), .q(q[2]));
    XNOR_1bit xnor3 (.a(a[3]), .b(b[3]), .q(q[3]));
endmodule

