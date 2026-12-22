# ============================================================
# RV32I PIPELINED PROCESSOR
# OpenLane 1.0.2 / Sky130
# ============================================================

# ------------------------------------------------------------
# General
# ------------------------------------------------------------

set ::env(DESIGN_NAME) "rv32i_core"

set ::env(VERILOG_FILES) [list \
    $::env(DESIGN_DIR)/src/alu.v \
    $::env(DESIGN_DIR)/src/branch_unit.v \
    $::env(DESIGN_DIR)/src/control_unit.v \
    $::env(DESIGN_DIR)/src/forwarding_unit.v \
    $::env(DESIGN_DIR)/src/hazard_unit.v \
    $::env(DESIGN_DIR)/src/imm_gen.v \
    $::env(DESIGN_DIR)/src/register_file.v \
    $::env(DESIGN_DIR)/src/rv32i_core.v \
]

set ::env(PDK) "sky130A"

set ::env(STD_CELL_LIBRARY) "sky130_fd_sc_hd"


# ------------------------------------------------------------
# Clock / Timing
# ------------------------------------------------------------

set ::env(CLOCK_PORT) "clk"

# Initial target: 10 ns = 100 MHz
set ::env(CLOCK_PERIOD) "10.0"


# ------------------------------------------------------------
# Synthesis
# ------------------------------------------------------------

set ::env(SYNTH_STRATEGY) "DELAY 2"

set ::env(SYNTH_MAX_FANOUT) 6


# ------------------------------------------------------------
# Floorplanning
# ------------------------------------------------------------

set ::env(FP_CORE_UTIL) 30

set ::env(PL_TARGET_DENSITY) 0.40

set ::env(FP_ASPECT_RATIO) 1


# ------------------------------------------------------------
# Pin placement
# ------------------------------------------------------------

set ::env(FP_PIN_ORDER_CFG) \
    $::env(DESIGN_DIR)/pin_order.cfg


# ------------------------------------------------------------
# Placement
# ------------------------------------------------------------

set ::env(PL_TIME_DRIVEN) 1


# ------------------------------------------------------------
# Clock Tree Synthesis
# ------------------------------------------------------------

set ::env(RUN_CTS) 1


# ------------------------------------------------------------
# Routing
# ------------------------------------------------------------

set ::env(GLB_RT_MAXLAYER) 6

set ::env(ROUTING_CORES) 4


# ------------------------------------------------------------
# Signoff
# ------------------------------------------------------------

set ::env(RUN_DRC) 1

set ::env(RUN_LVS) 1

set ::env(RUN_MAGIC_DRC) 1

set ::env(QUIT_ON_MAGIC_DRC) 1

set ::env(QUIT_ON_LVS_ERROR) 1


# ------------------------------------------------------------
# Power
# ------------------------------------------------------------

set ::env(VDD_NETS) [list {vccd1}]

set ::env(GND_NETS) [list {vssd1}]

