/*  [1024x32 RAM]
addr_width	10	    Number of address bits
depth	    1024	Number of memory locations (2^10)
data_width	32	    Number of bits stored at each address

Total 1024loc*32bits= 32,768 bits total
*/

module ram_design #(parameter addr_width = 10,
                    parameter data_width = 32,
                    parameter depth = 1024) (
            input clk,rst_n,wr_enb,
            input [addr_width-1:0] addr,
            input [data_width-1:0] wdata,
            output reg [data_width-1:0] rdata
            );

            reg[data_width-1:0] mem[0:depth-1];  //1024 memory elements each of 32 bits

            always @(posedge clk) begin
                if(!rst_n) begin
                    rdata<=0;
                end
                else begin
                    if(wr_enb) mem[addr] <= wdata;
                    else rdata<=mem[addr];
                end
            end
endmodule
