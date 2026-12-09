`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 27.06.2025 12:43:40
// Design Name: 
// Module Name: mixcolumn
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////




module MixColumns (
    input  logic [127:0] in,
    output logic [127:0] out
);

 function automatic [7:0] mb2; //multiply by 2
	input [7:0] x;
	begin 
			if(x[7] == 1) mb2 = ((x << 1) ^ 8'h1b);
			else mb2 = x << 1; 
	end 	
endfunction
function automatic [7:0] mb3; //multiply by 3
	input [7:0] x;
	begin 
			mb3 = mb2(x) ^ x;
	end 
endfunction
    int c=3;
    always_comb begin
        for (c = 3; c >=0 ; c--) begin
            out[((c*32)+24)+:8]= mb2(in[((c*32)+24)+:8])^mb3(in[((c*32)+16)+:8])^in[((c*32)+8)+:8]^in[((c*32))+:8];
            out[((c*32)+16)+:8]= in[((c*32)+24)+:8]^mb2(in[((c*32)+16)+:8])^mb3(in[((c*32)+8)+:8])^in[((c*32))+:8];
            out[((c*32)+8)+:8]= in[((c*32)+24)+:8]^in[((c*32)+16)+:8]^mb2(in[((c*32)+8)+:8])^mb3(in[((c*32))+:8]);
            out[((c*32))+:8]= mb3(in[((c*32)+24)+:8])^in[((c*32)+16)+:8]^in[((c*32)+8)+:8]^mb2(in[((c*32))+:8]);
        end
    end
endmodule



