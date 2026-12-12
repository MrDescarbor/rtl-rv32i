module pipeline (
    input logic clk, rst,
    input logic [31:0] instr, rdata,
    output logic [31:0] pc, addr, wdata,
    output logic [3:0] mask,
    output logic halted
);
    localparam logic [31:0] NOP = 32'h00000013;
    logic [31:0] regs [0:31];
    logic [31:0] d_pc, d_ins, x_pc, x_ins, x_a, x_b;
    logic [31:0] m_data, w_value;
    logic [4:0] m_rd, w_rd;
    logic [2:0] m_func;
    logic m_load, m_store, m_stop, w_stop;

    wire [6:0] op = d_ins[6:0];
    wire [4:0] rs1 = d_ins[19:15], rs2 = d_ins[24:20];
    wire [4:0] xa = x_ins[19:15], xb = x_ins[24:20], rd = x_ins[11:7];
    wire uses_b = op==7'h33 || op==7'h23 || op==7'h63;
    wire uses_a = uses_b || op==7'h13 || op==7'h03 || op==7'h67;

    // Bypass WB during decode before the register array updates.
    wire [31:0] read_a = rs1==0 ? 0 : rs1==w_rd ? w_value : regs[rs1];
    wire [31:0] read_b = rs2==0 ? 0 : rs2==w_rd ? w_value : regs[rs2];

    // The youngest producer wins. A dependent load stalls in decode.
    wire [31:0] a = xa==0 ? 0 : xa==m_rd ? addr : xa==w_rd ? w_value : x_a;
    wire [31:0] b = xb==0 ? 0 : xb==m_rd ? addr : xb==w_rd ? w_value : x_b;
    wire [31:0] result, target, loaded;
    wire redirect, write_rd, load, store, stop;
    wire stall = load && rd!=0 && ((uses_a && rs1==rd) || (uses_b && rs2==rd));

    execute ex(x_pc,x_ins,a,b,result,target,redirect,write_rd,load,store,stop);
    lanes mem(m_func,addr[1:0],m_store && !rst,m_data,rdata,mask,wdata,loaded);
    assign halted = w_stop;

    always_ff @(posedge clk) begin
        if (rst) begin
            pc <= 0;
            d_ins <= NOP;
            x_ins <= NOP;
            m_rd <= 0;
            w_rd <= 0;
            m_store <= 0;
            m_stop <= 0;
            w_stop <= 0;
        end else if (!halted) begin
            if (w_rd!=0) regs[w_rd] <= w_value;
            w_value <= m_load ? loaded : addr;
            w_rd <= m_rd;
            w_stop <= m_stop;

            addr <= result;
            m_rd <= write_rd ? rd : 0;
            m_data <= b;
            m_func <= x_ins[14:12];
            m_load <= load;
            m_store <= store;
            m_stop <= stop;

            if (stop || m_stop || redirect) begin
                if (stop) pc <= x_pc;
                else if (redirect) pc <= target;
                d_ins <= NOP;
                x_ins <= NOP;
            end else if (stall) begin
                x_ins <= NOP;
            end else begin
                x_a <= read_a;
                x_b <= read_b;
                x_pc <= d_pc;
                x_ins <= d_ins;
                d_pc <= pc;
                d_ins <= instr;
                pc <= pc + 4;
            end
        end
    end
endmodule
