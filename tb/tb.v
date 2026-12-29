`timescale 1ns / 1ps

module tb;
    reg clk = 0;
    reg rst = 1;
    wire [15:0] result;
    open_risc_v_soc2 uut (.clk(clk), .rst(rst), .result(result));
    always #5 clk = ~clk;

    wire [31:0] x3  = uut.open_risc_v_inst.regs_inst.regs[3];
    wire [31:0] x26 = uut.open_risc_v_inst.regs_inst.regs[26];
    wire [31:0] x27 = uut.open_risc_v_inst.regs_inst.regs[27];
    wire [31:0] ex_inst = uut.open_risc_v_inst.id_ex_inst_o;
    wire [31:0] ex_pc   = uut.open_risc_v_inst.id_ex_inst_addr_o;
    reg [8*1024-1:0] image;
    reg [31:0] word;
    integer fd, i, cycles;

    // inst_txt contains a single hex image for both code and initial data.
    task load_image;
        begin
            fd = $fopen(image, "r");
            if (fd == 0)
                $fatal(1, "Cannot open %0s", image);
            i = 0;
            while ($fscanf(fd, "%h", word) == 1) begin
                if (i >= 4096)
                    $fatal(1, "Image too large: %0s", image);
                uut.rom_inst.rom_mem[i] = word;
                uut.ram_inst.ram_byte0.dual_ram_template_isnt.memory[i] = word[7:0];
                uut.ram_inst.ram_byte1.dual_ram_template_isnt.memory[i] = word[15:8];
                uut.ram_inst.ram_byte2.dual_ram_template_isnt.memory[i] = word[23:16];
                uut.ram_inst.ram_byte3.dual_ram_template_isnt.memory[i] = word[31:24];
                i = i + 1;
            end
            if (i == 0 || !$feof(fd))
                $fatal(1, "Invalid image: %0s", image);
            $fclose(fd);
        end
    endtask

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("tb.vcd");
            $dumpvars(0, tb);
        end

        // Wait for the ROM initial block and a synchronous reset edge.
        @(negedge clk);
        if ($value$plusargs("image=%s", image)) begin
            load_image;
            rst = 0;
            for (cycles = 0; cycles < 2000; cycles = cycles + 1) begin
                @(negedge clk);
                // The test writes x26 before x27. Wait for its terminal jal x0,0.
                if (ex_inst === 32'h0000006f && x26 === 32'd1) begin
                    if (x27 !== 32'd1)
                        $fatal(1, "FAIL %0s: case x3=%0d x27=%h pc=%h", image, x3, x27, ex_pc);
                    $display("PASS %0s (%0d cycles)", image, cycles + 1);
                    $finish(0);
                end
            end
            $fatal(1, "TIMEOUT %0s: pc=%h x3=%0d x26=%h x27=%h", image, ex_pc, x3, x26, x27);
        end else if ($test$plusargs("directed")) begin
            if (uut.open_risc_v_inst.regs_inst.regs[31] !== 32'b0)
                $fatal(1, "x31 was not reset");
            uut.rom_inst.rom_mem[0] = 32'h01600093; // addi x1,x0,22
            uut.rom_inst.rom_mem[1] = 32'h00308167; // jalr x2,3(x1) -> 24, link 8
            uut.rom_inst.rom_mem[2] = 32'h00002183; // wrong path: lw x3,0(x0)
            uut.rom_inst.rom_mem[3] = 32'h00102023; // wrong path: sw x1,0(x0)
            uut.rom_inst.rom_mem[6] = 32'h00000217; // auipc x4,0
            uut.rom_inst.rom_mem[7] = 32'hfff00293; // addi x5,x0,-1
            uut.rom_inst.rom_mem[8] = 32'h00002023; // sw x0,0(x0)
            uut.rom_inst.rom_mem[9] = 32'h00501123; // sh x5,2(x0)
            uut.rom_inst.rom_mem[10] = 32'h00002303; // lw x6,0(x0)
            uut.rom_inst.rom_mem[11] = 32'h002303b3; // add x7,x6,x2
            uut.rom_inst.rom_mem[12] = 32'h0000006f; // jal x0,0
            rst = 0;
            repeat (20) begin
                @(negedge clk);
                if (uut.open_risc_v_mem_rd_req_o && uut.open_risc_v_inst.ctrl_jump_en_o)
                    $fatal(1, "Wrong-path load issued during redirect");
                if (uut.open_risc_v_mem_wr_req_o && ex_pc !== 32'd32 && ex_pc !== 32'd36)
                    $fatal(1, "Unexpected store from pc=%h", ex_pc);
            end
            if (uut.open_risc_v_inst.regs_inst.regs[2] !== 32'd8 ||
                uut.open_risc_v_inst.regs_inst.regs[4] !== 32'd24 ||
                uut.open_risc_v_inst.regs_inst.regs[7] !== 32'hffff0008)
                $fatal(1, "JALR, SH or load forwarding failed: x2=%h x4=%h x7=%h",
                    uut.open_risc_v_inst.regs_inst.regs[2],
                    uut.open_risc_v_inst.regs_inst.regs[4],
                    uut.open_risc_v_inst.regs_inst.regs[7]);
            $display("PASS pipeline: JALR, flush, upper SH and load forwarding");
        end else begin
            // Exercise the built-in ROM program unchanged.
            rst = 0;
            repeat (8) @(negedge clk);
            if (x27 !== 32'd127 || result !== 16'd127)
                $fatal(1, "ROM smoke test: x27=%h result=%h", x27, result);
            $display("PASS built-in ROM: x27=%0d", x27);
        end
        $finish(0);
    end
endmodule
