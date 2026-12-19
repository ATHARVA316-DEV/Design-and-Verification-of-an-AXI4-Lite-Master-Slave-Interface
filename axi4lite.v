`timescale 1ns / 1ps

// ============================================================================
// AXI4-Lite slave with a parameterized register bank.
// Default configuration: 16 x 32-bit registers at byte addresses 0x00..0x3C.
// Register N is located at byte address N * (C_S_AXI_DATA_WIDTH/8).
// Valid benchmark widths: 32 and 64 bits; register count is configurable.
// ============================================================================
module axi4lite_1 #(
    parameter integer C_S_AXI_DATA_WIDTH = 32,
    parameter integer C_S_AXI_ADDR_WIDTH = 32,
    parameter integer C_NUM_REGS = 16
)(
    input  wire                                  S_AXI_ACLK,
    input  wire                                  S_AXI_ARESETN,

    input  wire [C_S_AXI_ADDR_WIDTH-1:0]         S_AXI_AWADDR,
    input  wire [2:0]                            S_AXI_AWPROT,
    input  wire                                  S_AXI_AWVALID,
    output wire                                  S_AXI_AWREADY,

    input  wire [C_S_AXI_DATA_WIDTH-1:0]         S_AXI_WDATA,
    input  wire [(C_S_AXI_DATA_WIDTH/8)-1:0]     S_AXI_WSTRB,
    input  wire                                  S_AXI_WVALID,
    output wire                                  S_AXI_WREADY,

    output reg  [1:0]                            S_AXI_BRESP,
    output reg                                   S_AXI_BVALID,
    input  wire                                  S_AXI_BREADY,

    input  wire [C_S_AXI_ADDR_WIDTH-1:0]         S_AXI_ARADDR,
    input  wire [2:0]                            S_AXI_ARPROT,
    input  wire                                  S_AXI_ARVALID,
    output wire                                  S_AXI_ARREADY,

    output reg  [C_S_AXI_DATA_WIDTH-1:0]         S_AXI_RDATA,
    output reg  [1:0]                            S_AXI_RRESP,
    output reg                                   S_AXI_RVALID,
    input  wire                                  S_AXI_RREADY
);

    localparam [1:0] AXI_OKAY   = 2'b00;
    localparam [1:0] AXI_SLVERR = 2'b10;

    // AXI4-Lite data width determines the byte stride between registers:
    // 32-bit data -> 4-byte stride (address bits [1:0] are byte offset)
    // 64-bit data -> 8-byte stride (address bits [2:0] are byte offset)
    localparam integer C_BYTES_PER_WORD = C_S_AXI_DATA_WIDTH / 8;
    localparam integer C_ADDR_LSB       = $clog2(C_BYTES_PER_WORD);
    localparam integer C_INDEX_WIDTH    = C_S_AXI_ADDR_WIDTH - C_ADDR_LSB;

    // Register bank: regs[0] is at 0x00; later addresses advance by one word.
    reg [C_S_AXI_DATA_WIDTH-1:0] regs [0:C_NUM_REGS-1];

    // One-entry buffers because AXI write address and write data may arrive
    // in different cycles.
    reg [C_S_AXI_ADDR_WIDTH-1:0] awaddr_q;
    reg [C_S_AXI_DATA_WIDTH-1:0] wdata_q;
    reg [(C_S_AXI_DATA_WIDTH/8)-1:0] wstrb_q;
    reg aw_pending;
    reg w_pending;

    wire aw_hs;
    wire w_hs;
    wire ar_hs;
    wire write_commit;

    wire [C_S_AXI_ADDR_WIDTH-1:0] write_addr;
    wire [C_S_AXI_DATA_WIDTH-1:0] write_data;
    wire [(C_S_AXI_DATA_WIDTH/8)-1:0] write_strb;

    // Use the configured word size instead of hard-coding a 32-bit address map.
    wire [C_INDEX_WIDTH-1:0] write_word_index;
    wire [C_INDEX_WIDTH-1:0] read_word_index;
    assign write_word_index = write_addr[C_S_AXI_ADDR_WIDTH-1:C_ADDR_LSB];
    assign read_word_index  = S_AXI_ARADDR[C_S_AXI_ADDR_WIDTH-1:C_ADDR_LSB];

    integer i;

`ifndef SYNTHESIS
    initial begin
        if ((C_S_AXI_DATA_WIDTH != 32) && (C_S_AXI_DATA_WIDTH != 64))
            $display("ERROR: AXI4-Lite benchmark supports DATA_WIDTH=32 or 64");

        if (C_NUM_REGS < 1)
            $display("ERROR: C_NUM_REGS must be at least 1");

        if (C_S_AXI_ADDR_WIDTH <= C_ADDR_LSB)
            $display("ERROR: C_S_AXI_ADDR_WIDTH is too small for DATA_WIDTH");
    end
`endif
    assign S_AXI_AWREADY = S_AXI_ARESETN && !aw_pending && !S_AXI_BVALID;
    assign S_AXI_WREADY  = S_AXI_ARESETN && !w_pending  && !S_AXI_BVALID;
    assign S_AXI_ARREADY = S_AXI_ARESETN && !S_AXI_RVALID;

    assign aw_hs = S_AXI_AWVALID && S_AXI_AWREADY;
    assign w_hs  = S_AXI_WVALID  && S_AXI_WREADY;
    assign ar_hs = S_AXI_ARVALID && S_AXI_ARREADY;

    // A write commits once both AW and W have been accepted, in any order.
    assign write_commit = !S_AXI_BVALID &&
                          (aw_pending || aw_hs) &&
                          (w_pending  || w_hs);

    assign write_addr = aw_pending ? awaddr_q : S_AXI_AWADDR;
    assign write_data = w_pending  ? wdata_q  : S_AXI_WDATA;
    assign write_strb = w_pending  ? wstrb_q  : S_AXI_WSTRB;

    // WSTRB[k] enables byte k. Disabled bytes retain their previous values.
    function [C_S_AXI_DATA_WIDTH-1:0] apply_wstrb;
        input [C_S_AXI_DATA_WIDTH-1:0] prior_data;
        input [C_S_AXI_DATA_WIDTH-1:0] new_data;
        input [(C_S_AXI_DATA_WIDTH/8)-1:0] strobe;
        integer k;
        begin
            apply_wstrb = prior_data;
            for (k = 0; k < C_S_AXI_DATA_WIDTH/8; k = k + 1) begin
                if (strobe[k])
                    apply_wstrb[k*8 +: 8] = new_data[k*8 +: 8];
            end
        end
    endfunction

    always @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN) begin
        if (!S_AXI_ARESETN) begin
            awaddr_q    <= {C_S_AXI_ADDR_WIDTH{1'b0}};
            wdata_q     <= {C_S_AXI_DATA_WIDTH{1'b0}};
            wstrb_q     <= {(C_S_AXI_DATA_WIDTH/8){1'b0}};
            aw_pending  <= 1'b0;
            w_pending   <= 1'b0;
            S_AXI_BRESP <= AXI_OKAY;
            S_AXI_BVALID <= 1'b0;
            S_AXI_RDATA <= {C_S_AXI_DATA_WIDTH{1'b0}};
            S_AXI_RRESP <= AXI_OKAY;
            S_AXI_RVALID <= 1'b0;

            for (i = 0; i < C_NUM_REGS; i = i + 1)
                regs[i] <= {C_S_AXI_DATA_WIDTH{1'b0}};
        end else begin
            // Capture each write channel independently.
            if (aw_hs) begin
                awaddr_q   <= S_AXI_AWADDR;
                aw_pending <= 1'b1;
            end
            if (w_hs) begin
                wdata_q   <= S_AXI_WDATA;
                wstrb_q   <= S_AXI_WSTRB;
                w_pending <= 1'b1;
            end

            if (write_commit) begin
                aw_pending   <= 1'b0;
                w_pending    <= 1'b0;
                S_AXI_BVALID <= 1'b1;

                // Accept only aligned addresses inside the configured register
                // bank. The index drops the byte-offset bits for this data width.
                if ((write_addr[C_ADDR_LSB-1:0] == {C_ADDR_LSB{1'b0}}) &&
                    (write_word_index < C_NUM_REGS)) begin
                    regs[write_word_index] <=
                        apply_wstrb(
                            regs[write_word_index],
                            write_data,
                            write_strb
                        );
                    S_AXI_BRESP <= AXI_OKAY;
                end else begin
                    S_AXI_BRESP <= AXI_SLVERR;
                end
            end else if (S_AXI_BVALID && S_AXI_BREADY) begin
                S_AXI_BVALID <= 1'b0;
            end

            // Hold read response stable until the master accepts it.
            if (S_AXI_RVALID && S_AXI_RREADY)
                S_AXI_RVALID <= 1'b0;

            if (ar_hs) begin
                S_AXI_RVALID <= 1'b1;
                if ((S_AXI_ARADDR[C_ADDR_LSB-1:0] == {C_ADDR_LSB{1'b0}}) &&
                    (read_word_index < C_NUM_REGS)) begin
                    S_AXI_RDATA <= regs[read_word_index];
                    S_AXI_RRESP <= AXI_OKAY;
                end else begin
                    S_AXI_RDATA <= {C_S_AXI_DATA_WIDTH{1'b0}};
                    S_AXI_RRESP <= AXI_SLVERR;
                end
            end
        end
    end

    // Protection attributes are not interpreted by this simple peripheral.
    wire unused_prot;
    assign unused_prot = ^{S_AXI_AWPROT, S_AXI_ARPROT};

endmodule


// ============================================================================
// Simple command-driven AXI4-Lite master.
// Pulse cmd_start for one clock while cmd_busy=0. cmd_write=1 issues a write;
// cmd_write=0 issues a read. cmd_done pulses for one clock when it completes.
// cmd_resp is the AXI response for the completed transaction.
// ============================================================================
module axi4lite_master #(
    parameter integer C_M_AXI_DATA_WIDTH = 32,
    parameter integer C_M_AXI_ADDR_WIDTH = 32
)(
    input  wire                                      ACLK,
    input  wire                                      ARESETN,

    input  wire                                      cmd_start,
    input  wire                                      cmd_write,
    input  wire [C_M_AXI_ADDR_WIDTH-1:0]             cmd_addr,
    input  wire [C_M_AXI_DATA_WIDTH-1:0]             cmd_wdata,
    input  wire [(C_M_AXI_DATA_WIDTH/8)-1:0]         cmd_wstrb,
    output wire                                      cmd_busy,
    output reg                                       cmd_done,
    output reg  [C_M_AXI_DATA_WIDTH-1:0]             cmd_rdata,
    output reg  [1:0]                                cmd_resp,

    output wire [C_M_AXI_ADDR_WIDTH-1:0]             M_AXI_AWADDR,
    output wire [2:0]                                M_AXI_AWPROT,
    output wire                                      M_AXI_AWVALID,
    input  wire                                      M_AXI_AWREADY,

    output wire [C_M_AXI_DATA_WIDTH-1:0]             M_AXI_WDATA,
    output wire [(C_M_AXI_DATA_WIDTH/8)-1:0]         M_AXI_WSTRB,
    output wire                                      M_AXI_WVALID,
    input  wire                                      M_AXI_WREADY,

    input  wire [1:0]                                M_AXI_BRESP,
    input  wire                                      M_AXI_BVALID,
    output wire                                      M_AXI_BREADY,

    output wire [C_M_AXI_ADDR_WIDTH-1:0]             M_AXI_ARADDR,
    output wire [2:0]                                M_AXI_ARPROT,
    output wire                                      M_AXI_ARVALID,
    input  wire                                      M_AXI_ARREADY,

    input  wire [C_M_AXI_DATA_WIDTH-1:0]             M_AXI_RDATA,
    input  wire [1:0]                                M_AXI_RRESP,
    input  wire                                      M_AXI_RVALID,
    output wire                                      M_AXI_RREADY
);

    localparam [2:0] ST_IDLE      = 3'd0;
    localparam [2:0] ST_WRITE     = 3'd1;
    localparam [2:0] ST_WRITE_RESP = 3'd2;
    localparam [2:0] ST_READ_ADDR = 3'd3;
    localparam [2:0] ST_READ_DATA = 3'd4;

    localparam [1:0] AXI_OKAY = 2'b00;

    reg [2:0] state;
    reg [C_M_AXI_ADDR_WIDTH-1:0] addr_q;
    reg [C_M_AXI_DATA_WIDTH-1:0] wdata_q;
    reg [(C_M_AXI_DATA_WIDTH/8)-1:0] wstrb_q;
    reg aw_done;
    reg w_done;

    wire aw_hs;
    wire w_hs;

    assign cmd_busy = (state != ST_IDLE);

    // Addresses and payloads come from holding registers and therefore stay
    // unchanged while VALID is asserted and READY is low.
    assign M_AXI_AWADDR = addr_q;
    assign M_AXI_AWPROT = 3'b000;
    assign M_AXI_AWVALID = (state == ST_WRITE) && !aw_done;

    assign M_AXI_WDATA = wdata_q;
    assign M_AXI_WSTRB = wstrb_q;
    assign M_AXI_WVALID = (state == ST_WRITE) && !w_done;

    assign M_AXI_BREADY = (state == ST_WRITE_RESP);

    assign M_AXI_ARADDR = addr_q;
    assign M_AXI_ARPROT = 3'b000;
    assign M_AXI_ARVALID = (state == ST_READ_ADDR);
    assign M_AXI_RREADY = (state == ST_READ_DATA);

    assign aw_hs = M_AXI_AWVALID && M_AXI_AWREADY;
    assign w_hs  = M_AXI_WVALID  && M_AXI_WREADY;

    always @(posedge ACLK or negedge ARESETN) begin
        if (!ARESETN) begin
            state     <= ST_IDLE;
            addr_q    <= {C_M_AXI_ADDR_WIDTH{1'b0}};
            wdata_q   <= {C_M_AXI_DATA_WIDTH{1'b0}};
            wstrb_q   <= {(C_M_AXI_DATA_WIDTH/8){1'b0}};
            aw_done   <= 1'b0;
            w_done    <= 1'b0;
            cmd_done  <= 1'b0;
            cmd_rdata <= {C_M_AXI_DATA_WIDTH{1'b0}};
            cmd_resp  <= AXI_OKAY;
        end else begin
            // cmd_done is a one-clock pulse.
            cmd_done <= 1'b0;

            case (state)
                ST_IDLE: begin
                    if (cmd_start) begin
                        addr_q  <= cmd_addr;
                        wdata_q <= cmd_wdata;
                        wstrb_q <= cmd_wstrb;
                        if (cmd_write) begin
                            aw_done <= 1'b0;
                            w_done  <= 1'b0;
                            state   <= ST_WRITE;
                        end else begin
                            state <= ST_READ_ADDR;
                        end
                    end
                end

                ST_WRITE: begin
                    if (aw_hs)
                        aw_done <= 1'b1;
                    if (w_hs)
                        w_done <= 1'b1;

                    // AW and W are independent channels; either may handshake
                    // first. Move on only after both have completed.
                    if ((aw_done || aw_hs) && (w_done || w_hs))
                        state <= ST_WRITE_RESP;
                end

                ST_WRITE_RESP: begin
                    if (M_AXI_BVALID && M_AXI_BREADY) begin
                        cmd_resp <= M_AXI_BRESP;
                        cmd_done <= 1'b1;
                        state    <= ST_IDLE;
                    end
                end

                ST_READ_ADDR: begin
                    if (M_AXI_ARVALID && M_AXI_ARREADY)
                        state <= ST_READ_DATA;
                end

                ST_READ_DATA: begin
                    if (M_AXI_RVALID && M_AXI_RREADY) begin
                        cmd_rdata <= M_AXI_RDATA;
                        cmd_resp  <= M_AXI_RRESP;
                        cmd_done  <= 1'b1;
                        state     <= ST_IDLE;
                    end
                end

                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule


// ============================================================================
// Example system: connect the command-driven master directly to the slave.
// For C_NUM_REGS=16, valid word addresses are 0x00, 0x04, ..., 0x3C.
// ============================================================================
module axi_lite #(
    parameter integer C_S_AXI_DATA_WIDTH = 32,
    parameter integer C_S_AXI_ADDR_WIDTH = 32,
    parameter integer C_NUM_REGS = 16
)(
    input  wire                                      ACLK,
    input  wire                                      ARESETN,
    input  wire                                      cmd_start,
    input  wire                                      cmd_write,
    input  wire [C_S_AXI_ADDR_WIDTH-1:0]             cmd_addr,
    input  wire [C_S_AXI_DATA_WIDTH-1:0]             cmd_wdata,
    input  wire [(C_S_AXI_DATA_WIDTH/8)-1:0]         cmd_wstrb,
    output wire                                      cmd_busy,
    output wire                                      cmd_done,
    output wire [C_S_AXI_DATA_WIDTH-1:0]             cmd_rdata,
    output wire [1:0]                                cmd_resp
);

    wire [C_S_AXI_ADDR_WIDTH-1:0] axi_awaddr;
    wire [2:0] axi_awprot;
    wire axi_awvalid, axi_awready;

    wire [C_S_AXI_DATA_WIDTH-1:0] axi_wdata;
    wire [(C_S_AXI_DATA_WIDTH/8)-1:0] axi_wstrb;
    wire axi_wvalid, axi_wready;

    wire [1:0] axi_bresp;
    wire axi_bvalid, axi_bready;

    wire [C_S_AXI_ADDR_WIDTH-1:0] axi_araddr;
    wire [2:0] axi_arprot;
    wire axi_arvalid, axi_arready;

    wire [C_S_AXI_DATA_WIDTH-1:0] axi_rdata;
    wire [1:0] axi_rresp;
    wire axi_rvalid, axi_rready;

    axi4lite_master #(
        .C_M_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH),
        .C_M_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH)
    ) u_master (
        .ACLK(ACLK),
        .ARESETN(ARESETN),
        .cmd_start(cmd_start),
        .cmd_write(cmd_write),
        .cmd_addr(cmd_addr),
        .cmd_wdata(cmd_wdata),
        .cmd_wstrb(cmd_wstrb),
        .cmd_busy(cmd_busy),
        .cmd_done(cmd_done),
        .cmd_rdata(cmd_rdata),
        .cmd_resp(cmd_resp),
        .M_AXI_AWADDR(axi_awaddr),
        .M_AXI_AWPROT(axi_awprot),
        .M_AXI_AWVALID(axi_awvalid),
        .M_AXI_AWREADY(axi_awready),
        .M_AXI_WDATA(axi_wdata),
        .M_AXI_WSTRB(axi_wstrb),
        .M_AXI_WVALID(axi_wvalid),
        .M_AXI_WREADY(axi_wready),
        .M_AXI_BRESP(axi_bresp),
        .M_AXI_BVALID(axi_bvalid),
        .M_AXI_BREADY(axi_bready),
        .M_AXI_ARADDR(axi_araddr),
        .M_AXI_ARPROT(axi_arprot),
        .M_AXI_ARVALID(axi_arvalid),
        .M_AXI_ARREADY(axi_arready),
        .M_AXI_RDATA(axi_rdata),
        .M_AXI_RRESP(axi_rresp),
        .M_AXI_RVALID(axi_rvalid),
        .M_AXI_RREADY(axi_rready)
    );

    axi4lite_1 #(
        .C_S_AXI_DATA_WIDTH(C_S_AXI_DATA_WIDTH),
        .C_S_AXI_ADDR_WIDTH(C_S_AXI_ADDR_WIDTH),
        .C_NUM_REGS(C_NUM_REGS)
    ) u_slave (
        .S_AXI_ACLK(ACLK),
        .S_AXI_ARESETN(ARESETN),
        .S_AXI_AWADDR(axi_awaddr),
        .S_AXI_AWPROT(axi_awprot),
        .S_AXI_AWVALID(axi_awvalid),
        .S_AXI_AWREADY(axi_awready),
        .S_AXI_WDATA(axi_wdata),
        .S_AXI_WSTRB(axi_wstrb),
        .S_AXI_WVALID(axi_wvalid),
        .S_AXI_WREADY(axi_wready),
        .S_AXI_BRESP(axi_bresp),
        .S_AXI_BVALID(axi_bvalid),
        .S_AXI_BREADY(axi_bready),
        .S_AXI_ARADDR(axi_araddr),
        .S_AXI_ARPROT(axi_arprot),
        .S_AXI_ARVALID(axi_arvalid),
        .S_AXI_ARREADY(axi_arready),
        .S_AXI_RDATA(axi_rdata),
        .S_AXI_RRESP(axi_rresp),
        .S_AXI_RVALID(axi_rvalid),
        .S_AXI_RREADY(axi_rready)
    );

endmodule
