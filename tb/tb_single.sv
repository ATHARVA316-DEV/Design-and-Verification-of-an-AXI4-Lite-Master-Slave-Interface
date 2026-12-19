`timescale 1ns/1ps

// ---------------- clk_rst_if.sv ----------------
interface clk_rst_if;

  logic clk;
  logic rst_n;

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  initial #1 rst_n = 0;

  // assert mid-cycle, release just after an edge
  task automatic reset(int n = 5);
    @(posedge clk);
    #3 rst_n = 0;
    repeat (n) @(posedge clk);
    #1 rst_n = 1;
  endtask

  task automatic wait_clks(int n);
    repeat (n) @(posedge clk);
  endtask

endinterface
// ---------------- axi_if.sv ----------------
interface axi_if #(parameter int DW = 32, parameter int AW = 32) (input logic ACLK, input logic ARESETN);

  logic [AW-1:0]   AWADDR;
  logic [2:0]      AWPROT;
  logic            AWVALID, AWREADY;
  logic [DW-1:0]   WDATA;
  logic [DW/8-1:0] WSTRB;
  logic            WVALID, WREADY;
  logic [1:0]      BRESP;
  logic            BVALID, BREADY;
  logic [AW-1:0]   ARADDR;
  logic [2:0]      ARPROT;
  logic            ARVALID, ARREADY;
  logic [DW-1:0]   RDATA;
  logic [1:0]      RRESP;
  logic            RVALID, RREADY;

  clocking drv_cb @(posedge ACLK);
    default input #1step output #1;
    output AWADDR, AWPROT, AWVALID, WDATA, WSTRB, WVALID, BREADY;
    output ARADDR, ARPROT, ARVALID, RREADY;
    input  AWREADY, WREADY, BRESP, BVALID, ARREADY, RDATA, RRESP, RVALID;
  endclocking

  clocking mon_cb @(posedge ACLK);
    default input #1step;
    input ARESETN;
    input AWADDR, AWPROT, AWVALID, AWREADY, WDATA, WSTRB, WVALID, WREADY;
    input BRESP, BVALID, BREADY;
    input ARADDR, ARPROT, ARVALID, ARREADY, RDATA, RRESP, RVALID, RREADY;
  endclocking

endinterface
// ---------------- cmd_if.sv ----------------
interface cmd_if #(parameter int DW = 32, parameter int AW = 32) (input logic ACLK, input logic ARESETN);

  logic            cmd_start;
  logic            cmd_write;
  logic [AW-1:0]   cmd_addr;
  logic [DW-1:0]   cmd_wdata;
  logic [DW/8-1:0] cmd_wstrb;
  logic            cmd_busy;
  logic            cmd_done;
  logic [DW-1:0]   cmd_rdata;
  logic [1:0]      cmd_resp;

  clocking drv_cb @(posedge ACLK);
    default input #1step output #1;
    output cmd_start, cmd_write, cmd_addr, cmd_wdata, cmd_wstrb;
    input  cmd_busy, cmd_done;
  endclocking

  clocking mon_cb @(posedge ACLK);
    default input #1step;
    input ARESETN, cmd_start, cmd_write, cmd_addr, cmd_wdata, cmd_wstrb;
    input cmd_busy, cmd_done, cmd_rdata, cmd_resp;
  endclocking

endinterface
// ---------------- axi_slv_if.sv ----------------
// bus where the TB plays the slave (master RTL drives the other side)
interface axi_slv_if #(parameter int DW = 32, parameter int AW = 32) (input logic ACLK, input logic ARESETN);

  logic [AW-1:0]   AWADDR;
  logic [2:0]      AWPROT;
  logic            AWVALID, AWREADY;
  logic [DW-1:0]   WDATA;
  logic [DW/8-1:0] WSTRB;
  logic            WVALID, WREADY;
  logic [1:0]      BRESP;
  logic            BVALID, BREADY;
  logic [AW-1:0]   ARADDR;
  logic [2:0]      ARPROT;
  logic            ARVALID, ARREADY;
  logic [DW-1:0]   RDATA;
  logic [1:0]      RRESP;
  logic            RVALID, RREADY;

  clocking slv_cb @(posedge ACLK);
    default input #1step output #1;
    output AWREADY, WREADY, BRESP, BVALID, ARREADY, RDATA, RRESP, RVALID;
    input  AWADDR, AWPROT, AWVALID, WDATA, WSTRB, WVALID, BREADY;
    input  ARADDR, ARPROT, ARVALID, RREADY;
  endclocking

  clocking mon_cb @(posedge ACLK);
    default input #1step;
    input ARESETN;
    input AWADDR, AWPROT, AWVALID, AWREADY, WDATA, WSTRB, WVALID, WREADY;
    input BRESP, BVALID, BREADY;
    input ARADDR, ARPROT, ARVALID, ARREADY, RDATA, RRESP, RVALID, RREADY;
  endclocking

endinterface


// passive copy of an internal bus, only watched
interface axi_mon_if #(parameter int DW = 32, parameter int AW = 32) (input logic ACLK, input logic ARESETN);

  logic [AW-1:0]   AWADDR;
  logic [2:0]      AWPROT;
  logic            AWVALID, AWREADY;
  logic [DW-1:0]   WDATA;
  logic [DW/8-1:0] WSTRB;
  logic            WVALID, WREADY;
  logic [1:0]      BRESP;
  logic            BVALID, BREADY;
  logic [AW-1:0]   ARADDR;
  logic [2:0]      ARPROT;
  logic            ARVALID, ARREADY;
  logic [DW-1:0]   RDATA;
  logic [1:0]      RRESP;
  logic            RVALID, RREADY;

  clocking mon_cb @(posedge ACLK);
    default input #1step;
    input ARESETN;
    input AWADDR, AWPROT, AWVALID, AWREADY, WDATA, WSTRB, WVALID, WREADY;
    input BRESP, BVALID, BREADY;
    input ARADDR, ARPROT, ARVALID, ARREADY, RDATA, RRESP, RVALID, RREADY;
  endclocking

endinterface
// ---------------- axi_tb_pkg.sv ----------------
`ifndef DATA_W
  `define DATA_W 32
`endif
`ifndef ADDR_W
  `define ADDR_W 32
`endif
`ifndef NUM_REGS
  `define NUM_REGS 16
`endif

package axi_tb_pkg;

  localparam int DW       = `DATA_W;
  localparam int AW       = `ADDR_W;
  localparam int NREGS    = `NUM_REGS;
  localparam int SW       = DW / 8;
  localparam int BYTES    = DW / 8;
  localparam int ADDR_LSB = $clog2(BYTES);
  localparam longint unsigned REG_SPAN = longint'(NREGS) * BYTES;
  localparam int ALIAS_LO = $clog2(REG_SPAN);

  localparam bit [1:0] OKAY   = 2'b00;
  localparam bit [1:0] SLVERR = 2'b10;

  // error counters (sva_errs is bumped from the assertion modules)
  int unsigned sva_errs;
  int unsigned tb_errs;

  function automatic void tb_error(string who, string msg);
    tb_errs++;
    $error("[%0t] %s: %s", $time, who, msg);
  endfunction

  typedef enum {TXN_WRITE, TXN_READ} kind_e;
  typedef enum {A_LEGAL, A_MISALIGN, A_EDGE, A_HIGH, A_ALIAS, A_MAX} addr_kind_e;
  typedef enum {S_FULL, S_NONE, S_SINGLE, S_PARTIAL} strb_kind_e;
  typedef enum {D_RAND, D_ZERO, D_ONES, D_55, D_AA, D_WALK} data_kind_e;

  typedef enum {AC_FIRST, AC_MID, AC_LAST, AC_MISALIGNED_IN, AC_MISALIGNED_OOR, AC_OOR_EDGE, AC_OOR_HIGH, AC_ADDR_MAX} addr_cov_e;
  typedef enum {DC_ZERO, DC_ONES, DC_55, DC_AA, DC_ONEHOT, DC_OTHER} data_cov_e;
  typedef enum {SC_NONE, SC_FULL, SC_SINGLE, SC_PARTIAL} strb_cov_e;
  typedef enum {ORD_AW_FIRST, ORD_W_FIRST, ORD_SAME_CYCLE} aw_w_order_e;
  typedef enum {WS_IDLE, WS_AW_ONLY, WS_W_ONLY, WS_B_PENDING} wr_state_e;
  typedef enum {RS_IDLE, RS_R_PENDING} rd_state_e;
  typedef enum {EV_RESET, EV_WR_REQ, EV_RD_REQ, EV_WR_RSP, EV_RD_RSP} ev_kind_e;

  typedef virtual axi_if #(.DW(DW), .AW(AW)) axi_vif_t;
  typedef virtual cmd_if #(.DW(DW), .AW(AW)) cmd_vif_t;
  typedef virtual axi_slv_if #(.DW(DW), .AW(AW)) slv_vif_t;
  typedef virtual axi_mon_if #(.DW(DW), .AW(AW)) mon_vif_t;
  typedef virtual clk_rst_if crst_vif_t;

  class tb_vifs;
    crst_vif_t crst;
    axi_vif_t  slv_bus;    // TB master -> axi4lite_1
    cmd_vif_t  sys_cmd;    // command port of axi_lite
    mon_vif_t  sys_bus;    // internal bus of axi_lite
    cmd_vif_t  mst_cmd;    // command port of stand-alone axi4lite_master
    slv_vif_t  mst_bus;    // axi4lite_master -> TB slave
  endclass

  function automatic bit [AW-1:0] rand_addr();
    bit [63:0] r = {$urandom, $urandom};
    return r[AW-1:0];
  endfunction

  function automatic bit [DW-1:0] rand_data();
    bit [63:0] r = {$urandom, $urandom};
    return r[DW-1:0];
  endfunction

  function automatic string resp_str(bit [1:0] r);
    case (r)
      2'b00:   return "OKAY";
      2'b01:   return "EXOKAY";
      2'b10:   return "SLVERR";
      default: return "DECERR";
    endcase
  endfunction

  function automatic addr_cov_e addr_class(bit [AW-1:0] a);
    if (a == {AW{1'b1}})        return AC_ADDR_MAX;
    if (a[ADDR_LSB-1:0] != '0)  return (a < REG_SPAN) ? AC_MISALIGNED_IN : AC_MISALIGNED_OOR;
    if (a == REG_SPAN)          return AC_OOR_EDGE;
    if (a > REG_SPAN)           return AC_OOR_HIGH;
    if ((a >> ADDR_LSB) == 0)   return AC_FIRST;
    if ((a >> ADDR_LSB) == NREGS-1) return AC_LAST;
    return AC_MID;
  endfunction

  function automatic data_cov_e data_class(bit [DW-1:0] d);
    if (d == '0)            return DC_ZERO;
    if (d == {DW{1'b1}})    return DC_ONES;
    if (d == {SW{8'h55}})   return DC_55;
    if (d == {SW{8'hAA}})   return DC_AA;
    if ($onehot(d))         return DC_ONEHOT;
    return DC_OTHER;
  endfunction

  function automatic strb_cov_e strb_class(bit [SW-1:0] s);
    if (s == '0)            return SC_NONE;
    if (s == {SW{1'b1}})    return SC_FULL;
    if ($onehot(s))         return SC_SINGLE;
    return SC_PARTIAL;
  endfunction

// ---------------- axi_cfg.sv ----------------
class axi_cfg;

  bit concurrent;        // let reads/writes overlap and pipeline
  bit rand_ready;        // random BREADY/RREADY instead of always 1
  int max_bp;            // max cycles of B/R backpressure
  int min_bp;
  int zero_bp_pct;
  int early_rdy_pct;     // chance of READY high before VALID
  bit idle_junk;         // random payload while VALID is low
  int junk_start_pct;    // cmd_start pulses while busy (illegal)

  int wr_pct;
  int w_legal, w_misalign, w_edge, w_high, w_alias, w_max;
  int max_dly;
  int zero_dly_pct;

  // TB slave used against the stand-alone master
  int slv_max_rdy;       // max cycles before AWREADY/WREADY/ARREADY
  int slv_max_lat;       // max cycles before BVALID/RVALID
  int slv_err_pct;       // % SLVERR responses
  int slv_dec_pct;       // % DECERR responses

  int timeout;

  function new();
    defaults();
  endfunction

  function void defaults();
    concurrent     = 0;
    rand_ready     = 0;
    max_bp         = 0;
    min_bp         = 1;
    zero_bp_pct    = 50;
    early_rdy_pct  = 30;
    idle_junk      = 0;
    junk_start_pct = 0;
    wr_pct         = 50;
    w_legal = 100; w_misalign = 0; w_edge = 0; w_high = 0; w_alias = 0; w_max = 0;
    max_dly        = 0;
    zero_dly_pct   = 100;
    slv_max_rdy    = 3;
    slv_max_lat    = 3;
    slv_err_pct    = 10;
    slv_dec_pct    = 5;
    timeout        = 50000;
  endfunction

  function void error_mix(int legal);
    int rest = 100 - legal;
    w_legal    = legal;
    w_misalign = rest * 30 / 100;
    w_edge     = rest * 15 / 100;
    w_high     = rest * 25 / 100;
    w_alias    = rest * 20 / 100;
    w_max      = rest - w_misalign - w_edge - w_high - w_alias;
  endfunction

  function void rand_timing(int dly, int bp);
    concurrent   = 1;
    rand_ready   = 1;
    max_bp       = bp;
    max_dly      = dly;
    zero_dly_pct = 40;
    idle_junk    = 1;
  endfunction

  function void print(string tag);
    $display("[%s] concurrent=%0b rand_ready=%0b bp=%0d..%0d dly<=%0d wr=%0d%% legal=%0d%% junk_start=%0d%%",
             tag, concurrent, rand_ready, min_bp, max_bp, max_dly, wr_pct, w_legal, junk_start_pct);
    $display("[%s] tb slave: ready<=%0d lat<=%0d slverr=%0d%% decerr=%0d%%",
             tag, slv_max_rdy, slv_max_lat, slv_err_pct, slv_dec_pct);
  endfunction

endclass
// ---------------- axi_txn.sv ----------------
class axi_txn;

  axi_cfg cfg;

  rand kind_e        kind;
  rand addr_kind_e   addr_kind;
  rand strb_kind_e   strb_kind;
  rand data_kind_e   data_kind;
  rand bit [AW-1:0]  addr;
  rand bit [DW-1:0]  data;
  rand bit [SW-1:0]  strb;
  rand bit [2:0]     prot;
  rand int unsigned  walk_pos;
  rand int unsigned  alias_bit;
  rand int unsigned  aw_dly, w_dly, ar_dly;
  rand bit           aw_z, w_z, ar_z;

  // filled in by the monitors
  int unsigned id;
  bit          orphan;
  bit [1:0]    resp;
  bit [DW-1:0] rdata;
  longint      aw_cyc = -1, w_cyc = -1, req_cyc = -1, rsp_cyc = -1;
  int          gap = -1;        // cycles since previous response of same kind
  int          raw_gap = -1;    // read: cycles since last write to same addr
  bit          wr_same_cyc;     // read: a write committed in the same cycle
  bit          junk_seen;       // cmd: cmd_start seen while busy

  constraint c_kind {
    kind dist {TXN_WRITE := cfg.wr_pct, TXN_READ := 100 - cfg.wr_pct};
  }

  constraint c_addr {
    addr_kind dist {A_LEGAL := cfg.w_legal, A_MISALIGN := cfg.w_misalign, A_EDGE := cfg.w_edge,
                    A_HIGH := cfg.w_high, A_ALIAS := cfg.w_alias, A_MAX := cfg.w_max};
    solve addr_kind before addr;
    (addr_kind inside {A_LEGAL, A_ALIAS}) -> (addr[ADDR_LSB-1:0] == '0 && addr < REG_SPAN);
    (addr_kind == A_MISALIGN) -> (addr[ADDR_LSB-1:0] != '0 && addr < REG_SPAN);
    (addr_kind == A_EDGE)     -> (addr == REG_SPAN);
    (addr_kind == A_HIGH)     -> (addr[ADDR_LSB-1:0] == '0 && addr > REG_SPAN);
    (addr_kind == A_MAX)      -> (addr == {AW{1'b1}});
    alias_bit inside {[ALIAS_LO:AW-1]};
  }

  constraint c_strb {
    strb_kind dist {S_FULL := 70, S_NONE := 5, S_SINGLE := 10, S_PARTIAL := 15};
    solve strb_kind before strb;
    (strb_kind == S_FULL)    -> (strb == {SW{1'b1}});
    (strb_kind == S_NONE)    -> (strb == '0);
    (strb_kind == S_SINGLE)  -> ($countones(strb) == 1);
    (strb_kind == S_PARTIAL) -> ($countones(strb) inside {[2:SW-1]});
  }

  constraint c_data {
    data_kind dist {D_RAND := 70, D_ZERO := 6, D_ONES := 6, D_55 := 6, D_AA := 6, D_WALK := 6};
    solve data_kind before data;
    (data_kind == D_ZERO) -> (data == '0);
    (data_kind == D_ONES) -> (data == {DW{1'b1}});
    (data_kind == D_55)   -> (data == {SW{8'h55}});
    (data_kind == D_AA)   -> (data == {SW{8'hAA}});
    walk_pos < DW;
  }

  constraint c_dly {
    aw_z dist {1 := cfg.zero_dly_pct, 0 := 100 - cfg.zero_dly_pct};
    w_z  dist {1 := cfg.zero_dly_pct, 0 := 100 - cfg.zero_dly_pct};
    ar_z dist {1 := cfg.zero_dly_pct, 0 := 100 - cfg.zero_dly_pct};
    aw_dly <= cfg.max_dly;
    w_dly  <= cfg.max_dly;
    ar_dly <= cfg.max_dly;
    aw_z -> aw_dly == 0;
    w_z  -> w_dly  == 0;
    ar_z -> ar_dly == 0;
  }

  function new(axi_cfg cfg = null);
    this.cfg = cfg;
  endfunction

  function void post_randomize();
    bit [DW-1:0] one_d = 1;
    bit [AW-1:0] one_a = 1;
    if (data_kind == D_WALK) data = one_d << walk_pos;
    if (addr_kind == A_ALIAS) addr = addr | (one_a << alias_bit);
  endfunction

  function axi_txn copy();
    axi_txn t = new(cfg);
    t.kind = kind; t.addr = addr; t.data = data; t.strb = strb; t.prot = prot;
    t.aw_dly = aw_dly; t.w_dly = w_dly; t.ar_dly = ar_dly;
    return t;
  endfunction

  // compares what was sent with what was seen on the bus
  function bit same_req(axi_txn o, bit chk_prot);
    if (kind != o.kind || addr !== o.addr) return 0;
    if (chk_prot && prot !== o.prot) return 0;
    if (kind == TXN_WRITE && (data !== o.data || strb !== o.strb)) return 0;
    return 1;
  endfunction

  function string to_str();
    if (kind == TXN_WRITE)
      return $sformatf("WR #%0d addr=%0h data=%0h strb=%0h prot=%0d resp=%s",
                       id, addr, data, strb, prot, resp_str(resp));
    return $sformatf("RD #%0d addr=%0h prot=%0d rdata=%0h resp=%s",
                     id, addr, prot, rdata, resp_str(resp));
  endfunction

  static function axi_txn wr(bit [AW-1:0] a, bit [DW-1:0] d, bit [SW-1:0] s = '1,
                             bit [2:0] p = 0, int unsigned awd = 0, int unsigned wd = 0);
    axi_txn t = new();
    t.kind = TXN_WRITE; t.addr = a; t.data = d; t.strb = s; t.prot = p;
    t.aw_dly = awd; t.w_dly = wd; t.ar_dly = 0;
    return t;
  endfunction

  static function axi_txn rd(bit [AW-1:0] a, bit [2:0] p = 0, int unsigned ard = 0);
    axi_txn t = new();
    t.kind = TXN_READ; t.addr = a; t.prot = p; t.data = '0; t.strb = '0;
    t.aw_dly = 0; t.w_dly = 0; t.ar_dly = ard;
    return t;
  endfunction

endclass


class axi_event;

  ev_kind_e  kind;
  axi_txn    tr;
  longint    cyc;
  wr_state_e wr_st;       // reset events only
  rd_state_e rd_st;
  bit        busy;

  function new(ev_kind_e kind, axi_txn tr, longint cyc);
    this.kind = kind;
    this.tr   = tr;
    this.cyc  = cyc;
  endfunction

endclass
// ---------------- ref_model.sv ----------------
// behavioural model of the register bank
class ref_model;

  bit [DW-1:0] mem [NREGS];

  function new();
    reset();
  endfunction

  function void reset();
    foreach (mem[i]) mem[i] = '0;
  endfunction

  function bit decode(input bit [AW-1:0] addr, output int unsigned idx);
    longint unsigned a = addr;
    idx = 0;
    if (a % BYTES != 0)     return 0;
    if (a / BYTES >= NREGS) return 0;
    idx = a / BYTES;
    return 1;
  endfunction

  function bit [1:0] write(bit [AW-1:0] addr, bit [DW-1:0] data, bit [SW-1:0] strb);
    int unsigned idx;
    if (!decode(addr, idx)) return SLVERR;
    for (int b = 0; b < BYTES; b++)
      if (strb[b]) mem[idx][b*8 +: 8] = data[b*8 +: 8];
    return OKAY;
  endfunction

  function bit [1:0] read(input bit [AW-1:0] addr, output bit [DW-1:0] data);
    int unsigned idx;
    data = '0;
    if (!decode(addr, idx)) return SLVERR;
    data = mem[idx];
    return OKAY;
  endfunction

endclass
// ---------------- axi_gen.sv ----------------
class axi_gen;

  axi_cfg            cfg;
  mailbox #(axi_txn) gen2drv;
  int unsigned       count;

  function new(axi_cfg cfg, mailbox #(axi_txn) gen2drv);
    this.cfg     = cfg;
    this.gen2drv = gen2drv;
  endfunction

  task send(axi_txn t);
    gen2drv.put(t);
    count++;
  endtask

  task send_random(int n);
    axi_txn t;
    repeat (n) begin
      t = new(cfg);
      if (!t.randomize()) begin
        tb_error("gen", "randomize failed");
        continue;
      end
      send(t);
    end
  endtask

endclass
// ---------------- axi_driver.sv ----------------
// AXI4-Lite master BFM, one thread per channel
class axi_driver;

  axi_cfg            cfg;
  axi_vif_t          vif;
  mailbox #(axi_txn) gen2drv;
  mailbox #(axi_txn) drv2sb;

  axi_txn aw_q[$], w_q[$], ar_q[$];
  int     wr_sent, rd_sent, wr_done, rd_done;
  int     n_sent;

  function new(axi_cfg cfg, axi_vif_t vif, mailbox #(axi_txn) gen2drv, mailbox #(axi_txn) drv2sb);
    this.cfg     = cfg;
    this.vif     = vif;
    this.gen2drv = gen2drv;
    this.drv2sb  = drv2sb;
  endfunction

  function bit idle();
    return aw_q.size() == 0 && w_q.size() == 0 && ar_q.size() == 0;
  endfunction

  task run();
    clear_bus();
    forever begin
      wait (vif.ARESETN === 1'b1);
      @(vif.drv_cb);
      fork
        dispatch();
        drive_aw();
        drive_w();
        drive_ar();
        drive_b();
        drive_r();
        @(negedge vif.ARESETN);
      join_any
      disable fork;
      clear_bus();
      aw_q.delete(); w_q.delete(); ar_q.delete();
      wr_sent = 0; rd_sent = 0; wr_done = 0; rd_done = 0;
    end
  endtask

  task clear_bus();
    vif.AWVALID <= 0; vif.AWADDR <= '0; vif.AWPROT <= '0;
    vif.WVALID  <= 0; vif.WDATA  <= '0; vif.WSTRB  <= '0;
    vif.ARVALID <= 0; vif.ARADDR <= '0; vif.ARPROT <= '0;
    vif.BREADY  <= 0;
    vif.RREADY  <= 0;
  endtask

  task dispatch();
    axi_txn t;
    forever begin
      gen2drv.get(t);
      drv2sb.put(t);
      n_sent++;
      if (t.kind == TXN_WRITE) begin
        while (aw_q.size() > 1 || w_q.size() > 1) @(vif.drv_cb);
        aw_q.push_back(t);
        w_q.push_back(t);
        wr_sent++;
      end else begin
        while (ar_q.size() > 1) @(vif.drv_cb);
        ar_q.push_back(t);
        rd_sent++;
      end
      if (!cfg.concurrent)
        while (wr_done != wr_sent || rd_done != rd_sent) @(vif.drv_cb);
    end
  endtask

  task drive_aw();
    axi_txn t;
    forever begin
      if (aw_q.size() == 0) begin
        aw_idle();
        @(vif.drv_cb);
      end else begin
        t = aw_q.pop_front();
        repeat (t.aw_dly) begin aw_idle(); @(vif.drv_cb); end
        vif.drv_cb.AWADDR  <= t.addr;
        vif.drv_cb.AWPROT  <= t.prot;
        vif.drv_cb.AWVALID <= 1;
        do @(vif.drv_cb); while (vif.drv_cb.AWREADY !== 1'b1);
      end
    end
  endtask

  task aw_idle();
    vif.drv_cb.AWVALID <= 0;
    if (cfg.idle_junk) begin
      vif.drv_cb.AWADDR <= rand_addr();
      vif.drv_cb.AWPROT <= $urandom;
    end
  endtask

  task drive_w();
    axi_txn t;
    forever begin
      if (w_q.size() == 0) begin
        w_idle();
        @(vif.drv_cb);
      end else begin
        t = w_q.pop_front();
        repeat (t.w_dly) begin w_idle(); @(vif.drv_cb); end
        vif.drv_cb.WDATA  <= t.data;
        vif.drv_cb.WSTRB  <= t.strb;
        vif.drv_cb.WVALID <= 1;
        do @(vif.drv_cb); while (vif.drv_cb.WREADY !== 1'b1);
      end
    end
  endtask

  task w_idle();
    vif.drv_cb.WVALID <= 0;
    if (cfg.idle_junk) begin
      vif.drv_cb.WDATA <= rand_data();
      vif.drv_cb.WSTRB <= $urandom;
    end
  endtask

  task drive_ar();
    axi_txn t;
    forever begin
      if (ar_q.size() == 0) begin
        ar_idle();
        @(vif.drv_cb);
      end else begin
        t = ar_q.pop_front();
        repeat (t.ar_dly) begin ar_idle(); @(vif.drv_cb); end
        vif.drv_cb.ARADDR  <= t.addr;
        vif.drv_cb.ARPROT  <= t.prot;
        vif.drv_cb.ARVALID <= 1;
        do @(vif.drv_cb); while (vif.drv_cb.ARREADY !== 1'b1);
      end
    end
  endtask

  task ar_idle();
    vif.drv_cb.ARVALID <= 0;
    if (cfg.idle_junk) begin
      vif.drv_cb.ARADDR <= rand_addr();
      vif.drv_cb.ARPROT <= $urandom;
    end
  endtask

  // rdy holds the value driven for the current cycle, so rdy && VALID == handshake
  task drive_b();
    bit rdy  = 0;
    int wait_n = -1;
    forever begin
      if (!cfg.rand_ready) rdy = 1;
      vif.drv_cb.BREADY <= rdy;
      @(vif.drv_cb);
      if (rdy && vif.drv_cb.BVALID === 1'b1) begin
        wr_done++;
        rdy = 0;
        wait_n = -1;
      end else if (vif.drv_cb.BVALID === 1'b1) begin
        if (wait_n < 0) wait_n = pick_bp();
        if (wait_n == 0) rdy = 1;
        else wait_n--;
      end else begin
        rdy = ($urandom_range(0, 99) < cfg.early_rdy_pct);
      end
    end
  endtask

  task drive_r();
    bit rdy  = 0;
    int wait_n = -1;
    forever begin
      if (!cfg.rand_ready) rdy = 1;
      vif.drv_cb.RREADY <= rdy;
      @(vif.drv_cb);
      if (rdy && vif.drv_cb.RVALID === 1'b1) begin
        rd_done++;
        rdy = 0;
        wait_n = -1;
      end else if (vif.drv_cb.RVALID === 1'b1) begin
        if (wait_n < 0) wait_n = pick_bp();
        if (wait_n == 0) rdy = 1;
        else wait_n--;
      end else begin
        rdy = ($urandom_range(0, 99) < cfg.early_rdy_pct);
      end
    end
  endtask

  function int pick_bp();
    int lo = (cfg.min_bp < 1) ? 1 : cfg.min_bp;
    if (cfg.max_bp == 0) return 0;
    if ($urandom_range(0, 99) < cfg.zero_bp_pct) return 0;
    if (lo > cfg.max_bp) lo = cfg.max_bp;
    return $urandom_range(lo, cfg.max_bp);
  endfunction

endclass
// ---------------- cmd_driver.sv ----------------
// drives the command port of axi_lite (master + slave)
class cmd_driver;

  axi_cfg            cfg;
  cmd_vif_t          vif;
  mailbox #(axi_txn) gen2drv;
  mailbox #(axi_txn) drv2sb;

  int n_sent, n_junk;
  bit active;

  function new(axi_cfg cfg, cmd_vif_t vif, mailbox #(axi_txn) gen2drv, mailbox #(axi_txn) drv2sb);
    this.cfg     = cfg;
    this.vif     = vif;
    this.gen2drv = gen2drv;
    this.drv2sb  = drv2sb;
  endfunction

  function bit idle();
    return !active;
  endfunction

  task run();
    clear();
    forever begin
      wait (vif.ARESETN === 1'b1);
      @(vif.drv_cb);
      fork
        main_loop();
        @(negedge vif.ARESETN);
      join_any
      disable fork;
      active = 0;
      clear();
    end
  endtask

  task clear();
    vif.cmd_start <= 0;
    vif.cmd_write <= 0;
    vif.cmd_addr  <= '0;
    vif.cmd_wdata <= '0;
    vif.cmd_wstrb <= '0;
  endtask

  task drive_idle();
    vif.drv_cb.cmd_start <= 0;
    if (cfg.idle_junk) junk_payload();
  endtask

  task junk_payload();
    vif.drv_cb.cmd_write <= $urandom;
    vif.drv_cb.cmd_addr  <= rand_addr();
    vif.drv_cb.cmd_wdata <= rand_data();
    vif.drv_cb.cmd_wstrb <= $urandom;
  endtask

  task main_loop();
    axi_txn t;
    int gap;
    drive_idle();
    forever begin
      if (!gen2drv.try_get(t)) begin
        drive_idle();
        @(vif.drv_cb);
        continue;
      end
      active = 1;
      drv2sb.put(t);

      gap = (t.kind == TXN_WRITE) ? t.aw_dly : t.ar_dly;
      repeat (gap) begin drive_idle(); @(vif.drv_cb); end
      while (vif.drv_cb.cmd_busy !== 1'b0) begin drive_idle(); @(vif.drv_cb); end

      vif.drv_cb.cmd_start <= 1;
      vif.drv_cb.cmd_write <= (t.kind == TXN_WRITE);
      vif.drv_cb.cmd_addr  <= t.addr;
      vif.drv_cb.cmd_wdata <= t.data;
      vif.drv_cb.cmd_wstrb <= t.strb;
      @(vif.drv_cb);
      n_sent++;

      // illegal: start again while busy, master has to ignore it
      if (cfg.junk_start_pct > 0 && $urandom_range(0, 99) < cfg.junk_start_pct) begin
        vif.drv_cb.cmd_start <= 1;
        junk_payload();
        n_junk++;
      end else begin
        drive_idle();
      end
      @(vif.drv_cb);

      while (vif.drv_cb.cmd_done !== 1'b1) begin drive_idle(); @(vif.drv_cb); end
      active = 0;
    end
  endtask

endclass
// ---------------- axi_monitor.sv ----------------
class axi_monitor #(type VIF = axi_vif_t);

  VIF                  vif;
  mailbox #(axi_event) subs[$];

  axi_txn aw_q[$];     // AW done, waiting for W
  axi_txn w_q[$];      // W done, waiting for AW
  axi_txn wr_q[$];     // waiting for B
  axi_txn rd_q[$];     // waiting for R

  longint      cyc;
  int unsigned next_id;
  longint      last_wr[bit [AW-1:0]];
  longint      last_b = -1, last_r = -1;
  int unsigned n_wr, n_rd, n_rst, n_orphan;

  function new(VIF vif, mailbox #(axi_event) mb1 = null, mailbox #(axi_event) mb2 = null);
    this.vif = vif;
    if (mb1 != null) subs.push_back(mb1);
    if (mb2 != null) subs.push_back(mb2);
  endfunction

  task run();
    fork
      watch_reset();
      watch_bus();
    join
  endtask

  function void send(axi_event ev);
    foreach (subs[i]) void'(subs[i].try_put(ev));
  endfunction

  function void send_txn(ev_kind_e k, axi_txn t);
    axi_event ev = new(k, t, cyc);
    send(ev);
  endfunction

  task watch_reset();
    axi_event ev;
    forever begin
      @(negedge vif.ARESETN);
      ev = new(EV_RESET, null, cyc);
      if (wr_q.size())      ev.wr_st = WS_B_PENDING;
      else if (aw_q.size()) ev.wr_st = WS_AW_ONLY;
      else if (w_q.size())  ev.wr_st = WS_W_ONLY;
      else                  ev.wr_st = WS_IDLE;
      ev.rd_st = rd_q.size() ? RS_R_PENDING : RS_IDLE;
      ev.busy  = (vif.AWVALID === 1'b1) || (vif.WVALID === 1'b1) || (vif.ARVALID === 1'b1);
      send(ev);
      aw_q.delete(); w_q.delete(); wr_q.delete(); rd_q.delete();
      last_wr.delete();
      last_b = -1;
      last_r = -1;
      n_rst++;
    end
  endtask

  task watch_bus();
    forever begin
      @(vif.mon_cb);
      cyc++;
      if (vif.mon_cb.ARESETN === 1'b1) sample();
    end
  endtask

  function void sample();
    bit aw_hs = vif.mon_cb.AWVALID === 1'b1 && vif.mon_cb.AWREADY === 1'b1;
    bit w_hs  = vif.mon_cb.WVALID  === 1'b1 && vif.mon_cb.WREADY  === 1'b1;
    bit ar_hs = vif.mon_cb.ARVALID === 1'b1 && vif.mon_cb.ARREADY === 1'b1;
    bit b_hs  = vif.mon_cb.BVALID  === 1'b1 && vif.mon_cb.BREADY  === 1'b1;
    bit r_hs  = vif.mon_cb.RVALID  === 1'b1 && vif.mon_cb.RREADY  === 1'b1;
    axi_txn commits[$];
    axi_txn t, wd;

    if (aw_hs) begin
      t = new();
      t.kind   = TXN_WRITE;
      t.addr   = vif.mon_cb.AWADDR;
      t.prot   = vif.mon_cb.AWPROT;
      t.aw_cyc = cyc;
      aw_q.push_back(t);
    end
    if (w_hs) begin
      wd = new();
      wd.data  = vif.mon_cb.WDATA;
      wd.strb  = vif.mon_cb.WSTRB;
      wd.w_cyc = cyc;
      w_q.push_back(wd);
    end
    while (aw_q.size() && w_q.size()) begin
      t  = aw_q.pop_front();
      wd = w_q.pop_front();
      t.data    = wd.data;
      t.strb    = wd.strb;
      t.w_cyc   = wd.w_cyc;
      t.req_cyc = cyc;
      commits.push_back(t);
    end

    // read before same-cycle writes: the slave returns the old value
    if (ar_hs) begin
      t = new();
      t.kind        = TXN_READ;
      t.addr        = vif.mon_cb.ARADDR;
      t.prot        = vif.mon_cb.ARPROT;
      t.req_cyc     = cyc;
      t.id          = next_id++;
      t.gap         = (last_r < 0) ? -1 : int'(cyc - last_r);
      t.wr_same_cyc = commits.size() != 0;
      t.raw_gap     = last_wr.exists(t.addr) ? int'(cyc - last_wr[t.addr]) : -1;
      foreach (commits[i]) if (commits[i].addr == t.addr) t.raw_gap = 0;
      rd_q.push_back(t);
      send_txn(EV_RD_REQ, t);
    end

    foreach (commits[i]) begin
      t = commits[i];
      t.id  = next_id++;
      t.gap = (last_b < 0) ? -1 : int'(cyc - last_b);
      last_wr[t.addr] = cyc;
      wr_q.push_back(t);
      send_txn(EV_WR_REQ, t);
    end

    if (b_hs) begin
      if (wr_q.size() == 0) begin
        t = new(); t.kind = TXN_WRITE; t.orphan = 1; n_orphan++;
      end else
        t = wr_q.pop_front();
      t.resp    = vif.mon_cb.BRESP;
      t.rsp_cyc = cyc;
      last_b    = cyc;
      n_wr++;
      send_txn(EV_WR_RSP, t);
    end

    if (r_hs) begin
      if (rd_q.size() == 0) begin
        t = new(); t.kind = TXN_READ; t.orphan = 1; n_orphan++;
      end else
        t = rd_q.pop_front();
      t.rdata   = vif.mon_cb.RDATA;
      t.resp    = vif.mon_cb.RRESP;
      t.rsp_cyc = cyc;
      last_r    = cyc;
      n_rd++;
      send_txn(EV_RD_RSP, t);
    end
  endfunction

endclass
// ---------------- cmd_monitor.sv ----------------
class cmd_monitor;

  cmd_vif_t            vif;
  mailbox #(axi_event) subs[$];

  axi_txn      pend_q[$];
  longint      cyc;
  int unsigned next_id;
  longint      last_done = -1;
  int unsigned n_cmd, n_ignored, n_rst, n_orphan;

  function new(cmd_vif_t vif, mailbox #(axi_event) mb1 = null, mailbox #(axi_event) mb2 = null);
    this.vif = vif;
    if (mb1 != null) subs.push_back(mb1);
    if (mb2 != null) subs.push_back(mb2);
  endfunction

  task run();
    fork
      watch_reset();
      watch_port();
    join
  endtask

  function void send_ev(axi_event ev);
    foreach (subs[i]) void'(subs[i].try_put(ev));
  endfunction

  function void send_txn(ev_kind_e k, axi_txn t);
    axi_event ev = new(k, t, cyc);
    send_ev(ev);
  endfunction

  task watch_reset();
    axi_event ev;
    forever begin
      @(negedge vif.ARESETN);
      ev = new(EV_RESET, null, cyc);
      ev.wr_st = WS_IDLE;
      ev.rd_st = RS_IDLE;
      if (pend_q.size()) begin
        if (pend_q[0].kind == TXN_WRITE) ev.wr_st = WS_B_PENDING;
        else                          ev.rd_st = RS_R_PENDING;
      end
      ev.busy = (vif.cmd_busy === 1'b1);
      send_ev(ev);
      pend_q.delete();
      last_done = -1;
      n_rst++;
    end
  endtask

  task watch_port();
    forever begin
      @(vif.mon_cb);
      cyc++;
      if (vif.mon_cb.ARESETN === 1'b1) sample();
    end
  endtask

  function void sample();
    axi_txn t;
    bit start = vif.mon_cb.cmd_start === 1'b1;
    bit busy  = vif.mon_cb.cmd_busy  === 1'b1;

    if (vif.mon_cb.cmd_done === 1'b1) begin
      if (pend_q.size() == 0) begin
        t = new(); t.kind = TXN_WRITE; t.orphan = 1; n_orphan++;
      end else
        t = pend_q.pop_front();
      t.resp    = vif.mon_cb.cmd_resp;
      t.rdata   = vif.mon_cb.cmd_rdata;
      t.rsp_cyc = cyc;
      last_done = cyc;
      send_txn(t.kind == TXN_WRITE ? EV_WR_RSP : EV_RD_RSP, t);
    end

    if (start && !busy) begin
      t = new();
      t.kind    = (vif.mon_cb.cmd_write === 1'b1) ? TXN_WRITE : TXN_READ;
      t.addr    = vif.mon_cb.cmd_addr;
      t.data    = vif.mon_cb.cmd_wdata;
      t.strb    = vif.mon_cb.cmd_wstrb;
      t.prot    = 0;
      t.req_cyc = cyc;
      t.id      = next_id++;
      t.gap     = (last_done < 0) ? -1 : int'(cyc - last_done);
      pend_q.push_back(t);
      n_cmd++;
      send_txn(t.kind == TXN_WRITE ? EV_WR_REQ : EV_RD_REQ, t);
    end else if (start && busy) begin
      n_ignored++;
      if (pend_q.size()) pend_q[0].junk_seen = 1;
    end
  endfunction

endclass
// ---------------- agents.sv ----------------
class axi_agent;

  axi_driver  drv;
  axi_monitor #(axi_vif_t) mon;

  function new(axi_cfg cfg, axi_vif_t vif,
               mailbox #(axi_txn) gen2drv, mailbox #(axi_txn) drv2sb,
               mailbox #(axi_event) mon2sb, mailbox #(axi_event) mon2cov);
    drv = new(cfg, vif, gen2drv, drv2sb);
    mon = new(vif, mon2sb, mon2cov);
  endfunction

  task run();
    fork
      drv.run();
      mon.run();
    join_none
  endtask

endclass


class cmd_agent;

  cmd_driver  drv;
  cmd_monitor mon;

  function new(axi_cfg cfg, cmd_vif_t vif,
               mailbox #(axi_txn) gen2drv, mailbox #(axi_txn) drv2sb,
               mailbox #(axi_event) mon2sb, mailbox #(axi_event) mon2cov);
    drv = new(cfg, vif, gen2drv, drv2sb);
    mon = new(vif, mon2sb, mon2cov);
  endfunction

  task run();
    fork
      drv.run();
      mon.run();
    join_none
  endtask

endclass
// ---------------- slave_bfm.sv ----------------
// TB AXI4-Lite slave used to check the master against different slave behaviour:
// random READY delays, random B/R latency, OKAY / SLVERR / DECERR responses
class slave_bfm;

  axi_cfg   cfg;
  slv_vif_t vif;

  bit [DW-1:0] mem [bit [AW-1:0]];
  bit [AW-1:0] aw_q[$], ar_q[$];
  bit [DW-1:0] wd_q[$];
  bit [SW-1:0] ws_q[$];

  int unsigned n_wr, n_rd, n_slverr, n_decerr;

  function new(axi_cfg cfg, slv_vif_t vif);
    this.cfg = cfg;
    this.vif = vif;
  endfunction

  task run();
    clear();
    forever begin
      wait (vif.ARESETN === 1'b1);
      fork
        aw_ch();
        w_ch();
        b_ch();
        ar_ch();
        r_ch();
        @(negedge vif.ARESETN);
      join_any
      disable fork;
      clear();
      aw_q.delete(); wd_q.delete(); ws_q.delete(); ar_q.delete();
      mem.delete();
    end
  endtask

  task clear();
    vif.AWREADY <= 0;
    vif.WREADY  <= 0;
    vif.ARREADY <= 0;
    vif.BVALID  <= 0;
    vif.BRESP   <= 0;
    vif.RVALID  <= 0;
    vif.RRESP   <= 0;
    vif.RDATA   <= '0;
  endtask

  function int pick(int max_d);
    if (max_d <= 0) return 0;
    if ($urandom_range(0, 99) < cfg.zero_bp_pct) return 0;
    return $urandom_range(1, max_d);
  endfunction

  function bit [1:0] pick_resp();
    int r = $urandom_range(0, 99);
    if (r < cfg.slv_err_pct)                   return 2'b10;
    if (r < cfg.slv_err_pct + cfg.slv_dec_pct) return 2'b11;
    return 2'b00;
  endfunction

  task aw_ch();
    bit rdy = 0;
    int wait_n = -1;
    forever begin
      vif.slv_cb.AWREADY <= rdy;
      @(vif.slv_cb);
      if (rdy && vif.slv_cb.AWVALID === 1'b1) begin
        aw_q.push_back(vif.slv_cb.AWADDR);
        rdy = 0;
        wait_n = -1;
      end else if (aw_q.size() != 0) begin
        rdy = 0;
      end else if (vif.slv_cb.AWVALID === 1'b1) begin
        if (wait_n < 0) wait_n = pick(cfg.slv_max_rdy);
        if (wait_n == 0) rdy = 1;
        else wait_n--;
      end else begin
        rdy = ($urandom_range(0, 99) < cfg.early_rdy_pct);
      end
    end
  endtask

  task w_ch();
    bit rdy = 0;
    int wait_n = -1;
    forever begin
      vif.slv_cb.WREADY <= rdy;
      @(vif.slv_cb);
      if (rdy && vif.slv_cb.WVALID === 1'b1) begin
        wd_q.push_back(vif.slv_cb.WDATA);
        ws_q.push_back(vif.slv_cb.WSTRB);
        rdy = 0;
        wait_n = -1;
      end else if (wd_q.size() != 0) begin
        rdy = 0;
      end else if (vif.slv_cb.WVALID === 1'b1) begin
        if (wait_n < 0) wait_n = pick(cfg.slv_max_rdy);
        if (wait_n == 0) rdy = 1;
        else wait_n--;
      end else begin
        rdy = ($urandom_range(0, 99) < cfg.early_rdy_pct);
      end
    end
  endtask

  task b_ch();
    bit [AW-1:0] a;
    bit [DW-1:0] d;
    bit [SW-1:0] s;
    bit [1:0]    resp;
    forever begin
      vif.slv_cb.BVALID <= 0;
      if (aw_q.size() && wd_q.size()) begin
        a = aw_q.pop_front();
        d = wd_q.pop_front();
        s = ws_q.pop_front();
        resp = pick_resp();
        if (resp == 2'b00) begin
          if (!mem.exists(a)) mem[a] = '0;
          for (int b = 0; b < SW; b++)
            if (s[b]) mem[a][b*8 +: 8] = d[b*8 +: 8];
        end
        if (resp == 2'b10) n_slverr++;
        if (resp == 2'b11) n_decerr++;
        n_wr++;
        repeat (pick(cfg.slv_max_lat)) @(vif.slv_cb);
        vif.slv_cb.BRESP  <= resp;
        vif.slv_cb.BVALID <= 1;
        do @(vif.slv_cb); while (vif.slv_cb.BREADY !== 1'b1);
      end else begin
        @(vif.slv_cb);
        #0;   // let the AW/W/AR threads store this edge's handshake first
      end
    end
  endtask

  task ar_ch();
    bit rdy = 0;
    int wait_n = -1;
    forever begin
      vif.slv_cb.ARREADY <= rdy;
      @(vif.slv_cb);
      if (rdy && vif.slv_cb.ARVALID === 1'b1) begin
        ar_q.push_back(vif.slv_cb.ARADDR);
        rdy = 0;
        wait_n = -1;
      end else if (ar_q.size() != 0) begin
        rdy = 0;
      end else if (vif.slv_cb.ARVALID === 1'b1) begin
        if (wait_n < 0) wait_n = pick(cfg.slv_max_rdy);
        if (wait_n == 0) rdy = 1;
        else wait_n--;
      end else begin
        rdy = ($urandom_range(0, 99) < cfg.early_rdy_pct);
      end
    end
  endtask

  task r_ch();
    bit [AW-1:0] a;
    bit [1:0]    resp;
    bit [DW-1:0] d;
    forever begin
      vif.slv_cb.RVALID <= 0;
      if (ar_q.size()) begin
        a = ar_q.pop_front();
        resp = pick_resp();
        if (resp == 2'b00) d = mem.exists(a) ? mem[a] : rand_data();
        else               d = rand_data();     // data is junk on an error
        if (resp == 2'b10) n_slverr++;
        if (resp == 2'b11) n_decerr++;
        n_rd++;
        repeat (pick(cfg.slv_max_lat)) @(vif.slv_cb);
        vif.slv_cb.RDATA  <= d;
        vif.slv_cb.RRESP  <= resp;
        vif.slv_cb.RVALID <= 1;
        do @(vif.slv_cb); while (vif.slv_cb.RREADY !== 1'b1);
      end else begin
        @(vif.slv_cb);
        #0;   // let the AW/W/AR threads store this edge's handshake first
      end
    end
  endtask

endclass
// ---------------- scoreboard.sv ----------------
class exp_item;
  axi_txn      tr;
  bit [1:0]    resp;
  bit [DW-1:0] data;
  int unsigned num;
endclass


class scoreboard;

  string               name;
  bit                  chk_prot = 1;
  ref_model            model;
  mailbox #(axi_txn)   drv2sb;
  mailbox #(axi_event) mon2sb;

  axi_txn  sent_wr[$], sent_rd[$];
  exp_item exp_wr[$],  exp_rd[$];

  int unsigned wr_pass, wr_fail, rd_pass, rd_fail;
  int unsigned req_ok, req_bad, extra_req, extra_rsp, missing, flushed, resets;
  int unsigned n_okay, n_slverr;
  int unsigned errors;
  int unsigned num;
  int unsigned max_print = 20;

  function new(string name, mailbox #(axi_txn) drv2sb, mailbox #(axi_event) mon2sb);
    this.name   = name;
    this.drv2sb = drv2sb;
    this.mon2sb = mon2sb;
    model = new();
  endfunction

  function int unsigned pending();
    return sent_wr.size() + sent_rd.size() + exp_wr.size() + exp_rd.size();
  endfunction

  function int unsigned checked();
    return wr_pass + wr_fail + rd_pass + rd_fail;
  endfunction

  function void fail(string what, string msg);
    errors++;
    if (errors <= max_print)
      $error("[%0t] %s %s: %s", $time, name, what, msg);
    else if (errors == max_print + 1)
      $display("[%0t] %s: more errors, not printing them", $time, name);
  endfunction

  task run();
    fork
      get_sent();
      get_events();
    join
  endtask

  task get_sent();
    axi_txn t;
    forever begin
      drv2sb.get(t);
      if (t.kind == TXN_WRITE) sent_wr.push_back(t);
      else                  sent_rd.push_back(t);
    end
  endtask

  task get_events();
    axi_event ev;
    forever begin
      mon2sb.get(ev);
      case (ev.kind)
        EV_RESET:  do_reset();
        EV_WR_REQ: do_req(ev.tr, sent_wr, exp_wr);
        EV_RD_REQ: do_req(ev.tr, sent_rd, exp_rd);
        EV_WR_RSP: do_wr_rsp(ev.tr);
        EV_RD_RSP: do_rd_rsp(ev.tr);
      endcase
    end
  endtask

  function void do_reset();
    flushed += pending();
    sent_wr.delete(); sent_rd.delete();
    exp_wr.delete();  exp_rd.delete();
    model.reset();
    resets++;
  endfunction

  // predict when the slave accepts the request, compare when the response comes back
  function void do_req(axi_txn obs, ref axi_txn sent[$], ref exp_item exp_q[$]);
    exp_item e = new();
    axi_txn  s;

    if (sent.size() == 0) begin
      extra_req++;
      fail("EXTRA_REQ", $sformatf("not sent by the driver: %s", obs.to_str()));
    end else begin
      s = sent.pop_front();
      if (s.same_req(obs, chk_prot)) req_ok++;
      else begin
        req_bad++;
        fail("REQ_MISMATCH", $sformatf("sent %s addr=%0h data=%0h strb=%0h, bus had %s",
                                       s.kind.name(), s.addr, s.data, s.strb, obs.to_str()));
      end
    end

    e.tr  = obs;
    e.num = ++num;
    if (obs.kind == TXN_WRITE) e.resp = model.write(obs.addr, obs.data, obs.strb);
    else                    e.resp = model.read(obs.addr, e.data);
    exp_q.push_back(e);
  endfunction

  function void do_wr_rsp(axi_txn obs);
    exp_item e;
    if (exp_wr.size() == 0) begin
      extra_rsp++;
      fail("EXTRA_BRESP", $sformatf("BRESP=%s with no write outstanding", resp_str(obs.resp)));
      return;
    end
    e = exp_wr.pop_front();
    assert (e.tr == obs)
      else fail("B_ORDER", $sformatf("got response for #%0d, oldest is #%0d", obs.id, e.tr.id));
    assert (obs.resp === e.resp)
      wr_pass++;
    else begin
      wr_fail++;
      fail("BRESP_MISMATCH", $sformatf("txn %0d %s exp=%s act=%s",
                                       e.num, obs.to_str(), resp_str(e.resp), resp_str(obs.resp)));
    end
    count(obs.resp);
  endfunction

  function void do_rd_rsp(axi_txn obs);
    exp_item e;
    if (exp_rd.size() == 0) begin
      extra_rsp++;
      fail("EXTRA_RRESP", $sformatf("RRESP=%s RDATA=%0h with no read outstanding",
                                    resp_str(obs.resp), obs.rdata));
      return;
    end
    e = exp_rd.pop_front();
    assert (e.tr == obs)
      else fail("R_ORDER", $sformatf("got response for #%0d, oldest is #%0d", obs.id, e.tr.id));
    assert (obs.resp === e.resp && obs.rdata === e.data)
      rd_pass++;
    else begin
      rd_fail++;
      fail("RDATA_MISMATCH", $sformatf("txn %0d %s exp data=%0h resp=%s act data=%0h resp=%s",
                                       e.num, obs.to_str(), e.data, resp_str(e.resp),
                                       obs.rdata, resp_str(obs.resp)));
    end
    count(obs.resp);
  endfunction

  function void count(bit [1:0] r);
    if (r == OKAY)   n_okay++;
    if (r == SLVERR) n_slverr++;
  endfunction

  function void check_end();
    foreach (sent_wr[i]) fail("MISSING", $sformatf("write to %0h never reached the bus", sent_wr[i].addr));
    foreach (sent_rd[i]) fail("MISSING", $sformatf("read of %0h never reached the bus", sent_rd[i].addr));
    foreach (exp_wr[i])  fail("NO_BRESP", exp_wr[i].tr.to_str());
    foreach (exp_rd[i])  fail("NO_RRESP", exp_rd[i].tr.to_str());
    missing = pending();
  endfunction

  function void report();
    check_end();
    $display("---- scoreboard %s ----", name);
    $display("  writes    : %0d pass, %0d fail", wr_pass, wr_fail);
    $display("  reads     : %0d pass, %0d fail", rd_pass, rd_fail);
    $display("  responses : %0d OKAY, %0d SLVERR", n_okay, n_slverr);
    $display("  requests  : %0d ok, %0d mismatch, %0d extra", req_ok, req_bad, extra_req);
    $display("  extra rsp : %0d, missing: %0d", extra_rsp, missing);
    $display("  resets    : %0d (%0d in-flight dropped)", resets, flushed);
    $display("  errors    : %0d", errors);
  endfunction

endclass
// ---------------- coverage.sv ----------------
class axi_coverage;

  string               name;
  mailbox #(axi_event) mon2cov;

  // write
  addr_cov_e   wr_acls;
  int unsigned wr_idx;
  bit          wr_legal;
  int unsigned wr_off;
  strb_cov_e   wr_scls;
  data_cov_e   wr_dcls;
  bit [1:0]    wr_resp;
  bit [2:0]    wr_prot;
  aw_w_order_e wr_order;
  int          wr_skew, wr_blat, wr_gap;
  int unsigned lane;
  // read
  addr_cov_e   rd_acls;
  int unsigned rd_idx;
  bit          rd_legal;
  int unsigned rd_off;
  data_cov_e   rd_dcls;
  bit [1:0]    rd_resp;
  bit [2:0]    rd_prot;
  int          rd_rlat, rd_gap, rd_wr_gap;
  bit          rd_coll;
  // reset
  wr_state_e   rst_wr;
  rd_state_e   rst_rd;
  bit          rst_valid;

  int unsigned n_wr_sampled, n_rd_sampled, n_rst_sampled;

  covergroup cg_write;
    option.per_instance = 1;
    option.name         = "cg_write";
    cp_addr  : coverpoint wr_acls;
    cp_idx   : coverpoint wr_idx iff (wr_legal) { bins reg_idx[] = {[0:NREGS-1]}; }
    cp_off   : coverpoint wr_off iff (wr_acls == AC_MISALIGNED_IN) { bins off[] = {[1:BYTES-1]}; }
    cp_strb  : coverpoint wr_scls;
    cp_data  : coverpoint wr_dcls;
    cp_resp  : coverpoint wr_resp { bins okay = {OKAY}; bins slverr = {SLVERR}; }
    cp_prot  : coverpoint wr_prot;
    cp_order : coverpoint wr_order;
    cp_skew  : coverpoint wr_skew { bins same = {0}; bins one = {1}; bins few = {[2:4]}; bins many = {[5:$]}; }
    cp_blat  : coverpoint wr_blat { bins immediate = {1}; bins short_bp = {[2:4]}; bins long_bp = {[5:$]}; }
    cp_gap   : coverpoint wr_gap  { bins back2back = {1}; bins short_gap = {[2:4]}; bins long_gap = {[5:$]}; }

    x_addr_strb : cross cp_addr, cp_strb;
    x_addr_resp : cross cp_addr, cp_resp {
      ignore_bins legal_err  = binsof(cp_addr) intersect {AC_FIRST, AC_MID, AC_LAST} &&
                               binsof(cp_resp.slverr);
      ignore_bins illegal_ok = binsof(cp_addr) intersect {AC_MISALIGNED_IN, AC_MISALIGNED_OOR,
                                                          AC_OOR_EDGE, AC_OOR_HIGH, AC_ADDR_MAX} &&
                               binsof(cp_resp.okay);
    }
    x_order_blat : cross cp_order, cp_blat;
  endgroup

  covergroup cg_lane;
    option.per_instance = 1;
    option.name         = "cg_lane";
    cp_lane : coverpoint lane { bins byte_lane[] = {[0:BYTES-1]}; }
  endgroup

  covergroup cg_read;
    option.per_instance = 1;
    option.name         = "cg_read";
    cp_addr  : coverpoint rd_acls;
    cp_idx   : coverpoint rd_idx iff (rd_legal) { bins reg_idx[] = {[0:NREGS-1]}; }
    cp_off   : coverpoint rd_off iff (rd_acls == AC_MISALIGNED_IN) { bins off[] = {[1:BYTES-1]}; }
    cp_resp  : coverpoint rd_resp { bins okay = {OKAY}; bins slverr = {SLVERR}; }
    cp_prot  : coverpoint rd_prot;
    cp_data  : coverpoint rd_dcls iff (rd_resp == OKAY);
    cp_rlat  : coverpoint rd_rlat { bins immediate = {1}; bins short_bp = {[2:4]}; bins long_bp = {[5:$]}; }
    cp_gap   : coverpoint rd_gap  { bins back2back = {1}; bins short_gap = {[2:4]}; bins long_gap = {[5:$]}; }
    cp_rawg  : coverpoint rd_wr_gap iff (rd_legal) {
      bins never_written = {-1};
      bins same_cycle    = {0};
      bins next_cycle    = {1};
      bins near          = {[2:8]};
      bins far           = {[9:$]};
    }
    cp_coll  : coverpoint rd_coll { bins no_write = {0}; bins concurrent_write = {1}; }

    x_addr_resp : cross cp_addr, cp_resp {
      ignore_bins legal_err  = binsof(cp_addr) intersect {AC_FIRST, AC_MID, AC_LAST} &&
                               binsof(cp_resp.slverr);
      ignore_bins illegal_ok = binsof(cp_addr) intersect {AC_MISALIGNED_IN, AC_MISALIGNED_OOR,
                                                          AC_OOR_EDGE, AC_OOR_HIGH, AC_ADDR_MAX} &&
                               binsof(cp_resp.okay);
    }
    x_rlat_coll : cross cp_rlat, cp_coll;
  endgroup

  covergroup cg_reset;
    option.per_instance = 1;
    option.name         = "cg_reset";
    cp_wr    : coverpoint rst_wr;
    cp_rd    : coverpoint rst_rd;
    cp_valid : coverpoint rst_valid;
    x_wr_rd  : cross cp_wr, cp_rd;
  endgroup

  function new(string name, mailbox #(axi_event) mon2cov);
    this.name    = name;
    this.mon2cov = mon2cov;
    cg_write = new();
    cg_lane  = new();
    cg_read  = new();
    cg_reset = new();
  endfunction

  task run();
    axi_event ev;
    forever begin
      mon2cov.get(ev);
      case (ev.kind)
        EV_WR_RSP: if (!ev.tr.orphan) sample_write(ev.tr);
        EV_RD_RSP: if (!ev.tr.orphan) sample_read(ev.tr);
        EV_RESET:  sample_reset(ev);
        default: ;
      endcase
    end
  endtask

  function void sample_write(axi_txn t);
    wr_acls  = addr_class(t.addr);
    wr_legal = wr_acls inside {AC_FIRST, AC_MID, AC_LAST};
    wr_idx   = t.addr >> ADDR_LSB;
    wr_off   = t.addr[ADDR_LSB-1:0];
    wr_scls  = strb_class(t.strb);
    wr_dcls  = data_class(t.data);
    wr_resp  = t.resp;
    wr_prot  = t.prot;
    if (t.aw_cyc < t.w_cyc)      wr_order = ORD_AW_FIRST;
    else if (t.aw_cyc > t.w_cyc) wr_order = ORD_W_FIRST;
    else                         wr_order = ORD_SAME_CYCLE;
    wr_skew = (t.aw_cyc > t.w_cyc) ? int'(t.aw_cyc - t.w_cyc) : int'(t.w_cyc - t.aw_cyc);
    wr_blat = int'(t.rsp_cyc - t.req_cyc);
    wr_gap  = t.gap;
    cg_write.sample();
    if (wr_legal)
      for (int b = 0; b < BYTES; b++)
        if (t.strb[b]) begin
          lane = b;
          cg_lane.sample();
        end
    n_wr_sampled++;
  endfunction

  function void sample_read(axi_txn t);
    rd_acls   = addr_class(t.addr);
    rd_legal  = rd_acls inside {AC_FIRST, AC_MID, AC_LAST};
    rd_idx    = t.addr >> ADDR_LSB;
    rd_off    = t.addr[ADDR_LSB-1:0];
    rd_dcls   = data_class(t.rdata);
    rd_resp   = t.resp;
    rd_prot   = t.prot;
    rd_rlat   = int'(t.rsp_cyc - t.req_cyc);
    rd_gap    = t.gap;
    rd_wr_gap = t.raw_gap;
    rd_coll   = t.wr_same_cyc;
    cg_read.sample();
    n_rd_sampled++;
  endfunction

  function void sample_reset(axi_event ev);
    rst_wr    = ev.wr_st;
    rst_rd    = ev.rd_st;
    rst_valid = ev.busy;
    cg_reset.sample();
    n_rst_sampled++;
  endfunction

  function void report();
    $display("--------------------------------------------------------------------");
    $display(" FUNCTIONAL COVERAGE %s  (samples: %0d wr, %0d rd, %0d reset)",
             name, n_wr_sampled, n_rd_sampled, n_rst_sampled);
    $display("   cg_write : %6.2f %%", cg_write.get_inst_coverage());
    $display("   cg_lane  : %6.2f %%", cg_lane.get_inst_coverage());
    $display("   cg_read  : %6.2f %%", cg_read.get_inst_coverage());
    $display("   cg_reset : %6.2f %%", cg_reset.get_inst_coverage());
`ifndef NO_COV_DETAIL
    $display("     cg_write.cp_addr      : %6.2f %%", cg_write.cp_addr.get_inst_coverage());
    $display("     cg_write.cp_idx       : %6.2f %%", cg_write.cp_idx.get_inst_coverage());
    $display("     cg_write.cp_off       : %6.2f %%", cg_write.cp_off.get_inst_coverage());
    $display("     cg_write.cp_strb      : %6.2f %%", cg_write.cp_strb.get_inst_coverage());
    $display("     cg_write.cp_data      : %6.2f %%", cg_write.cp_data.get_inst_coverage());
    $display("     cg_write.cp_resp      : %6.2f %%", cg_write.cp_resp.get_inst_coverage());
    $display("     cg_write.cp_prot      : %6.2f %%", cg_write.cp_prot.get_inst_coverage());
    $display("     cg_write.cp_order     : %6.2f %%", cg_write.cp_order.get_inst_coverage());
    $display("     cg_write.cp_skew      : %6.2f %%", cg_write.cp_skew.get_inst_coverage());
    $display("     cg_write.cp_blat      : %6.2f %%", cg_write.cp_blat.get_inst_coverage());
    $display("     cg_write.cp_gap       : %6.2f %%", cg_write.cp_gap.get_inst_coverage());
    $display("     cg_write.x_addr_strb  : %6.2f %%", cg_write.x_addr_strb.get_inst_coverage());
    $display("     cg_write.x_addr_resp  : %6.2f %%", cg_write.x_addr_resp.get_inst_coverage());
    $display("     cg_write.x_order_blat : %6.2f %%", cg_write.x_order_blat.get_inst_coverage());
    $display("     cg_lane.cp_lane       : %6.2f %%", cg_lane.cp_lane.get_inst_coverage());
    $display("     cg_read.cp_addr       : %6.2f %%", cg_read.cp_addr.get_inst_coverage());
    $display("     cg_read.cp_idx        : %6.2f %%", cg_read.cp_idx.get_inst_coverage());
    $display("     cg_read.cp_off        : %6.2f %%", cg_read.cp_off.get_inst_coverage());
    $display("     cg_read.cp_resp       : %6.2f %%", cg_read.cp_resp.get_inst_coverage());
    $display("     cg_read.cp_prot       : %6.2f %%", cg_read.cp_prot.get_inst_coverage());
    $display("     cg_read.cp_data       : %6.2f %%", cg_read.cp_data.get_inst_coverage());
    $display("     cg_read.cp_rlat       : %6.2f %%", cg_read.cp_rlat.get_inst_coverage());
    $display("     cg_read.cp_gap        : %6.2f %%", cg_read.cp_gap.get_inst_coverage());
    $display("     cg_read.cp_rawg       : %6.2f %%", cg_read.cp_rawg.get_inst_coverage());
    $display("     cg_read.cp_coll       : %6.2f %%", cg_read.cp_coll.get_inst_coverage());
    $display("     cg_read.x_addr_resp   : %6.2f %%", cg_read.x_addr_resp.get_inst_coverage());
    $display("     cg_read.x_rlat_coll   : %6.2f %%", cg_read.x_rlat_coll.get_inst_coverage());
    $display("     cg_reset.cp_wr        : %6.2f %%", cg_reset.cp_wr.get_inst_coverage());
    $display("     cg_reset.cp_rd        : %6.2f %%", cg_reset.cp_rd.get_inst_coverage());
    $display("     cg_reset.cp_valid     : %6.2f %%", cg_reset.cp_valid.get_inst_coverage());
    $display("     cg_reset.x_wr_rd      : %6.2f %%", cg_reset.x_wr_rd.get_inst_coverage());
`endif
    $display("--------------------------------------------------------------------");
  endfunction

endclass


class cmd_coverage;

  string               name;
  mailbox #(axi_event) mon2cov;

  kind_e       kind;
  addr_cov_e   acls;
  strb_cov_e   scls;
  data_cov_e   dcls;
  bit [1:0]    resp;
  int          gap;
  bit          junk;
  bit          rst_busy;
  int unsigned n_sampled, n_rst_sampled;

  covergroup cg_cmd;
    option.per_instance = 1;
    option.name         = "cg_cmd";
    cp_kind : coverpoint kind;
    cp_addr : coverpoint acls;
    cp_resp : coverpoint resp { bins okay = {OKAY}; bins slverr = {SLVERR}; }
    cp_strb : coverpoint scls iff (kind == TXN_WRITE);
    cp_data : coverpoint dcls;
    cp_gap  : coverpoint gap { bins back2back = {1}; bins short_gap = {[2:4]}; bins long_gap = {[5:$]}; }
    cp_junk : coverpoint junk { bins clean = {0}; bins start_while_busy = {1}; }
    x_kind_addr : cross cp_kind, cp_addr;
    x_kind_resp : cross cp_kind, cp_resp;
    x_kind_junk : cross cp_kind, cp_junk;
  endgroup

  covergroup cg_cmd_reset;
    option.per_instance = 1;
    option.name         = "cg_cmd_reset";
    cp_busy : coverpoint rst_busy { bins idle = {0}; bins busy = {1}; }
  endgroup

  function new(string name, mailbox #(axi_event) mon2cov);
    this.name    = name;
    this.mon2cov = mon2cov;
    cg_cmd       = new();
    cg_cmd_reset = new();
  endfunction

  task run();
    axi_event ev;
    forever begin
      mon2cov.get(ev);
      if ((ev.kind == EV_WR_RSP || ev.kind == EV_RD_RSP) && !ev.tr.orphan) begin
        kind = ev.tr.kind;
        acls = addr_class(ev.tr.addr);
        scls = strb_class(ev.tr.strb);
        dcls = (kind == TXN_WRITE) ? data_class(ev.tr.data) : data_class(ev.tr.rdata);
        resp = ev.tr.resp;
        gap  = ev.tr.gap;
        junk = ev.tr.junk_seen;
        cg_cmd.sample();
        n_sampled++;
      end else if (ev.kind == EV_RESET) begin
        rst_busy = ev.busy;
        cg_cmd_reset.sample();
        n_rst_sampled++;
      end
    end
  endtask

  function void report();
    $display("--------------------------------------------------------------------");
    $display(" FUNCTIONAL COVERAGE %s  (samples: %0d cmd, %0d reset)", name, n_sampled, n_rst_sampled);
    $display("   cg_cmd       : %6.2f %%", cg_cmd.get_inst_coverage());
    $display("   cg_cmd_reset : %6.2f %%", cg_cmd_reset.get_inst_coverage());
`ifndef NO_COV_DETAIL
    $display("     cg_cmd.cp_kind      : %6.2f %%", cg_cmd.cp_kind.get_inst_coverage());
    $display("     cg_cmd.cp_addr      : %6.2f %%", cg_cmd.cp_addr.get_inst_coverage());
    $display("     cg_cmd.cp_resp      : %6.2f %%", cg_cmd.cp_resp.get_inst_coverage());
    $display("     cg_cmd.cp_strb      : %6.2f %%", cg_cmd.cp_strb.get_inst_coverage());
    $display("     cg_cmd.cp_data      : %6.2f %%", cg_cmd.cp_data.get_inst_coverage());
    $display("     cg_cmd.cp_gap       : %6.2f %%", cg_cmd.cp_gap.get_inst_coverage());
    $display("     cg_cmd.cp_junk      : %6.2f %%", cg_cmd.cp_junk.get_inst_coverage());
    $display("     cg_cmd.x_kind_addr  : %6.2f %%", cg_cmd.x_kind_addr.get_inst_coverage());
    $display("     cg_cmd.x_kind_resp  : %6.2f %%", cg_cmd.x_kind_resp.get_inst_coverage());
    $display("     cg_cmd.x_kind_junk  : %6.2f %%", cg_cmd.x_kind_junk.get_inst_coverage());
    $display("     cg_cmd_reset.cp_busy: %6.2f %%", cg_cmd_reset.cp_busy.get_inst_coverage());
`endif
    $display("--------------------------------------------------------------------");
  endfunction

endclass
// ---------------- compat.sv ----------------
// master <-> slave compatibility: every command must turn into the matching
// bus transfer, and the slave's response must come back on the command port unchanged
class compat_item;
  axi_txn cmd;
  axi_txn bus;
endclass


class compat_cov;

  string       name;
  kind_e       kind;
  bit [1:0]    resp;
  int          aw_wait, w_wait, ar_wait, rsp_wait;
  aw_w_order_e order;
  int unsigned n_sampled;

  covergroup cg_compat;
    option.per_instance = 1;
    option.name         = "cg_compat";
    cp_kind     : coverpoint kind;
    cp_resp     : coverpoint resp { bins okay = {2'b00}; bins slverr = {2'b10}; bins decerr = {2'b11}; }
    cp_aw_wait  : coverpoint aw_wait iff (kind == TXN_WRITE) { bins none = {0}; bins short_w = {[1:2]}; bins long_w = {[3:$]}; }
    cp_w_wait   : coverpoint w_wait  iff (kind == TXN_WRITE) { bins none = {0}; bins short_w = {[1:2]}; bins long_w = {[3:$]}; }
    cp_ar_wait  : coverpoint ar_wait iff (kind == TXN_READ)  { bins none = {0}; bins short_w = {[1:2]}; bins long_w = {[3:$]}; }
    cp_order    : coverpoint order   iff (kind == TXN_WRITE);
    cp_rsp_wait : coverpoint rsp_wait { bins immediate = {1}; bins short_w = {[2:3]}; bins long_w = {[4:$]}; }
    x_kind_resp : cross cp_kind, cp_resp;
    x_kind_rsp_wait : cross cp_kind, cp_rsp_wait;
    x_aw_w_wait : cross cp_aw_wait, cp_w_wait;
  endgroup

  function new(string name);
    this.name = name;
    cg_compat = new();
  endfunction

  function void sample(compat_item it);
    kind     = it.cmd.kind;
    resp     = it.bus.resp;
    rsp_wait = int'(it.bus.rsp_cyc - it.bus.req_cyc);
    if (kind == TXN_WRITE) begin
      aw_wait = int'(it.bus.aw_cyc - it.cmd.req_cyc - 1);
      w_wait  = int'(it.bus.w_cyc  - it.cmd.req_cyc - 1);
      if (it.bus.aw_cyc < it.bus.w_cyc)      order = ORD_AW_FIRST;
      else if (it.bus.aw_cyc > it.bus.w_cyc) order = ORD_W_FIRST;
      else                                   order = ORD_SAME_CYCLE;
    end else begin
      ar_wait = int'(it.bus.req_cyc - it.cmd.req_cyc - 1);
    end
    cg_compat.sample();
    n_sampled++;
  endfunction

  function void report();
    $display("--------------------------------------------------------------------");
    $display(" FUNCTIONAL COVERAGE %s  (samples: %0d)", name, n_sampled);
    $display("   cg_compat : %6.2f %%", cg_compat.get_inst_coverage());
`ifndef NO_COV_DETAIL
    $display("     cg_compat.cp_kind         : %6.2f %%", cg_compat.cp_kind.get_inst_coverage());
    $display("     cg_compat.cp_resp         : %6.2f %%", cg_compat.cp_resp.get_inst_coverage());
    $display("     cg_compat.cp_aw_wait      : %6.2f %%", cg_compat.cp_aw_wait.get_inst_coverage());
    $display("     cg_compat.cp_w_wait       : %6.2f %%", cg_compat.cp_w_wait.get_inst_coverage());
    $display("     cg_compat.cp_ar_wait      : %6.2f %%", cg_compat.cp_ar_wait.get_inst_coverage());
    $display("     cg_compat.cp_order        : %6.2f %%", cg_compat.cp_order.get_inst_coverage());
    $display("     cg_compat.cp_rsp_wait     : %6.2f %%", cg_compat.cp_rsp_wait.get_inst_coverage());
    $display("     cg_compat.x_kind_resp     : %6.2f %%", cg_compat.x_kind_resp.get_inst_coverage());
    $display("     cg_compat.x_kind_rsp_wait : %6.2f %%", cg_compat.x_kind_rsp_wait.get_inst_coverage());
    $display("     cg_compat.x_aw_w_wait     : %6.2f %%", cg_compat.x_aw_w_wait.get_inst_coverage());
`endif
    $display("--------------------------------------------------------------------");
  endfunction

endclass


class compat_sb;

  string               name;
  mailbox #(axi_event) cmd_mb;
  mailbox #(axi_event) bus_mb;
  mailbox #(axi_txn)   sent_mb;    // optional: what the cmd driver issued
  compat_cov           cov;

  axi_txn     sent_q[$];
  axi_txn     cmd_q[$];     // command accepted, nothing on the bus yet
  compat_item fly_q[$];     // on the bus, waiting for B/R
  compat_item done_q[$];    // slave answered, waiting for cmd_done

  int unsigned pass, fail, errors, flushed;
  int unsigned max_print = 20;

  function new(string name, mailbox #(axi_event) cmd_mb, mailbox #(axi_event) bus_mb,
               mailbox #(axi_txn) sent_mb = null, compat_cov cov = null);
    this.name    = name;
    this.cmd_mb  = cmd_mb;
    this.bus_mb  = bus_mb;
    this.sent_mb = sent_mb;
    this.cov     = cov;
  endfunction

  function int unsigned pending();
    return sent_q.size() + cmd_q.size() + fly_q.size() + done_q.size();
  endfunction

  function void err(string what, string msg);
    errors++;
    if (errors <= max_print)
      $error("[%0t] %s %s: %s", $time, name, what, msg);
  endfunction

  task run();
    fork
      cmd_loop();
      bus_loop();
      if (sent_mb != null) sent_loop();
    join
  endtask

  task sent_loop();
    axi_txn t;
    forever begin
      sent_mb.get(t);
      sent_q.push_back(t);
    end
  endtask

  task cmd_loop();
    axi_event ev;
    forever begin
      cmd_mb.get(ev);
      case (ev.kind)
        EV_RESET:             flush();
        EV_WR_REQ, EV_RD_REQ: cmd_req(ev.tr);
        EV_WR_RSP, EV_RD_RSP: cmd_rsp(ev.tr);
      endcase
    end
  endtask

  task bus_loop();
    axi_event ev;
    forever begin
      bus_mb.get(ev);
      case (ev.kind)
        EV_RESET:             flush();
        EV_WR_REQ, EV_RD_REQ: bus_req(ev.tr);
        EV_WR_RSP, EV_RD_RSP: bus_rsp(ev.tr);
      endcase
    end
  endtask

  function void flush();
    flushed += pending();
    sent_q.delete(); cmd_q.delete(); fly_q.delete(); done_q.delete();
  endfunction

  function void cmd_req(axi_txn c);
    axi_txn s;
    if (sent_mb != null) begin
      if (sent_q.size() == 0) err("EXTRA_CMD", c.to_str());
      else begin
        s = sent_q.pop_front();
        assert (s.same_req(c, 0))
          else err("CMD_MISMATCH", $sformatf("sent %s addr=%0h, port had %s", s.kind.name(), s.addr, c.to_str()));
      end
    end
    cmd_q.push_back(c);
  endfunction

  function void bus_req(axi_txn b);
    compat_item it;
    if (cmd_q.size() == 0) begin
      err("BUS_WITHOUT_CMD", b.to_str());
      return;
    end
    it = new();
    it.cmd = cmd_q.pop_front();
    it.bus = b;
    assert (it.cmd.kind == b.kind && it.cmd.addr === b.addr)
      else err("ADDR_MISMATCH", $sformatf("cmd %s addr=%0h, bus %s", it.cmd.kind.name(), it.cmd.addr, b.to_str()));
    if (b.kind == TXN_WRITE)
      assert (it.cmd.data === b.data && it.cmd.strb === b.strb)
        else err("WDATA_MISMATCH", $sformatf("cmd data=%0h strb=%0h, bus %s", it.cmd.data, it.cmd.strb, b.to_str()));
    assert (b.prot === 3'b000)
      else err("PROT", $sformatf("master drove prot=%0d", b.prot));
    fly_q.push_back(it);
  endfunction

  function void bus_rsp(axi_txn b);
    compat_item it;
    if (fly_q.size() == 0) begin
      err("BUS_RSP_WITHOUT_REQ", b.to_str());
      return;
    end
    it = fly_q.pop_front();
    assert (it.bus == b)
      else err("BUS_ORDER", $sformatf("response for #%0d, oldest is #%0d", b.id, it.bus.id));
    done_q.push_back(it);
  endfunction

  function void cmd_rsp(axi_txn c);
    compat_item it;
    bit ok = 1;
    if (done_q.size() == 0) begin
      err("DONE_WITHOUT_BUS_RSP", c.to_str());
      return;
    end
    it = done_q.pop_front();
    assert (it.cmd == c)
      else begin ok = 0; err("DONE_ORDER", c.to_str()); end
    assert (c.resp === it.bus.resp)
      else begin ok = 0; err("RESP_NOT_RELAYED", $sformatf("bus %s, cmd_resp=%s", resp_str(it.bus.resp), resp_str(c.resp))); end
    if (c.kind == TXN_READ)
      assert (c.rdata === it.bus.rdata)
        else begin ok = 0; err("RDATA_NOT_RELAYED", $sformatf("bus %0h, cmd_rdata=%0h", it.bus.rdata, c.rdata)); end
    assert (c.rsp_cyc == it.bus.rsp_cyc + 1)
      else begin ok = 0; err("DONE_TIMING", $sformatf("cmd_done %0d cycles after bus response", c.rsp_cyc - it.bus.rsp_cyc)); end
    if (ok) pass++;
    else    fail++;
    if (cov != null) cov.sample(it);
  endfunction

  function void report();
    foreach (sent_q[i]) err("MISSING_CMD", sent_q[i].to_str());
    foreach (cmd_q[i])  err("NO_BUS_TXN", cmd_q[i].to_str());
    foreach (fly_q[i])  err("NO_BUS_RSP", fly_q[i].bus.to_str());
    foreach (done_q[i]) err("NO_CMD_DONE", done_q[i].cmd.to_str());
    $display("---- compatibility %s ----", name);
    $display("  commands matched to bus : %0d pass, %0d fail", pass, fail);
    $display("  dropped by reset        : %0d", flushed);
    $display("  errors                  : %0d", errors);
  endfunction

endclass
// ---------------- env.sv ----------------
class base_env;

  string               name;
  axi_cfg              cfg;
  mailbox #(axi_txn)   gen2drv;
  mailbox #(axi_txn)   drv2sb;
  mailbox #(axi_event) mon2sb;
  mailbox #(axi_event) mon2cov;
  axi_gen              gen;
  scoreboard           sb;
  bit                  started;

  function new(string name, axi_cfg cfg);
    this.name = name;
    this.cfg  = cfg;
    gen2drv = new();
    drv2sb  = new();
    mon2sb  = new();
    mon2cov = new();
    gen = new(cfg, gen2drv);
    sb  = new({name, ".sb"}, drv2sb, mon2sb);
  endfunction

  virtual task start_agent(); endtask
  virtual task tick(); endtask
  virtual function bit drv_idle(); return 1; endfunction
  virtual function bit extra_idle(); return 1; endfunction
  virtual function void report_cov(); endfunction
  virtual function int unsigned extra_errors(); return 0; endfunction

  task start();
    if (started) return;
    started = 1;
    fork
      sb.run();
    join_none
    start_agent();
  endtask

  function bit idle();
    return gen2drv.num() == 0 && drv2sb.num() == 0 && mon2sb.num() == 0 &&
           sb.pending() == 0 && drv_idle() && extra_idle();
  endfunction

  task wait_idle();
    int quiet = 0;
    int n = 0;
    while (quiet < 3) begin
      tick();
      n++;
      quiet = idle() ? quiet + 1 : 0;
      if (n > cfg.timeout) begin
        tb_error(name, $sformatf("stuck: %0d queued, %0d outstanding", gen2drv.num(), sb.pending()));
        return;
      end
    end
    #1ps;  // step off the clock edge so the next stimulus starts cleanly
  endtask

  function int unsigned errors();
    return sb.errors + extra_errors();
  endfunction

  function void report();
    sb.report();
    report_cov();
  endfunction

endclass


// axi4lite_1 driven directly by the TB master
class axi_env extends base_env;

  axi_vif_t    vif;
  axi_agent    agent;
  axi_coverage cov;

  function new(string name, axi_cfg cfg, axi_vif_t vif);
    super.new(name, cfg);
    this.vif = vif;
    agent = new(cfg, vif, gen2drv, drv2sb, mon2sb, mon2cov);
    cov   = new({name, ".cov"}, mon2cov);
  endfunction

  virtual task start_agent();
    agent.run();
    fork
      cov.run();
    join_none
  endtask

  virtual task tick();
    @(posedge vif.ACLK);
  endtask

  virtual function bit drv_idle();
    return agent.drv.idle();
  endfunction

  virtual function void report_cov();
    cov.report();
  endfunction

endclass


// axi_lite (RTL master + RTL slave) through its command port.
// The internal bus is also watched to check the master/slave hand-off.
class sys_env extends base_env;

  cmd_vif_t                vif;
  mon_vif_t                bus_vif;
  cmd_agent                agent;
  cmd_coverage             cov;
  axi_monitor #(mon_vif_t) bus_mon;
  mailbox #(axi_event)     cmd2link, bus2link;
  compat_sb                link;

  function new(string name, axi_cfg cfg, cmd_vif_t vif, mon_vif_t bus_vif);
    super.new(name, cfg);
    this.vif     = vif;
    this.bus_vif = bus_vif;
    cmd2link = new();
    bus2link = new();
    agent    = new(cfg, vif, gen2drv, drv2sb, mon2sb, mon2cov);
    agent.mon.subs.push_back(cmd2link);
    cov      = new({name, ".cov"}, mon2cov);
    bus_mon  = new(bus_vif, bus2link);
    link     = new({name, ".link"}, cmd2link, bus2link);
    sb.chk_prot = 0;   // master always sends prot = 0
  endfunction

  virtual task start_agent();
    agent.run();
    fork
      cov.run();
      bus_mon.run();
      link.run();
    join_none
  endtask

  virtual task tick();
    @(posedge vif.ACLK);
  endtask

  virtual function bit drv_idle();
    return agent.drv.idle();
  endfunction

  virtual function bit extra_idle();
    return cmd2link.num() == 0 && bus2link.num() == 0 && link.pending() == 0;
  endfunction

  virtual function int unsigned extra_errors();
    return link.errors;
  endfunction

  virtual function void report_cov();
    cov.report();
    $display("  cmd starts ignored while busy: %0d (driven %0d)", agent.mon.n_ignored, agent.drv.n_junk);
    link.report();
  endfunction

endclass


// stand-alone axi4lite_master against the TB slave (slave_bfm)
class mst_env;

  string                   name;
  axi_cfg                  cfg;
  cmd_vif_t                vif;
  slv_vif_t                bus_vif;
  mailbox #(axi_txn)       gen2drv, drv2sb;
  mailbox #(axi_event)     cmd2sb, bus2sb;
  axi_gen                  gen;
  cmd_agent                agent;
  axi_monitor #(slv_vif_t) bus_mon;
  slave_bfm                slave;
  compat_cov               cov;
  compat_sb                sb;
  bit                      started;

  function new(string name, axi_cfg cfg, cmd_vif_t vif, slv_vif_t bus_vif);
    this.name    = name;
    this.cfg     = cfg;
    this.vif     = vif;
    this.bus_vif = bus_vif;
    gen2drv = new();
    drv2sb  = new();
    cmd2sb  = new();
    bus2sb  = new();
    gen     = new(cfg, gen2drv);
    agent   = new(cfg, vif, gen2drv, drv2sb, cmd2sb, null);
    bus_mon = new(bus_vif, bus2sb);
    slave   = new(cfg, bus_vif);
    cov     = new({name, ".cov"});
    sb      = new({name, ".sb"}, cmd2sb, bus2sb, drv2sb, cov);
  endfunction

  task start();
    if (started) return;
    started = 1;
    agent.run();
    fork
      bus_mon.run();
      slave.run();
      sb.run();
    join_none
  endtask

  function bit idle();
    return gen2drv.num() == 0 && drv2sb.num() == 0 && cmd2sb.num() == 0 && bus2sb.num() == 0 &&
           sb.pending() == 0 && agent.drv.idle();
  endfunction

  task wait_idle();
    int quiet = 0;
    int n = 0;
    while (quiet < 3) begin
      @(posedge vif.ACLK);
      n++;
      quiet = idle() ? quiet + 1 : 0;
      if (n > cfg.timeout) begin
        tb_error(name, $sformatf("stuck: %0d queued, %0d outstanding", gen2drv.num(), sb.pending()));
        return;
      end
    end
    #1ps;
  endtask

  function int unsigned errors();
    return sb.errors;
  endfunction

  function int unsigned checked();
    return sb.pass + sb.fail;
  endfunction

  function void report();
    sb.report();
    $display("  tb slave: %0d writes, %0d reads, %0d SLVERR, %0d DECERR returned",
             slave.n_wr, slave.n_rd, slave.n_slverr, slave.n_decerr);
    cov.report();
  endfunction

endclass
// ---------------- tests.sv ----------------
// every helper sends the same txn to all three setups:
//   slv = axi4lite_1 driven directly by the TB master
//   sys = axi_lite (RTL master + RTL slave) through its command port
//   mst = axi4lite_master on its own, talking to the TB slave
class base_test;

  string     name;
  tb_vifs    v;
  axi_cfg    cfg;
  crst_vif_t crst;
  axi_env    slv;
  sys_env    sys;
  mst_env    mst;
  int        scale = 100;

  function new(string name, tb_vifs v, base_test parent = null);
    this.name = name;
    this.v    = v;
    this.crst = v.crst;
    void'($value$plusargs("SCALE=%d", scale));   // % of the default random txn counts
    if (parent != null) begin
      cfg = parent.cfg;
      slv = parent.slv;
      sys = parent.sys;
      mst = parent.mst;
    end else begin
      cfg = new();
      slv = new("SLV", cfg, v.slv_bus);
      sys = new("SYS", cfg, v.sys_cmd, v.sys_bus);
      mst = new("MST", cfg, v.mst_cmd, v.mst_bus);
    end
  endfunction

  virtual function void configure(); endfunction
  virtual task body(); endtask

  task run();
    $display("\n######## %s ########", name);
    cfg.defaults();
    configure();
    cfg.print(name);
    slv.start();
    sys.start();
    mst.start();
    crst.reset(5);
    body();
    wait_idle();
    crst.wait_clks(10);
  endtask

  function int unsigned errors();
    return slv.errors() + sys.errors() + mst.errors() + sva_errs + tb_errs;
  endfunction

  function int unsigned report();
    int unsigned n;
    slv.report();
    sys.report();
    mst.report();
    if (slv.sb.checked() == 0 || sys.sb.checked() == 0 || mst.checked() == 0)
      tb_error(name, "nothing was checked");
    n = errors();
    $display("========================================");
    $display(" %s: checked SLV=%0d SYS=%0d (link %0d) MST=%0d", name, slv.sb.checked(),
             sys.sb.checked(), sys.link.pass + sys.link.fail, mst.checked());
    $display(" scoreboard errors %0d, compatibility errors %0d, assertion errors %0d, tb errors %0d",
             slv.sb.errors + sys.sb.errors, sys.link.errors + mst.errors(), sva_errs, tb_errs);
    if (n == 0) $display(" TEST PASSED");
    else        $display(" TEST FAILED (%0d errors)", n);
    $display("========================================");
    return n;
  endfunction

  function int num(int dflt);
    int n;
    if ($value$plusargs("NUM_TXNS=%d", n)) return n;
    n = dflt * scale / 100;
    return (n < 1) ? 1 : n;
  endfunction

  function bit [AW-1:0] reg_addr(int i);
    return AW'(i % NREGS) * BYTES;
  endfunction

  // different value in every byte so lane mixups show up
  function bit [DW-1:0] pat(int seed);
    bit [DW-1:0] d;
    for (int b = 0; b < BYTES; b++) d[b*8 +: 8] = 8'(seed * 31 + b * 71 + 11);
    return d;
  endfunction

  function bit [DW-1:0] bit_n(int n);
    bit [DW-1:0] one = 1;
    return one << n;
  endfunction

  function bit [AW-1:0] alias_of(bit [AW-1:0] a, int hb);
    bit [AW-1:0] one = 1;
    return a | (one << hb);
  endfunction

  task wait_idle();
    fork
      slv.wait_idle();
      sys.wait_idle();
      mst.wait_idle();
    join
  endtask

  task send(axi_txn t);
    slv.gen.send(t.copy());
    sys.gen.send(t.copy());
    mst.gen.send(t.copy());
  endtask

  task wr(bit [AW-1:0] a, bit [DW-1:0] d, bit [SW-1:0] s = '1, bit [2:0] p = 0, int awd = 0, int wd = 0);
    send(axi_txn::wr(a, d, s, p, awd, wd));
  endtask

  task rd(bit [AW-1:0] a, bit [2:0] p = 0, int ard = 0);
    send(axi_txn::rd(a, p, ard));
  endtask

  task rand_txns(int n);
    axi_txn t;
    repeat (n) begin
      t = new(cfg);
      if (!t.randomize()) begin
        tb_error(name, "randomize failed");
        continue;
      end
      send(t);
    end
  endtask

  task read_all();
    for (int i = 0; i < NREGS; i++) rd(reg_addr(i));
  endtask

  task write_all(int seed);
    for (int i = 0; i < NREGS; i++) wr(reg_addr(i), pat(seed + i));
  endtask

endclass


`define TEST_NEW \
  function new(string name, tb_vifs v, base_test parent = null); \
    super.new(name, v, parent); \
  endfunction


class test_reset extends base_test;
  `TEST_NEW

  virtual task body();
    read_all();
    wait_idle();

    write_all(1);
    wait_idle();
    crst.reset(3);
    read_all();
    wait_idle();

    // reset with each write state x read state in flight
    for (int ws = 0; ws < 4; ws++) begin
      for (int rs = 0; rs < 2; rs++) begin
        cfg.concurrent    = 1;
        cfg.rand_ready    = 1;
        cfg.max_bp        = 60;
        cfg.min_bp        = 30;
        cfg.zero_bp_pct   = 0;
        cfg.early_rdy_pct = 0;
        case (ws)
          1: wr(reg_addr(2), pat(20 + ws), '1, 0, 0, 40);   // AW only
          2: wr(reg_addr(2), pat(20 + ws), '1, 0, 40, 0);   // W only
          3: wr(reg_addr(2), pat(20 + ws));                 // B held
          default: ;
        endcase
        if (rs) rd(reg_addr(3));
        crst.wait_clks(8);
        crst.reset(2);
        wait_idle();
        cfg.defaults();
        rd(reg_addr(2));
        wr(reg_addr(2), pat(40 + ws));
        rd(reg_addr(2));
        wait_idle();
      end
    end

    // reset in the middle of random traffic
    cfg.rand_timing(3, 6);
    fork
      rand_txns(num(300));
      begin
        crst.wait_clks(150);
        crst.reset(4);
      end
    join
    wait_idle();

    // reset at many points of a short burst so every bus gets caught with
    // a response pending, a half-accepted write or a VALID still waiting
    for (int off = 1; off <= 16; off++) begin
      cfg.defaults();
      cfg.concurrent    = 1;
      cfg.rand_ready    = 1;
      cfg.min_bp        = 2;
      cfg.max_bp        = 6;
      cfg.zero_bp_pct   = 0;
      cfg.early_rdy_pct = 0;
      cfg.slv_max_rdy   = 4;
      cfg.slv_max_lat   = 4;
      wr(reg_addr(off), pat(60 + off), '1, 0, 0, off % 3);
      rd(reg_addr(off));
      wr(reg_addr(off + 1), pat(80 + off));
      rd(reg_addr(off + 1));
      crst.wait_clks(off);
      crst.reset(2);
      wait_idle();
    end

    // second write stuck behind a held B response when reset hits
    cfg.defaults();
    cfg.concurrent    = 1;
    cfg.rand_ready    = 1;
    cfg.min_bp        = 30;
    cfg.max_bp        = 40;
    cfg.zero_bp_pct   = 0;
    cfg.early_rdy_pct = 0;
    wr(reg_addr(5), pat(90));
    wr(reg_addr(6), pat(91));
    rd(reg_addr(7));
    crst.wait_clks(6);
    crst.reset(2);
    wait_idle();

    cfg.defaults();
    read_all();
  endtask
endclass


class test_basic extends base_test;
  `TEST_NEW

  virtual task body();
    for (int i = 0; i < NREGS; i++) wr(reg_addr(i), pat(i));
    read_all();
    for (int i = 0; i < NREGS; i++) wr(reg_addr(i), ~pat(i));
    read_all();
  endtask
endclass


class test_directed extends base_test;
  `TEST_NEW

  virtual task body();
    bit [AW-1:0] a;

    wr(reg_addr(1), pat(101), '1, 0, 0, 3);   // AW before W
    wr(reg_addr(2), pat(102), '1, 0, 3, 0);   // W before AW
    wr(reg_addr(3), pat(103));                // same cycle
    rd(reg_addr(1));
    rd(reg_addr(2));
    rd(reg_addr(3));

    a = reg_addr(4);
    wr(a, '0);
    for (int b = 0; b < BYTES; b++) begin
      wr(a, pat(200 + b), SW'(1) << b);
      rd(a);
    end
    wr(a, '1, '0);   // wstrb = 0 -> no change
    rd(a);

    a = reg_addr(5);
    for (int s = 0; s < (1 << SW); s++) begin
      wr(a, pat(300 + s), SW'(s));
      rd(a);
    end

    a = reg_addr(6);
    for (int p = 0; p < 8; p++) begin
      wr(a, pat(400 + p), '1, 3'(p));
      rd(a, 3'(p));
    end

    a = reg_addr(7);
    wr(a, pat(500));
    wr(a, pat(501));
    rd(a);
    rd(a);
  endtask
endclass


class test_boundary extends base_test;
  `TEST_NEW

  virtual task body();
    bit [AW-1:0] first = reg_addr(0);
    bit [AW-1:0] mid   = reg_addr(NREGS / 2);
    bit [AW-1:0] last  = reg_addr(NREGS - 1);
    bit [AW-1:0] edge_a = AW'(REG_SPAN);
    bit [AW-1:0] amax  = {AW{1'b1}};
    bit [AW-1:0] atop  = {AW{1'b1}} << ADDR_LSB;
    bit [AW-1:0] addrs[$];
    bit [SW-1:0] strbs[$];

    wr(first, '0);          rd(first);
    wr(first, '1);          rd(first);
    wr(last, {SW{8'h55}});  rd(last);
    wr(last, {SW{8'hAA}});  rd(last);

    for (int b = 0; b < DW; b++) begin
      wr(last, bit_n(b));   rd(last);
      wr(first, ~bit_n(b)); rd(first);
    end

    wr(first, pat(600));
    wr(last, pat(601));
    wr(edge_a, pat(602));     rd(edge_a);
    wr(edge_a + 1, pat(603)); rd(edge_a + 1);
    wr(atop, pat(604));       rd(atop);
    wr(amax, pat(605));       rd(amax);
    for (int off = 1; off < BYTES; off++) begin
      wr(first + off, pat(610 + off)); rd(first + off);
      wr(last + off, pat(620 + off));  rd(last + off);
    end
    for (int hb = ALIAS_LO; hb < AW; hb++) begin
      wr(alias_of(first, hb), pat(700 + hb)); rd(alias_of(first, hb));
      wr(alias_of(last, hb), pat(800 + hb));  rd(alias_of(last, hb));
    end
    rd(first);
    rd(last);

    // every address class with every kind of strobe
    addrs = '{first, mid, last, first + 1, edge_a + 1, edge_a, atop, amax};
    strbs = '{'1, '0, SW'(1), SW'(3)};
    foreach (addrs[i])
      foreach (strbs[j]) begin
        wr(addrs[i], pat(900 + i * 4 + j), strbs[j]);
        rd(addrs[i]);
      end
  endtask
endclass


class test_random extends base_test;
  `TEST_NEW

  virtual function void configure();
    cfg.rand_timing(4, 6);
    cfg.error_mix(85);
  endfunction

  virtual task body();
    rand_txns(num(1500));
  endtask
endclass


class test_back2back extends base_test;
  `TEST_NEW

  virtual function void configure();
    cfg.concurrent = 1;
  endfunction

  virtual task body();
    rand_txns(num(600));
    wait_idle();

    for (int i = 0; i < NREGS; i++) wr(reg_addr(i), pat(1000 + i));
    read_all();
    wait_idle();

    // same register, same cycle: read gets the old value
    for (int i = 0; i < NREGS; i++) begin
      wr(reg_addr(i), pat(1100 + i));
      rd(reg_addr(i));
      wait_idle();
      rd(reg_addr(i));
      wait_idle();
    end

    // read one cycle after the write
    for (int i = 0; i < NREGS; i++) begin
      wr(reg_addr(i), pat(1200 + i));
      rd(reg_addr(i), 0, 1);
      wait_idle();
    end

    // different registers, same cycle
    for (int i = 0; i < NREGS; i++) begin
      wr(reg_addr(i), pat(1300 + i));
      rd(reg_addr(i + 1));
      wait_idle();
    end
    read_all();
  endtask
endclass


class test_corner extends base_test;
  `TEST_NEW

  virtual task body();
    bit [AW-1:0] first  = reg_addr(0);
    bit [AW-1:0] last   = reg_addr(NREGS - 1);
    bit [AW-1:0] edge_a = AW'(REG_SPAN);

    // rejected writes must not touch the bank
    wr(first, pat(1400));
    wr(last, pat(1401));
    wr(first + 1, ~pat(1400));
    wr(last + (BYTES - 1), ~pat(1401), SW'(1));
    wr(edge_a, ~pat(1401));
    wr(alias_of(first, ALIAS_LO), ~pat(1400));
    wr(alias_of(last, AW - 1), ~pat(1401), SW'(3));
    wr({AW{1'b1}}, ~pat(1400));
    wr(edge_a, pat(1402), '0);
    rd(first);
    rd(last);
    wait_idle();

    crst.reset(2);
    rd(reg_addr(NREGS / 2));
    wait_idle();

    // long B/R backpressure, next request has to stall
    cfg.concurrent    = 1;
    cfg.rand_ready    = 1;
    cfg.max_bp        = 25;
    cfg.min_bp        = 10;
    cfg.zero_bp_pct   = 0;
    cfg.early_rdy_pct = 0;
    for (int i = 0; i < 6; i++) wr(reg_addr(i), pat(1500 + i));
    for (int i = 0; i < 6; i++) rd(reg_addr(i));
    wait_idle();
    for (int i = 0; i < 4; i++) begin
      wr(reg_addr(i), pat(1510 + i));
      rd(reg_addr(i + 4));
    end
    wait_idle();

    wr(reg_addr(1), pat(1600), '1, 0, 12, 0);
    wr(reg_addr(2), pat(1601), '1, 0, 0, 12);
    rd(reg_addr(1));
    rd(reg_addr(2));
    wait_idle();

    cfg.defaults();
    wr(reg_addr(3), pat(1700), '1, 0, 50, 50);
    rd(reg_addr(3), 0, 50);
    wait_idle();

    cfg.concurrent = 1;
    for (int i = 0; i < NREGS; i++) begin
      wr(reg_addr(i), pat(1800 + i));
      wr(reg_addr(i) + 2, ~pat(1800 + i));
      rd(edge_a);
      rd(reg_addr(i));
    end
    wait_idle();

    cfg.rand_timing(3, 3);
    rand_txns(num(200));
  endtask
endclass


class test_stress extends base_test;
  `TEST_NEW

  virtual function void configure();
    cfg.rand_timing(6, 10);
    cfg.error_mix(90);
    cfg.zero_bp_pct    = 40;
    cfg.junk_start_pct = 10;
  endfunction

  virtual task body();
    int n = num(5000);
    cfg.wr_pct = 70; rand_txns(n / 3);
    cfg.wr_pct = 30; rand_txns(n / 3);
    cfg.wr_pct = 50; rand_txns(n - 2 * (n / 3));
  endtask
endclass


class test_error extends base_test;
  `TEST_NEW

  virtual task body();
    write_all(1900);
    wait_idle();

    cfg.rand_timing(3, 4);
    cfg.error_mix(0);
    rand_txns(num(800));
    wait_idle();
    cfg.defaults();
    read_all();
    wait_idle();

    // cmd_start pulsed while busy every time
    cfg.junk_start_pct = 100;
    rand_txns(num(200));
    wait_idle();
    read_all();
  endtask
endclass


class test_compat extends base_test;
  `TEST_NEW

  // run the master against slaves that behave very differently
  virtual task body();
    int n = num(200);

    $display("[%s] ideal slave: always ready, immediate response", name);
    cfg.slv_max_rdy = 0; cfg.slv_max_lat = 0; cfg.slv_err_pct = 0; cfg.slv_dec_pct = 0;
    cfg.early_rdy_pct = 100;
    rand_txns(n);
    wait_idle();

    $display("[%s] slow READY", name);
    cfg.defaults();
    cfg.slv_max_rdy = 8; cfg.slv_max_lat = 0; cfg.zero_bp_pct = 0; cfg.early_rdy_pct = 0;
    rand_txns(n);
    wait_idle();

    $display("[%s] slow B/R responses", name);
    cfg.defaults();
    cfg.slv_max_rdy = 0; cfg.slv_max_lat = 8; cfg.zero_bp_pct = 0;
    rand_txns(n);
    wait_idle();

    $display("[%s] error responses only", name);
    cfg.defaults();
    cfg.slv_err_pct = 50; cfg.slv_dec_pct = 50;
    rand_txns(n);
    wait_idle();

    $display("[%s] everything random + illegal starts", name);
    cfg.defaults();
    cfg.rand_timing(3, 6);
    cfg.error_mix(85);
    cfg.slv_max_rdy = 5; cfg.slv_max_lat = 5; cfg.slv_err_pct = 15; cfg.slv_dec_pct = 10;
    cfg.junk_start_pct = 20;
    rand_txns(num(600));
    wait_idle();

    $display("[%s] reset while the master waits on the slave", name);
    cfg.defaults();
    cfg.slv_max_rdy = 8; cfg.slv_max_lat = 8; cfg.zero_bp_pct = 0;
    fork
      rand_txns(n);
      begin
        crst.wait_clks(100);
        crst.reset(3);
      end
    join
    wait_idle();
    cfg.defaults();
    read_all();
  endtask
endclass


class test_regression extends base_test;
  `TEST_NEW

  virtual task body();
    base_test       tl[$];
    test_reset      t1  = new("test_reset",     v, this);
    test_basic      t2  = new("test_basic",     v, this);
    test_directed   t3  = new("test_directed",  v, this);
    test_boundary   t4  = new("test_boundary",  v, this);
    test_random     t5  = new("test_random",    v, this);
    test_back2back  t6  = new("test_back2back", v, this);
    test_corner     t7  = new("test_corner",    v, this);
    test_stress     t8  = new("test_stress",    v, this);
    test_error      t9  = new("test_error",     v, this);
    test_compat     t10 = new("test_compat",    v, this);
    tl = '{t1, t2, t3, t4, t5, t6, t7, t8, t9, t10};

    foreach (tl[i]) begin
      int unsigned err_before = errors();
      if (!$test$plusargs("SCALE")) tl[i].scale = 40;
      $display("\n--- [%0d/%0d] %s ---", i + 1, tl.size(), tl[i].name);
      cfg.defaults();
      tl[i].configure();
      cfg.print(tl[i].name);
      tl[i].body();
      wait_idle();
      $display("--- %s: %s ---", tl[i].name, errors() == err_before ? "PASS" : "FAIL");
      crst.reset(3);
    end
  endtask
endclass

`undef TEST_NEW


function automatic base_test make_test(string name, tb_vifs v);
  case (name)
    "test_reset":      begin test_reset      t = new(name, v); return t; end
    "test_basic":      begin test_basic      t = new(name, v); return t; end
    "test_directed":   begin test_directed   t = new(name, v); return t; end
    "test_boundary":   begin test_boundary   t = new(name, v); return t; end
    "test_random":     begin test_random     t = new(name, v); return t; end
    "test_back2back":  begin test_back2back  t = new(name, v); return t; end
    "test_corner":     begin test_corner     t = new(name, v); return t; end
    "test_stress":     begin test_stress     t = new(name, v); return t; end
    "test_error":      begin test_error      t = new(name, v); return t; end
    "test_compat":     begin test_compat     t = new(name, v); return t; end
    "test_regression": begin test_regression t = new(name, v); return t; end
    default: return null;
  endcase
endfunction

endpackage
// ---------------- axi_assertions.sv ----------------
// every failure is counted, only the first 50 are printed so the log stays readable
`define AFAIL(msg) begin \
  axi_tb_pkg::sva_errs++; \
  if (axi_tb_pkg::sva_errs <= 50) $error(msg); \
  else if (axi_tb_pkg::sva_errs == 51) $display("[SVA] more assertion failures, only counting them now"); \
end

// AXI4-Lite protocol checks + checks specific to axi4lite_1
// DUT_CHECKS = 1 adds the checks that only hold for axi4lite_1 (off when the TB is the slave)
// OVERLAP_COVERS = 1 when the master can overlap/backpressure (the TB master).
//   axi4lite_master never does, so those covers are left out on its buses.
// SKEW_COVERS = 1 when AW/W can be accepted apart or READY can wait on the response
//   (TB master, or the TB slave). Impossible with axi4lite_master + axi4lite_1.
module axi_sva #(parameter int DW = 32, parameter int AW = 32, parameter int MAX_WAIT = 256,
                 parameter bit DUT_CHECKS = 1, parameter bit OVERLAP_COVERS = 1,
                 parameter bit SKEW_COVERS = 1) (
  input logic            ACLK,
  input logic            ARESETN,
  input logic [AW-1:0]   AWADDR,
  input logic [2:0]      AWPROT,
  input logic            AWVALID,
  input logic            AWREADY,
  input logic [DW-1:0]   WDATA,
  input logic [DW/8-1:0] WSTRB,
  input logic            WVALID,
  input logic            WREADY,
  input logic [1:0]      BRESP,
  input logic            BVALID,
  input logic            BREADY,
  input logic [AW-1:0]   ARADDR,
  input logic [2:0]      ARPROT,
  input logic            ARVALID,
  input logic            ARREADY,
  input logic [DW-1:0]   RDATA,
  input logic [1:0]      RRESP,
  input logic            RVALID,
  input logic            RREADY
);

  wire aw_hs = AWVALID && AWREADY;
  wire w_hs  = WVALID  && WREADY;
  wire ar_hs = ARVALID && ARREADY;
  wire b_hs  = BVALID  && BREADY;
  wire r_hs  = RVALID  && RREADY;

  // AW / W accepted but not yet paired
  logic [3:0] aw_cnt, w_cnt;
  wire  commit = (aw_cnt != 0 || aw_hs) && (w_cnt != 0 || w_hs);

  // writes / reads accepted and still waiting for their response
  logic [3:0] wr_out, rd_out;

  always_ff @(posedge ACLK or negedge ARESETN) begin
    if (!ARESETN) begin
      aw_cnt <= 0;
      w_cnt  <= 0;
      wr_out <= 0;
      rd_out <= 0;
    end else begin
      aw_cnt <= aw_cnt + aw_hs - commit;
      w_cnt  <= w_cnt  + w_hs  - commit;
      wr_out <= wr_out + commit - b_hs;
      rd_out <= rd_out + ar_hs  - r_hs;
    end
  end

  // ---- reset
  a_rst_slave_valid: assert property (@(posedge ACLK) !ARESETN |-> !BVALID && !RVALID)
    else `AFAIL("BVALID/RVALID high during reset")
  a_rst_master_valid: assert property (@(posedge ACLK) !ARESETN |-> !AWVALID && !WVALID && !ARVALID)
    else `AFAIL("master VALID high during reset")
  if (DUT_CHECKS) begin : g_rst
    a_rst_values: assert property (@(posedge ACLK) !ARESETN |-> BRESP == 0 && RRESP == 0 && RDATA == 0)
      else `AFAIL("response outputs not 0 during reset")
    a_rst_ready: assert property (@(posedge ACLK) !ARESETN |-> !AWREADY && !WREADY && !ARREADY)
      else `AFAIL("READY high during reset")
  end

  // ---- master side
  a_aw_stable: assert property (@(posedge ACLK) disable iff (!ARESETN)
      AWVALID && !AWREADY |=> AWVALID && $stable(AWADDR) && $stable(AWPROT))
    else `AFAIL("AW changed or dropped before AWREADY")
  a_w_stable: assert property (@(posedge ACLK) disable iff (!ARESETN)
      WVALID && !WREADY |=> WVALID && $stable(WDATA) && $stable(WSTRB))
    else `AFAIL("W changed or dropped before WREADY")
  a_ar_stable: assert property (@(posedge ACLK) disable iff (!ARESETN)
      ARVALID && !ARREADY |=> ARVALID && $stable(ARADDR) && $stable(ARPROT))
    else `AFAIL("AR changed or dropped before ARREADY")
  a_m_ctrl_known: assert property (@(posedge ACLK) disable iff (!ARESETN)
      !$isunknown({AWVALID, WVALID, ARVALID, BREADY, RREADY}))
    else `AFAIL("X on master control")
  a_aw_known: assert property (@(posedge ACLK) disable iff (!ARESETN) AWVALID |-> !$isunknown({AWADDR, AWPROT}))
    else `AFAIL("X on AWADDR/AWPROT")
  a_w_known: assert property (@(posedge ACLK) disable iff (!ARESETN) WVALID |-> !$isunknown({WDATA, WSTRB}))
    else `AFAIL("X on WDATA/WSTRB")
  a_ar_known: assert property (@(posedge ACLK) disable iff (!ARESETN) ARVALID |-> !$isunknown({ARADDR, ARPROT}))
    else `AFAIL("X on ARADDR/ARPROT")

  // ---- slave side
  a_b_stable: assert property (@(posedge ACLK) disable iff (!ARESETN)
      BVALID && !BREADY |=> BVALID && $stable(BRESP))
    else `AFAIL("B changed or dropped before BREADY")
  a_r_stable: assert property (@(posedge ACLK) disable iff (!ARESETN)
      RVALID && !RREADY |=> RVALID && $stable(RDATA) && $stable(RRESP))
    else `AFAIL("R changed or dropped before RREADY")
  a_s_ctrl_known: assert property (@(posedge ACLK) disable iff (!ARESETN)
      !$isunknown({AWREADY, WREADY, ARREADY, BVALID, RVALID}))
    else `AFAIL("X on slave control")
  a_r_known: assert property (@(posedge ACLK) disable iff (!ARESETN) RVALID |-> !$isunknown({RDATA, RRESP}))
    else `AFAIL("X on RDATA/RRESP")
  a_b_known: assert property (@(posedge ACLK) disable iff (!ARESETN) BVALID |-> !$isunknown(BRESP))
    else `AFAIL("X on BRESP")
  a_no_early_b: assert property (@(posedge ACLK) disable iff (!ARESETN) BVALID |-> wr_out != 0)
    else `AFAIL("BVALID without a complete write")
  a_no_early_r: assert property (@(posedge ACLK) disable iff (!ARESETN) RVALID |-> rd_out != 0)
    else `AFAIL("RVALID without an AR handshake")

  // ---- design specific
  if (DUT_CHECKS) begin : g_dut
    a_bresp_enc: assert property (@(posedge ACLK) disable iff (!ARESETN) BVALID |-> BRESP inside {2'b00, 2'b10})
      else `AFAIL("BRESP not OKAY/SLVERR")
    a_rresp_enc: assert property (@(posedge ACLK) disable iff (!ARESETN) RVALID |-> RRESP inside {2'b00, 2'b10})
      else `AFAIL("RRESP not OKAY/SLVERR")
    a_slverr_zero: assert property (@(posedge ACLK) disable iff (!ARESETN) RVALID && RRESP == 2'b10 |-> RDATA == 0)
      else `AFAIL("RDATA not 0 on SLVERR")
    a_one_aw: assert property (@(posedge ACLK) disable iff (!ARESETN) aw_cnt <= 1)
      else `AFAIL("more than one AW buffered")
    a_one_w: assert property (@(posedge ACLK) disable iff (!ARESETN) w_cnt <= 1)
      else `AFAIL("more than one W buffered")
    a_no_aw_w_during_b: assert property (@(posedge ACLK) disable iff (!ARESETN) BVALID |-> !AWREADY && !WREADY)
      else `AFAIL("AWREADY/WREADY while BVALID")
    a_awready_free: assert property (@(posedge ACLK) disable iff (!ARESETN) !BVALID && aw_cnt == 0 |-> AWREADY)
      else `AFAIL("AWREADY low with nothing buffered")
    a_awready_full: assert property (@(posedge ACLK) disable iff (!ARESETN) aw_cnt != 0 |-> !AWREADY)
      else `AFAIL("AWREADY high with AW buffered")
    a_wready_free: assert property (@(posedge ACLK) disable iff (!ARESETN) !BVALID && w_cnt == 0 |-> WREADY)
      else `AFAIL("WREADY low with nothing buffered")
    a_wready_full: assert property (@(posedge ACLK) disable iff (!ARESETN) w_cnt != 0 |-> !WREADY)
      else `AFAIL("WREADY high with W buffered")
    a_arready: assert property (@(posedge ACLK) disable iff (!ARESETN) ARREADY == !RVALID)
      else `AFAIL("ARREADY != !RVALID")
    a_b_lat: assert property (@(posedge ACLK) disable iff (!ARESETN) commit |=> BVALID)
      else `AFAIL("BVALID not 1 cycle after write accepted")
    a_r_lat: assert property (@(posedge ACLK) disable iff (!ARESETN) ar_hs |=> RVALID)
      else `AFAIL("RVALID not 1 cycle after AR")
    a_b_drop: assert property (@(posedge ACLK) disable iff (!ARESETN) b_hs |=> !BVALID)
      else `AFAIL("BVALID stayed high after handshake")
    a_r_drop: assert property (@(posedge ACLK) disable iff (!ARESETN) r_hs |=> !RVALID)
      else `AFAIL("RVALID stayed high after handshake")
  end

  // ---- no hangs
  a_aw_live: assert property (@(posedge ACLK) disable iff (!ARESETN) AWVALID && !AWREADY |-> ##[1:MAX_WAIT] AWREADY)
    else `AFAIL("AWREADY never came")
  a_w_live: assert property (@(posedge ACLK) disable iff (!ARESETN) WVALID && !WREADY |-> ##[1:MAX_WAIT] WREADY)
    else `AFAIL("WREADY never came")
  a_ar_live: assert property (@(posedge ACLK) disable iff (!ARESETN) ARVALID && !ARREADY |-> ##[1:MAX_WAIT] ARREADY)
    else `AFAIL("ARREADY never came")
  a_b_live: assert property (@(posedge ACLK) disable iff (!ARESETN) BVALID && !BREADY |-> ##[1:MAX_WAIT] BREADY)
    else `AFAIL("BREADY never came")
  a_r_live: assert property (@(posedge ACLK) disable iff (!ARESETN) RVALID && !RREADY |-> ##[1:MAX_WAIT] RREADY)
    else `AFAIL("RREADY never came")

  // ---- covers
  C3_aw_w_same_cycle  : cover property (@(posedge ACLK) disable iff (!ARESETN) aw_hs && w_hs && aw_cnt == 0 && w_cnt == 0);
  C12_b_slverr        : cover property (@(posedge ACLK) disable iff (!ARESETN) b_hs && BRESP == 2'b10);
  C13_r_slverr        : cover property (@(posedge ACLK) disable iff (!ARESETN) r_hs && RRESP == 2'b10);
  C16_wstrb_zero      : cover property (@(posedge ACLK) disable iff (!ARESETN) w_hs && WSTRB == 0);
  C17_reset_b_pending : cover property (@(posedge ACLK) ARESETN && BVALID ##1 !ARESETN);
  C18_reset_r_pending : cover property (@(posedge ACLK) ARESETN && RVALID ##1 !ARESETN);

  if (SKEW_COVERS) begin : g_skew_cov
    C1_aw_before_w      : cover property (@(posedge ACLK) disable iff (!ARESETN) aw_cnt != 0 && w_hs);
    C2_w_before_aw      : cover property (@(posedge ACLK) disable iff (!ARESETN) w_cnt != 0 && aw_hs);
    C14_bready_early    : cover property (@(posedge ACLK) disable iff (!ARESETN) BREADY && !BVALID ##1 b_hs);
    C15_rready_early    : cover property (@(posedge ACLK) disable iff (!ARESETN) RREADY && !RVALID ##1 r_hs);
    C19_reset_partial_wr: cover property (@(posedge ACLK) ARESETN && (aw_cnt != 0 || w_cnt != 0) ##1 !ARESETN);
  end

  if (OVERLAP_COVERS) begin : g_overlap_cov
    C4_aw_stalled_by_b  : cover property (@(posedge ACLK) disable iff (!ARESETN) AWVALID && BVALID);
    C5_w_stalled_by_b   : cover property (@(posedge ACLK) disable iff (!ARESETN) WVALID && BVALID);
    C6_ar_stalled_by_r  : cover property (@(posedge ACLK) disable iff (!ARESETN) ARVALID && RVALID);
    C7_b_backpressure   : cover property (@(posedge ACLK) disable iff (!ARESETN) BVALID && !BREADY ##1 b_hs);
    C8_r_backpressure   : cover property (@(posedge ACLK) disable iff (!ARESETN) RVALID && !RREADY ##1 r_hs);
    C9_b2b_writes       : cover property (@(posedge ACLK) disable iff (!ARESETN) commit ##2 commit);
    C10_b2b_reads       : cover property (@(posedge ACLK) disable iff (!ARESETN) ar_hs ##2 ar_hs);
    C11_rw_same_cycle   : cover property (@(posedge ACLK) disable iff (!ARESETN) commit && ar_hs);
  end

endmodule


// command port of axi_lite
// FIXED_SLAVE = 1 when the master is wired to axi4lite_1 (fixed timing, OKAY/SLVERR only)
module cmd_sva #(parameter int AW = 32, parameter int MAX_WAIT = 256, parameter bit FIXED_SLAVE = 1) (
  input logic          ACLK,
  input logic          ARESETN,
  input logic          cmd_start,
  input logic          cmd_write,
  input logic          cmd_busy,
  input logic          cmd_done,
  input logic [1:0]    cmd_resp,
  input logic          awvalid,
  input logic          wvalid,
  input logic [2:0]    awprot,
  input logic          arvalid,
  input logic [2:0]    arprot,
  input logic          bready,
  input logic          rready
);

  wire accept = cmd_start && !cmd_busy;

  a_rst_idle: assert property (@(posedge ACLK) !ARESETN |-> !cmd_busy && !cmd_done)
    else `AFAIL("busy/done high in reset")
  a_start_busy: assert property (@(posedge ACLK) disable iff (!ARESETN) accept |=> cmd_busy)
    else `AFAIL("no busy after start")
  a_stay_idle: assert property (@(posedge ACLK) disable iff (!ARESETN) !cmd_busy && !cmd_start |=> !cmd_busy)
    else `AFAIL("busy without start")
  a_done_pulse: assert property (@(posedge ACLK) disable iff (!ARESETN) cmd_done |=> !cmd_done)
    else `AFAIL("cmd_done longer than 1 cycle")
  a_done_idle: assert property (@(posedge ACLK) disable iff (!ARESETN) cmd_done |-> !cmd_busy)
    else `AFAIL("cmd_done while busy")
  a_busy_fall: assert property (@(posedge ACLK) disable iff (!ARESETN) $fell(cmd_busy) |-> cmd_done)
    else `AFAIL("busy dropped without done")
  a_done_after_busy: assert property (@(posedge ACLK) disable iff (!ARESETN) cmd_done |-> $past(cmd_busy))
    else `AFAIL("done without a command")
  a_prot_zero: assert property (@(posedge ACLK) disable iff (!ARESETN)
      (!awvalid || awprot == 0) && (!arvalid || arprot == 0))
    else `AFAIL("master PROT not 0")
  a_done_live: assert property (@(posedge ACLK) disable iff (!ARESETN) accept |-> ##[1:MAX_WAIT] cmd_done)
    else `AFAIL("command never finished")
  // master behaviour that must hold whatever the slave does
  a_wr_issue: assert property (@(posedge ACLK) disable iff (!ARESETN) accept && cmd_write |=> awvalid && wvalid)
    else `AFAIL("write command did not raise AWVALID and WVALID")
  a_rd_issue: assert property (@(posedge ACLK) disable iff (!ARESETN) accept && !cmd_write |=> arvalid)
    else `AFAIL("read command did not raise ARVALID")
  a_no_mix: assert property (@(posedge ACLK) disable iff (!ARESETN) !((awvalid || wvalid) && arvalid))
    else `AFAIL("read and write requests at the same time")
  a_one_out_b: assert property (@(posedge ACLK) disable iff (!ARESETN) bready |-> !awvalid && !wvalid && !arvalid)
    else `AFAIL("new request while waiting for B")
  a_one_out_r: assert property (@(posedge ACLK) disable iff (!ARESETN) rready |-> !awvalid && !wvalid && !arvalid)
    else `AFAIL("new request while waiting for R")
  a_req_only_busy: assert property (@(posedge ACLK) disable iff (!ARESETN) awvalid || wvalid || arvalid |-> cmd_busy)
    else `AFAIL("bus request while idle")

  if (FIXED_SLAVE) begin : g_fixed
    a_resp_enc: assert property (@(posedge ACLK) disable iff (!ARESETN) cmd_done |-> cmd_resp inside {2'b00, 2'b10})
      else `AFAIL("cmd_resp not OKAY/SLVERR")
    a_latency: assert property (@(posedge ACLK) disable iff (!ARESETN) accept |-> ##3 cmd_done)
      else `AFAIL("command latency not 3 cycles")
  end
  a_bready_busy: assert property (@(posedge ACLK) disable iff (!ARESETN) bready |-> cmd_busy)
    else `AFAIL("BREADY while idle")
  a_rready_busy: assert property (@(posedge ACLK) disable iff (!ARESETN) rready |-> cmd_busy)
    else `AFAIL("RREADY while idle")

  C1_write_cmd       : cover property (@(posedge ACLK) disable iff (!ARESETN) accept && cmd_write);
  C2_read_cmd        : cover property (@(posedge ACLK) disable iff (!ARESETN) accept && !cmd_write);
  C3_b2b_commands    : cover property (@(posedge ACLK) disable iff (!ARESETN) cmd_done ##1 accept);
  C4_start_when_busy : cover property (@(posedge ACLK) disable iff (!ARESETN) cmd_start && cmd_busy);
  C5_slverr          : cover property (@(posedge ACLK) disable iff (!ARESETN) cmd_done && cmd_resp == 2'b10);

  // only reachable when the slave can stall or return DECERR (the TB slave)
  if (!FIXED_SLAVE) begin : g_slave_cov
    C7_decerr   : cover property (@(posedge ACLK) disable iff (!ARESETN) cmd_done && cmd_resp == 2'b11);
    C8_aw_wait  : cover property (@(posedge ACLK) disable iff (!ARESETN) awvalid ##1 awvalid);
    C9_w_wait   : cover property (@(posedge ACLK) disable iff (!ARESETN) wvalid ##1 wvalid);
    C10_ar_wait : cover property (@(posedge ACLK) disable iff (!ARESETN) arvalid ##1 arvalid);
  end
  C6_reset_when_busy : cover property (@(posedge ACLK) ARESETN && cmd_busy ##1 !ARESETN);

endmodule

// system module name in design.sv (axi_lite or axi4lite_demo)
`ifndef SYS_DUT
  `define SYS_DUT axi_lite
`endif

module tb_top;

  import axi_tb_pkg::*;

  clk_rst_if crif();

  axi_if #(.DW(DW), .AW(AW)) axi_bus (.ACLK(crif.clk), .ARESETN(crif.rst_n));
  cmd_if #(.DW(DW), .AW(AW)) cmd_bus (.ACLK(crif.clk), .ARESETN(crif.rst_n));
  axi_mon_if #(.DW(DW), .AW(AW)) sys_bus (.ACLK(crif.clk), .ARESETN(crif.rst_n));
  cmd_if #(.DW(DW), .AW(AW)) mst_cmd (.ACLK(crif.clk), .ARESETN(crif.rst_n));
  axi_slv_if #(.DW(DW), .AW(AW)) mst_bus (.ACLK(crif.clk), .ARESETN(crif.rst_n));

  // slave on its own
  axi4lite_1 #(
    .C_S_AXI_DATA_WIDTH(DW),
    .C_S_AXI_ADDR_WIDTH(AW),
    .C_NUM_REGS(NREGS)
  ) dut_slave (
    .S_AXI_ACLK   (crif.clk),
    .S_AXI_ARESETN(crif.rst_n),
    .S_AXI_AWADDR (axi_bus.AWADDR),
    .S_AXI_AWPROT (axi_bus.AWPROT),
    .S_AXI_AWVALID(axi_bus.AWVALID),
    .S_AXI_AWREADY(axi_bus.AWREADY),
    .S_AXI_WDATA  (axi_bus.WDATA),
    .S_AXI_WSTRB  (axi_bus.WSTRB),
    .S_AXI_WVALID (axi_bus.WVALID),
    .S_AXI_WREADY (axi_bus.WREADY),
    .S_AXI_BRESP  (axi_bus.BRESP),
    .S_AXI_BVALID (axi_bus.BVALID),
    .S_AXI_BREADY (axi_bus.BREADY),
    .S_AXI_ARADDR (axi_bus.ARADDR),
    .S_AXI_ARPROT (axi_bus.ARPROT),
    .S_AXI_ARVALID(axi_bus.ARVALID),
    .S_AXI_ARREADY(axi_bus.ARREADY),
    .S_AXI_RDATA  (axi_bus.RDATA),
    .S_AXI_RRESP  (axi_bus.RRESP),
    .S_AXI_RVALID (axi_bus.RVALID),
    .S_AXI_RREADY (axi_bus.RREADY)
  );

  // master + slave
  `SYS_DUT #(
    .C_S_AXI_DATA_WIDTH(DW),
    .C_S_AXI_ADDR_WIDTH(AW),
    .C_NUM_REGS(NREGS)
  ) dut_sys (
    .ACLK     (crif.clk),
    .ARESETN  (crif.rst_n),
    .cmd_start(cmd_bus.cmd_start),
    .cmd_write(cmd_bus.cmd_write),
    .cmd_addr (cmd_bus.cmd_addr),
    .cmd_wdata(cmd_bus.cmd_wdata),
    .cmd_wstrb(cmd_bus.cmd_wstrb),
    .cmd_busy (cmd_bus.cmd_busy),
    .cmd_done (cmd_bus.cmd_done),
    .cmd_rdata(cmd_bus.cmd_rdata),
    .cmd_resp (cmd_bus.cmd_resp)
  );

  // copy of the internal bus of axi_lite for the link monitor
  assign sys_bus.AWADDR  = dut_sys.axi_awaddr;
  assign sys_bus.AWPROT  = dut_sys.axi_awprot;
  assign sys_bus.AWVALID = dut_sys.axi_awvalid;
  assign sys_bus.AWREADY = dut_sys.axi_awready;
  assign sys_bus.WDATA   = dut_sys.axi_wdata;
  assign sys_bus.WSTRB   = dut_sys.axi_wstrb;
  assign sys_bus.WVALID  = dut_sys.axi_wvalid;
  assign sys_bus.WREADY  = dut_sys.axi_wready;
  assign sys_bus.BRESP   = dut_sys.axi_bresp;
  assign sys_bus.BVALID  = dut_sys.axi_bvalid;
  assign sys_bus.BREADY  = dut_sys.axi_bready;
  assign sys_bus.ARADDR  = dut_sys.axi_araddr;
  assign sys_bus.ARPROT  = dut_sys.axi_arprot;
  assign sys_bus.ARVALID = dut_sys.axi_arvalid;
  assign sys_bus.ARREADY = dut_sys.axi_arready;
  assign sys_bus.RDATA   = dut_sys.axi_rdata;
  assign sys_bus.RRESP   = dut_sys.axi_rresp;
  assign sys_bus.RVALID  = dut_sys.axi_rvalid;
  assign sys_bus.RREADY  = dut_sys.axi_rready;

  // master on its own, the TB is the slave
  axi4lite_master #(
    .C_M_AXI_DATA_WIDTH(DW),
    .C_M_AXI_ADDR_WIDTH(AW)
  ) dut_mst (
    .ACLK         (crif.clk),
    .ARESETN      (crif.rst_n),
    .cmd_start    (mst_cmd.cmd_start),
    .cmd_write    (mst_cmd.cmd_write),
    .cmd_addr     (mst_cmd.cmd_addr),
    .cmd_wdata    (mst_cmd.cmd_wdata),
    .cmd_wstrb    (mst_cmd.cmd_wstrb),
    .cmd_busy     (mst_cmd.cmd_busy),
    .cmd_done     (mst_cmd.cmd_done),
    .cmd_rdata    (mst_cmd.cmd_rdata),
    .cmd_resp     (mst_cmd.cmd_resp),
    .M_AXI_AWADDR (mst_bus.AWADDR),
    .M_AXI_AWPROT (mst_bus.AWPROT),
    .M_AXI_AWVALID(mst_bus.AWVALID),
    .M_AXI_AWREADY(mst_bus.AWREADY),
    .M_AXI_WDATA  (mst_bus.WDATA),
    .M_AXI_WSTRB  (mst_bus.WSTRB),
    .M_AXI_WVALID (mst_bus.WVALID),
    .M_AXI_WREADY (mst_bus.WREADY),
    .M_AXI_BRESP  (mst_bus.BRESP),
    .M_AXI_BVALID (mst_bus.BVALID),
    .M_AXI_BREADY (mst_bus.BREADY),
    .M_AXI_ARADDR (mst_bus.ARADDR),
    .M_AXI_ARPROT (mst_bus.ARPROT),
    .M_AXI_ARVALID(mst_bus.ARVALID),
    .M_AXI_ARREADY(mst_bus.ARREADY),
    .M_AXI_RDATA  (mst_bus.RDATA),
    .M_AXI_RRESP  (mst_bus.RRESP),
    .M_AXI_RVALID (mst_bus.RVALID),
    .M_AXI_RREADY (mst_bus.RREADY)
  );

  axi_sva #(.DW(DW), .AW(AW)) sva_slave (
    .ACLK(crif.clk), .ARESETN(crif.rst_n),
    .AWADDR(axi_bus.AWADDR), .AWPROT(axi_bus.AWPROT), .AWVALID(axi_bus.AWVALID), .AWREADY(axi_bus.AWREADY),
    .WDATA(axi_bus.WDATA), .WSTRB(axi_bus.WSTRB), .WVALID(axi_bus.WVALID), .WREADY(axi_bus.WREADY),
    .BRESP(axi_bus.BRESP), .BVALID(axi_bus.BVALID), .BREADY(axi_bus.BREADY),
    .ARADDR(axi_bus.ARADDR), .ARPROT(axi_bus.ARPROT), .ARVALID(axi_bus.ARVALID), .ARREADY(axi_bus.ARREADY),
    .RDATA(axi_bus.RDATA), .RRESP(axi_bus.RRESP), .RVALID(axi_bus.RVALID), .RREADY(axi_bus.RREADY)
  );

  // same checker on the internal bus of axi_lite (driven by the RTL master)
  axi_sva #(.DW(DW), .AW(AW), .OVERLAP_COVERS(0), .SKEW_COVERS(0)) sva_sys_bus (
    .ACLK(crif.clk), .ARESETN(crif.rst_n),
    .AWADDR(dut_sys.axi_awaddr), .AWPROT(dut_sys.axi_awprot),
    .AWVALID(dut_sys.axi_awvalid), .AWREADY(dut_sys.axi_awready),
    .WDATA(dut_sys.axi_wdata), .WSTRB(dut_sys.axi_wstrb),
    .WVALID(dut_sys.axi_wvalid), .WREADY(dut_sys.axi_wready),
    .BRESP(dut_sys.axi_bresp), .BVALID(dut_sys.axi_bvalid), .BREADY(dut_sys.axi_bready),
    .ARADDR(dut_sys.axi_araddr), .ARPROT(dut_sys.axi_arprot),
    .ARVALID(dut_sys.axi_arvalid), .ARREADY(dut_sys.axi_arready),
    .RDATA(dut_sys.axi_rdata), .RRESP(dut_sys.axi_rresp),
    .RVALID(dut_sys.axi_rvalid), .RREADY(dut_sys.axi_rready)
  );

  cmd_sva #(.AW(AW)) sva_cmd (
    .ACLK(crif.clk), .ARESETN(crif.rst_n),
    .cmd_start(cmd_bus.cmd_start), .cmd_write(cmd_bus.cmd_write),
    .cmd_busy(cmd_bus.cmd_busy), .cmd_done(cmd_bus.cmd_done), .cmd_resp(cmd_bus.cmd_resp),
    .awvalid(dut_sys.axi_awvalid), .wvalid(dut_sys.axi_wvalid), .awprot(dut_sys.axi_awprot),
    .arvalid(dut_sys.axi_arvalid), .arprot(dut_sys.axi_arprot),
    .bready(dut_sys.axi_bready), .rready(dut_sys.axi_rready)
  );

  // generic AXI rules only: the TB slave is allowed to behave differently from axi4lite_1
  axi_sva #(.DW(DW), .AW(AW), .DUT_CHECKS(0), .OVERLAP_COVERS(0)) sva_mst_bus (
    .ACLK(crif.clk), .ARESETN(crif.rst_n),
    .AWADDR(mst_bus.AWADDR), .AWPROT(mst_bus.AWPROT), .AWVALID(mst_bus.AWVALID), .AWREADY(mst_bus.AWREADY),
    .WDATA(mst_bus.WDATA), .WSTRB(mst_bus.WSTRB), .WVALID(mst_bus.WVALID), .WREADY(mst_bus.WREADY),
    .BRESP(mst_bus.BRESP), .BVALID(mst_bus.BVALID), .BREADY(mst_bus.BREADY),
    .ARADDR(mst_bus.ARADDR), .ARPROT(mst_bus.ARPROT), .ARVALID(mst_bus.ARVALID), .ARREADY(mst_bus.ARREADY),
    .RDATA(mst_bus.RDATA), .RRESP(mst_bus.RRESP), .RVALID(mst_bus.RVALID), .RREADY(mst_bus.RREADY)
  );

  cmd_sva #(.AW(AW), .FIXED_SLAVE(0)) sva_mst_cmd (
    .ACLK(crif.clk), .ARESETN(crif.rst_n),
    .cmd_start(mst_cmd.cmd_start), .cmd_write(mst_cmd.cmd_write),
    .cmd_busy(mst_cmd.cmd_busy), .cmd_done(mst_cmd.cmd_done), .cmd_resp(mst_cmd.cmd_resp),
    .awvalid(mst_bus.AWVALID), .wvalid(mst_bus.WVALID), .awprot(mst_bus.AWPROT),
    .arvalid(mst_bus.ARVALID), .arprot(mst_bus.ARPROT),
    .bready(mst_bus.BREADY), .rready(mst_bus.RREADY)
  );

  // +WAVES dumps waves: SHM for SimVision with +define+USE_SHM, dump.vcd otherwise
  // +WAVE_NS=<n> stops dumping after n ns
  initial begin
    longint wave_ns;
    wave_ns = 0;
    if ($test$plusargs("WAVES")) begin
`ifdef USE_SHM
      $shm_open("waves.shm");
      $shm_probe(tb_top, "AS");
`else
      $dumpfile("dump.vcd");
      $dumpvars(0, tb_top.dut_slave);
      $dumpvars(0, tb_top.dut_sys);
      $dumpvars(0, tb_top.dut_mst);
`endif
      if ($value$plusargs("WAVE_NS=%d", wave_ns) && wave_ns > 0) begin
        #(wave_ns * 1ns);
`ifdef USE_SHM
        $shm_close;
`else
        $dumpoff;
`endif
        $display("[waves] dumping stopped at %0t", $time);
      end
    end
  end
  end

  base_test test;
  tb_vifs   vifs;

  initial begin
    string tname;
    vifs = new();
    vifs.crst    = crif;
    vifs.slv_bus = axi_bus;
    vifs.sys_cmd = cmd_bus;
    vifs.sys_bus = sys_bus;
    vifs.mst_cmd = mst_cmd;
    vifs.mst_bus = mst_bus;
    if (!$value$plusargs("TEST=%s", tname)) tname = "test_regression";
    $display("DW=%0d AW=%0d NREGS=%0d TEST=%s", DW, AW, NREGS, tname);
    test = make_test(tname, vifs);
    if (test == null) $fatal(1, "unknown test %s", tname);
    test.run();
    void'(test.report());
    $finish;
  end

  initial begin
    #50ms;
    tb_error("tb_top", "timeout");
    if (test != null) void'(test.report());
    $finish;
  end

endmodule
