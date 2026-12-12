module single (
    input logic clk, rst,
    input logic [31:0] instr, rdata,
    output logic [31:0] pc, addr, wdata,
    output logic [3:0] mask,
    output logic halted
);
    logic [31:0] regs [0:31];
    wire [4:0] rs1=instr[19:15], rs2=instr[24:20], rd=instr[11:7];
    wire [31:0] a = rs1==0 ? 0 : regs[rs1];
    wire [31:0] b = rs2==0 ? 0 : regs[rs2];
    wire [31:0] target, loaded;
    wire redirect, write_rd, load, store, stop;

    execute ex(pc,instr,a,b,addr,target,redirect,write_rd,load,store,stop);
    lanes mem(instr[14:12],addr[1:0],store && !rst && !halted,b,rdata,mask,wdata,loaded);
    always_ff @(posedge clk) begin
        if (rst) begin
            pc <= 0;
            halted <= 0;
        end else if (!halted) begin
            halted <= stop;
            if (!stop) pc <= redirect ? target : pc+4;
            if (write_rd && rd!=0) regs[rd] <= load ? loaded : addr;
        end
    end
endmodule
