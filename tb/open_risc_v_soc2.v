module open_risc_v_soc2(
	input  wire 		  clk   		,
	input  wire 		  rst     		,
	//output wire [31:0]    result
	output wire [15:0]    result
);

	// open_risc_v to rom 
	wire[31:0] open_risc_v_inst_addr_o;
	
	//rom to open_risc_v
	wire[31:0] rom_inst_o;
	
	//改
    // open_risc_v to ram
	wire       open_risc_v_mem_wr_req_o ;
	wire[3:0]  open_risc_v_mem_wr_sel_o ;
	wire[31:0] open_risc_v_mem_wr_addr_o;
	wire[31:0] open_risc_v_mem_wr_data_o;
	wire 	   open_risc_v_mem_rd_req_o ;
	wire[31:0] open_risc_v_mem_rd_addr_o;
	//ram to open_risc_v
	wire[31:0] ram_rd_data_o;
	
	
	wire [31:0]    result_1;
	assign result_1 = open_risc_v_soc2.open_risc_v_inst.regs_inst.regs[27];
	assign result = result_1[15:0];
	
	reg clk_div = 1'b0;//改
	reg[31:0] clk_div_cnt = 0;
	always @(posedge clk) begin
	   if(clk_div_cnt < 50_000_000) begin
	       clk_div_cnt = clk_div_cnt + 1;
	   end else begin
	       clk_div_cnt = 0;
	       clk_div = ~clk_div;
	   end
	end
	
//	open_risc_v open_risc_v_inst(
//	.clk  			    (clk_div  					), 
//	.rst 				(~rst					),//改
//	.inst_i				(rom_inst_o				),
//	.inst_addr_o		(open_risc_v_inst_addr_o)
//    );
	open_risc_v open_risc_v_inst(
//		.clk  			    (clk_div  						),
		.clk  			    (clk  						),
		.rst 				(~rst						),//改
		.inst_i				(rom_inst_o					),
		.inst_addr_o		(open_risc_v_inst_addr_o	),
		.mem_rd_req_o		(open_risc_v_mem_rd_req_o	),
		.mem_rd_addr_o		(open_risc_v_mem_rd_addr_o	),
		.mem_rd_data_i		(ram_rd_data_o				),
		.mem_wr_req_o		(open_risc_v_mem_wr_req_o	),
		.mem_wr_sel_o		(open_risc_v_mem_wr_sel_o	),
		.mem_wr_addr_o		(open_risc_v_mem_wr_addr_o	),
		.mem_wr_data_o		(open_risc_v_mem_wr_data_o	)	
    );


//改
	ram ram_inst(
//		.clk		(clk_div								),
		.clk		(clk								),
		.rst		(~rst 								),//改
		.wen		(open_risc_v_mem_wr_sel_o			),//写端口
		.w_addr_i	(open_risc_v_mem_wr_addr_o			),
		.w_data_i	(open_risc_v_mem_wr_data_o			),
		.ren		(open_risc_v_mem_rd_req_o			),//读端口	
		.r_addr_i	(open_risc_v_mem_rd_addr_o			),
		.r_data_o	(ram_rd_data_o						)
	);
	
	 rom rom_inst(
	 .inst_addr_i	(open_risc_v_inst_addr_o),
	 .inst_o        (rom_inst_o				)
	 );




endmodule