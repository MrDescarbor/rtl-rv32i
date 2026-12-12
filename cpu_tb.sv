module tb;
    initial if ($test$plusargs("wave")) begin
        $dumpfile(`WAVEFILE);
        $dumpvars(0,tb);
    end
    bit clk,rst=1;
    wire [31:0] pc,addr,wdata;
    wire [3:0] mask;
    wire halted;
    logic [31:0] ram [0:16383];
    wire [31:0] instr=ram[pc[15:2]], rdata=ram[addr[15:2]];
    `CORE dut(.*);
    always #5 clk=!clk;
    string image;
    int cycles;
`ifdef PIPELINE
    int stalls,flushes;
    always @(posedge clk) if(!rst) begin
        if(dut.stall) stalls++;
        if(dut.redirect) flushes++;
    end
`endif
    initial begin
        if(!$value$plusargs("image=%s",image)) $fatal(1,"image");
        $readmemh(image,ram);
        repeat(2) @(negedge clk);
        rst=0;
        repeat(10000) begin
            @(negedge clk);
            cycles++;
            if(halted) begin
                if(dut.regs[3]!==1 || instr!==32'h00100073)
                    $fatal(1,"%s pc=%h gp=%h ins=%h",image,pc,dut.regs[3],instr);
`ifdef PIPELINE
                if(image=="build/images/hazards.hex" && (stalls!=2 || flushes!=1))
                    $fatal(1,"stalls=%d flushes=%d",stalls,flushes);
`endif
                $display("PASS %s %0d",image,cycles);
                $finish;
            end
        end
        $fatal(1,"timeout");
    end
    always @(posedge clk) if (!rst) begin
        if(pc[31:16]!==0 || pc[1:0]!==0) $fatal(1,"fetch");
        for(int i=0;i<4;i++)
            if(mask[i]) ram[addr[15:2]][8*i+:8] <= wdata[8*i+:8];
    end
endmodule
