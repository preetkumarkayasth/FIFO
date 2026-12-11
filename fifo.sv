module FIFO #(
    parameter int WIDTH = 32,
    parameter int DEPTH = 16
)(
    input  logic             clk,
    input  logic             reset,

    input  logic             cs,
    input  logic             wr_en,
    input  logic             rd_en,

    input  logic [WIDTH-1:0] data_in,
    output logic [WIDTH-1:0] data_out,

    output logic             empty,
    output logic             full
);

    localparam int PTR_WIDTH = (DEPTH <= 1) ? 1 : $clog2(DEPTH);
    localparam int COUNT_WIDTH = $clog2(DEPTH + 1);

    logic [WIDTH-1:0] mem [0:DEPTH-1];

    logic [PTR_WIDTH-1:0] wr_ptr;
    logic [PTR_WIDTH-1:0] rd_ptr;
    logic [COUNT_WIDTH-1:0] count;

    logic write_en;
    logic read_en;

    assign empty = (count == 0);
    assign full  = (count == DEPTH);

    assign write_en = cs && wr_en && !full;
    assign read_en  = cs && rd_en && !empty;

    always_ff @(posedge clk) begin
        if (reset) begin
            wr_ptr   <= '0;
            rd_ptr   <= '0;
            count    <= '0;
            data_out <= '0;
        end
        else begin

            if (write_en) begin
                mem[wr_ptr] <= data_in;

                if (wr_ptr == DEPTH-1)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;
            end

            if (read_en) begin
                data_out <= mem[rd_ptr];

                if (rd_ptr == DEPTH-1)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;
            end

            case ({write_en, read_en})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase

        end
    end

endmodule