module execute (
    input logic [31:0] pc, ins, a, b,
    output logic [31:0] result, target,
    output logic redirect, write_rd, load, store, stop
);
    wire [6:0] op = ins[6:0];
    wire [2:0] f = ins[14:12];
    wire [31:0] imm = {{20{ins[31]}},ins[31:20]};
    wire [31:0] upper = {ins[31:12],12'b0};
    wire [31:0] rhs = op==7'h13 ? imm : b;
    always @* begin
        result = 0;
        target = 0;
        redirect = 0;
        write_rd = 1;
        load = 0;
        store = 0;
        stop = 0;
        case (op)
            7'h37: result = upper;
            7'h17: result = pc + upper;
            7'h13,7'h33: case (f)
                0: result = (op==7'h33 && ins[30]) ? a-b : a+rhs;
                1: result = a << rhs[4:0];
                2: result = {31'b0,$signed(a)<$signed(rhs)};
                3: result = {31'b0,a<rhs};
                4: result = a ^ rhs;
                5: if (ins[30]) result = $signed(a) >>> rhs[4:0];
                   else result = a >> rhs[4:0];
                6: result = a | rhs;
                7: result = a & rhs;
            endcase
            7'h03: begin
                load = 1;
                result = a + imm;
            end
            7'h23: begin
                store = 1;
                write_rd = 0;
                result = a + {{20{ins[31]}},ins[31:25],ins[11:7]};
            end
            7'h63: begin
                write_rd = 0;
                target = pc + {{19{ins[31]}},ins[31],ins[7],ins[30:25],ins[11:8],1'b0};
                case (f)
                    0: redirect = a==b;
                    1: redirect = a!=b;
                    4: redirect = $signed(a)<$signed(b);
                    5: redirect = $signed(a)>=$signed(b);
                    6: redirect = a<b;
                    7: redirect = a>=b;
                    default: stop = 1;
                endcase
            end
            7'h6f,7'h67: begin
                result = pc + 4;
                redirect = 1;
                if (op==7'h67) target = (a+imm) & 32'hfffffffe;
                else target = pc + {{11{ins[31]}},ins[31],ins[19:12],ins[20],ins[30:21],1'b0};
            end
            7'h0f: write_rd = 0;
            default: begin
                write_rd = 0;
                stop = 1;
            end
        endcase
    end
endmodule
