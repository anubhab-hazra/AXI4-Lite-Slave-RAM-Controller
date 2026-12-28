`timescale 1ns/1ps
module tb_axi_lite_ram;

    parameter DATA_WIDTH = 32;
    parameter ADDR_WIDTH = 10;
    parameter DEPTH = 1024;

    reg aclk;
    reg aresetn;

    always #5 aclk = ~aclk;   // 100 MHz clock

    // AXI-Lite Signals
    // Write address
    reg  [ADDR_WIDTH-1:0] s_axi_awaddr;
    reg  [2:0]            s_axi_awprot;
    reg                   s_axi_awvalid;
    wire                  s_axi_awready;

    // Write data
    reg  [DATA_WIDTH-1:0] s_axi_wdata;
    reg                   s_axi_wvalid;
    wire                  s_axi_wready;

    // Write response
    wire [1:0]            s_axi_bresp;
    wire                  s_axi_bvalid;
    reg                   s_axi_bready;

    // Read address
    reg  [ADDR_WIDTH-1:0] s_axi_araddr;
    reg  [2:0]            s_axi_arprot;
    reg                   s_axi_arvalid;
    wire                  s_axi_arready;

    // Read data
    wire [DATA_WIDTH-1:0] s_axi_rdata;
    wire [1:0]            s_axi_rresp;
    wire                  s_axi_rvalid;
    reg                   s_axi_rready;

    axi_top_ram dut (
        .aclk           (aclk),
        .aresetn        (aresetn),

        .s_axi_awaddr   (s_axi_awaddr),
        .s_axi_awprot   (s_axi_awprot),
        .s_axi_awvalid  (s_axi_awvalid),
        .s_axi_awready  (s_axi_awready),

        .s_axi_wdata    (s_axi_wdata),
        .s_axi_wvalid   (s_axi_wvalid),
        .s_axi_wready   (s_axi_wready),

        .s_axi_bresp    (s_axi_bresp),
        .s_axi_bvalid   (s_axi_bvalid),
        .s_axi_bready   (s_axi_bready),

        .s_axi_araddr   (s_axi_araddr),
        .s_axi_arprot   (s_axi_arprot),
        .s_axi_arvalid  (s_axi_arvalid),
        .s_axi_arready  (s_axi_arready),

        .s_axi_rdata    (s_axi_rdata),
        .s_axi_rresp    (s_axi_rresp),
        .s_axi_rvalid   (s_axi_rvalid),
        .s_axi_rready   (s_axi_rready)
    );

    // AXI Write Task
    task axi_write;
        input [ADDR_WIDTH-1:0] addr;
        input [DATA_WIDTH-1:0] data;
        begin
            // Write address
            @(posedge aclk);
            s_axi_awaddr  <= addr;
            s_axi_awvalid <= 1'b1;

            wait (s_axi_awready);
            @(posedge aclk);
            s_axi_awvalid <= 1'b0;

            // Write data
            s_axi_wdata  <= data;
            s_axi_wvalid <= 1'b1;

            wait (s_axi_wready);
            @(posedge aclk);
            s_axi_wvalid <= 1'b0;

            // Write response
            s_axi_bready <= 1'b1;
            wait (s_axi_bvalid);
            @(posedge aclk);
            s_axi_bready <= 1'b0;

            $display("[WRITE] Addr = %0h Data = %0h", addr, data);
        end
    endtask

    // AXI Read Task
    task axi_read;
        input  [ADDR_WIDTH-1:0] addr;
        output [DATA_WIDTH-1:0] data;
        begin
            // Read address
            @(posedge aclk);
            s_axi_araddr  <= addr;
            s_axi_arvalid <= 1'b1;

            wait (s_axi_arready);
            @(posedge aclk);
            s_axi_arvalid <= 1'b0;

            // Read data
            s_axi_rready <= 1'b1;
            wait (s_axi_rvalid);
            data = s_axi_rdata;
            @(posedge aclk);
            s_axi_rready <= 1'b0;

            $display("[READ ] Addr = %0h Data = %0h", addr, data);
        end
    endtask

    // Test Sequence
    reg [31:0] rdata;

    initial begin
        // Init
        aclk = 0;
        aresetn = 0;

        s_axi_awvalid = 0;
        s_axi_wvalid  = 0;
        s_axi_bready  = 0;
        s_axi_arvalid = 0;
        s_axi_rready  = 0;

        s_axi_awprot = 3'b000;
        s_axi_arprot = 3'b000;

        // Reset
        repeat (5) @(posedge aclk);
        aresetn = 1;

        // Test cases
        // Test 1
        axi_write(10'h004, 32'h12345678);
        axi_read(10'h004, rdata);

        if (rdata !== 32'h12345678)
            $error("TEST 1 FAILED!");
        else
            $display("TEST 1 PASSED!");

        // Test 2
        axi_write(10'h008, 32'hA5A5A5A5);
        axi_read(10'h008, rdata);

        if (rdata !== 32'hA5A5A5A5)
            $error("TEST 2 FAILED!");
        else
            $display("TEST 2 PASSED!");

        // Test 3
        axi_write(10'h00C, 32'hCAFEBABE);
        axi_read(10'h00C, rdata);

        if (rdata !== 32'hCAFEBABE)
            $error("TEST 3 FAILED!");
        else
            $display("TEST 3 PASSED!");

        // Test 4
        axi_write(10'h010, 32'h55AA55AA);
        axi_read(10'h010, rdata);

        if (rdata !== 32'h55AA55AA)
            $error("TEST 4 FAILED!");
        else
            $display("TEST 4 PASSED!");

        #50;
        $display("ALL TESTS COMPLETED");
        $finish;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_axi_lite_ram);
    end

endmodule
