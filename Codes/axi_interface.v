module axi_top_ram #(parameter addr_width = 10,
                    parameter data_width = 32,
                    parameter depth = 1024) (
            
            input aclk,aresetn,

            //write address channel
            input [addr_width-1:0] s_axi_awaddr,
            input  wire [2:0] s_axi_awprot,  //write protection signal
            input s_axi_awvalid,
            output reg s_axi_awready,

            //write data channel
            input [data_width-1:0] s_axi_wdata,
            input s_axi_wvalid,
            output reg s_axi_wready,

            // Write Response Channel
            output reg [1:0] s_axi_bresp,
            output reg s_axi_bvalid,
            input s_axi_bready,
            
            //read address channel
            input [addr_width-1:0] s_axi_araddr,
            input  wire [2:0] s_axi_arprot,  //read protection signal
            input s_axi_arvalid,
            output reg s_axi_arready,

            //read data channel
            output reg [data_width-1:0] s_axi_rdata,
            output reg [1:0] s_axi_rresp,
            output reg s_axi_rvalid,
            input s_axi_rready
            );

            localparam resp_okay = 2'b00;
            localparam resp_slv_err = 2'b10;

            //state machine parameters
            localparam idle = 2'b00;
            localparam write = 2'b01;
            localparam read = 2'b10;
            localparam resp = 2'b11;

            //internal signals
            reg [1:0] write_state,read_state;
            reg [addr_width-1:0] write_addr_reg,read_addr_reg;

            //RAM interface signals
            reg ram_write_enable;
            reg [addr_width-1:0] ram_addr;
            reg [data_width-1:0] ram_write_data;
            wire [data_width-1:0] ram_read_data;

            //instantiating the RAM
            ram_design dut(aclk,aresetn,ram_write_enable,ram_addr,ram_write_data,ram_read_data);
            
            // Write Address Channel - Accept address when both valid and ready
            always @(posedge aclk) begin
                if (!aresetn) begin
                    s_axi_awready <= 1'b0;
                    write_addr_reg <= {addr_width{1'b0}};
                    write_state <= idle;
                end 
                else begin
                    case (write_state)
                        idle: begin
                            s_axi_awready <= 1'b1;
                            if (s_axi_awvalid && s_axi_awready) begin
                                write_addr_reg <= s_axi_awaddr;
                                s_axi_awready <= 1'b0;
                                write_state <= write;
                            end
                        end
                        
                        write: begin
                            if (s_axi_wvalid && s_axi_wready) begin
                                write_state <= resp;
                            end
                        end
                        
                        resp: begin
                            if (s_axi_bvalid && s_axi_bready) begin
                                write_state <= idle;
                            end
                        end
                        
                        default: write_state <= idle;
                    endcase
                end
            end
            
            // Write Data Channel
            always @(posedge aclk) begin
                if (!aresetn) begin
                    s_axi_wready <= 1'b0;
                    ram_write_enable <= 1'b0;
                    ram_write_data <= {data_width{1'b0}};
                end 
                else begin
                    ram_write_enable <= 1'b0; // Default
                    
                    if (write_state == write) begin
                        s_axi_wready <= 1'b1;
                        if (s_axi_wvalid && s_axi_wready) begin
                            ram_write_enable <= 1'b1;
                            ram_write_data <= s_axi_wdata;
                            s_axi_wready <= 1'b0;
                        end
                    end 
                    else begin
                        s_axi_wready <= 1'b0;
                    end
                end
            end

            // Write Response Channel
            always @(posedge aclk) begin
                if (!aresetn) begin
                    s_axi_bvalid <= 1'b0;
                    s_axi_bresp <= resp_okay;
                end 
                else begin
                    if (write_state == resp && !s_axi_bvalid) begin
                        s_axi_bvalid <= 1'b1;
                        s_axi_bresp <= resp_okay;
                    end 
                    else if (s_axi_bvalid && s_axi_bready) begin
                        s_axi_bvalid <= 1'b0;
                    end
                end
            end

            // Read Address Channel
            always @(posedge aclk) begin
                if (!aresetn) begin
                    s_axi_arready <= 1'b0;
                    read_addr_reg <= {addr_width{1'b0}};
                    read_state <= idle;
                end else begin
                    case (read_state)
                        idle: begin
                            s_axi_arready <= 1'b1;
                            if (s_axi_arvalid && s_axi_arready) begin
                                read_addr_reg <= s_axi_araddr;
                                s_axi_arready <= 1'b0;
                                read_state <= read;
                            end
                        end
                        
                        read: begin
                            // Wait one cycle for RAM read
                            read_state <= resp;
                        end
                        
                        resp: begin
                            if (s_axi_rvalid && s_axi_rready) begin
                                read_state <= idle;
                            end
                        end
                        
                        default: read_state <= idle;
                    endcase
                end
            end

            // RAM Address Control
            always @(posedge aclk) begin
                if (!aresetn) begin
                    ram_addr <= {addr_width{1'b0}};
                end
                else if (ram_write_enable) begin
                    ram_addr <= ram_addr;
                end
                else if (write_state == write && s_axi_wvalid && s_axi_wready) begin
                    ram_addr <= write_addr_reg;
                end
                else if (s_axi_arvalid && s_axi_arready) begin
                    ram_addr <= s_axi_araddr;
                end
                else if (read_state == idle) begin
                    ram_addr <= read_addr_reg;
                end
            end
            
            // Read Response
            always @(posedge aclk) begin
                if (!aresetn) begin
                    s_axi_rvalid <= 1'b0;
                    s_axi_rdata <= {data_width{1'b0}};
                    s_axi_rresp <= resp_okay;
                end else begin
                    if (read_state == resp && !s_axi_rvalid) begin
                        s_axi_rvalid <= 1'b1;
                        s_axi_rdata <= ram_read_data;
                        s_axi_rresp <= resp_okay;
                    end else if (s_axi_rvalid && s_axi_rready) begin
                        s_axi_rvalid <= 1'b0;
                    end
                end
            end

endmodule