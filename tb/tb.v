//module tb;

//	reg clk;
//	reg rst;
	
	
	
//	always #10 clk = ~clk;
	
//	initial begin
////		clk <= 1'b1;
////		rst <= 1'b0;
////		#30;
////		rst <= 1'b1;

//		clk <= 1'b0;
//		rst <= 1'b1;
//		#30;
//		rst <= 1'b0;	
//	end
	
//	//rom 初始值
//	initial begin
//	//$readmemb("inst_data_ADD.txt",tb.open_risc_v_soc_inst.rom_inst.rom_mem);
//		//$readmemb("D:/cpu/Mycpou3/rtl/inst_data_ADD.txt",tb.open_risc_v_soc_inst.rom_inst.rom_mem);
//		//$readmemb("D:/cpu/Mycpou3/rtl/inst_data_AND.txt",tb.open_risc_v_soc_inst.rom_inst.rom_mem);
//		//$readmemb("D:/cpu/TestCpu/rtl/inst_data_JAL.txt",tb.open_risc_v_soc_inst.rom_inst.rom_mem);
//		//$readmemb("D:/cpu/TestCpu/rtl/inst_data_BNE.txt",tb.open_risc_v_soc_inst.rom_inst.rom_mem);
//	//	$readmemb("inst_data_ADD.txt",tb.open_risc_v_soc_inst.rom_inst.rom_mem);
//	end

//	initial begin
//		while(1)begin
//			@(posedge clk) 
//			$display("x27 register value is %d",tb.open_risc_v_soc_inst.open_risc_v_inst.regs_inst.regs[27]);
//			$display("x28 register value is %d",tb.open_risc_v_soc_inst.open_risc_v_inst.regs_inst.regs[28]);
//			$display("x29 register value is %d",tb.open_risc_v_soc_inst.open_risc_v_inst.regs_inst.regs[29]);
//			$display("x30 register value is %d",tb.open_risc_v_soc_inst.open_risc_v_inst.regs_inst.regs[30]);
//			$display("---------------------------");
//			$display("---------------------------");
//		end
//	end
	
//	wire [15:0] result_1;
//	open_risc_v_soc2 open_risc_v_soc_inst(
//		.clk   		(clk),
//		.rst 		(rst),
//		.result     (result_1)
//	);


	
//endmodule




//module tb;

//    reg clk;
//    reg rst;
    
    
    
//    always #10 clk = ~clk;
    
//    initial begin
//        clk <= 1'b1;
//        rst <= 1'b0;
//        #30;
//        rst <= 1'b1;

////        clk <= 1'b0;
////        rst <= 1'b1;
////        #30;
////        rst <= 1'b0;    
//    end
    


//    initial begin
//        while(1)begin
//            @(posedge clk) 
//            $display("x27 register value is %d",tb.open_risc_v_soc_inst.open_risc_v_inst.regs_inst.regs[27]);
//            $display("x28 register value is %d",tb.open_risc_v_soc_inst.open_risc_v_inst.regs_inst.regs[28]);
//            $display("x29 register value is %d",tb.open_risc_v_soc_inst.open_risc_v_inst.regs_inst.regs[29]);
//            $display("x30 register value is %d",tb.open_risc_v_soc_inst.open_risc_v_inst.regs_inst.regs[30]);
//            $display("---------------------------");
//            $display("---------------------------");
//        end
//    end
    
//    wire [15:0] result_1;
//    open_risc_v_soc2 open_risc_v_soc_inst(
//        .clk           (clk),
//        .rst         (rst),
//        .result     (result_1)
//    );


    
//endmodule


`timescale 1ns / 1ps

module tb; // 测试模块

    // 声明测试平台的信号
    reg clk;            // 时钟输入
    reg rst;            // 复位输入
    wire [15:0] result; // 结果输出
    
    // 实例化被测试单元（DUT）
    open_risc_v_soc2 uut (
        .clk(clk),
        .rst(rst),
        .result(result)
    );
    
    // 时钟信号生成，时钟周期为10ns (100 MHz)
    always begin
        #5 clk = ~clk; // 每5ns反转一次时钟
    end
    
    // 初始化块，用于设置测试环境
    initial begin
        // 初始化信号

        clk = 0; // 确保时钟初始为0
        rst = 1; // 初始时复位信号为有效
        
        // 给复位信号一段时间
        #200;
        rst = 0; // 释放复位信号
        
        // 测试功能
        #1000000000; // 运行仿真一段时间以观察结果
        
        // 打印最终的结果进行验证
        $display("Result: %h", result);
        
        // 结束仿真
        $finish;
    end
    
    // 可选：生成波形文件以供波形查看
    initial begin
        $dumpfile("tb.vcd");
        $dumpvars(0, tb); // 指定顶层模块名为 tb
    end
    
    // 限制仿真时间为10秒 (10,000,000ns)
    initial begin
        #10000000; // 10秒
        $finish;    // 结束仿真
    end

endmodule