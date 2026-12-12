module lanes (
    input logic [2:0] f,
    input logic [1:0] offset,
    input logic store,
    input logic [31:0] data, rdata,
    output logic [3:0] mask,
    output logic [31:0] wdata, loaded
);
    wire [4:0] shift = {offset,3'b0};
    wire [31:0] v = rdata >> shift;
    assign wdata = data << shift;
    always @* begin
        case (f)
            0: loaded = {{24{v[7]}},v[7:0]};
            1: loaded = {{16{v[15]}},v[15:0]};
            4: loaded = {24'b0,v[7:0]};
            5: loaded = {16'b0,v[15:0]};
            default: loaded = v;
        endcase
        mask = 0;
        if (store) case (f)
            0: mask = 4'b0001 << offset;
            1: mask = 4'b0011 << offset;
            2: mask = 4'b1111;
            default: mask = 0;
        endcase
    end
endmodule
