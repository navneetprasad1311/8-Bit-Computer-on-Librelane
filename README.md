![Flow](https://img.shields.io/badge/flow-LibreLane-blue)
![PDK](https://img.shields.io/badge/PDK-SkyWater%20SKY130-orange)
![Signoff](https://img.shields.io/badge/signoff-clean-brightgreen)

# RTL-to-GDSII Implementation — `8 Bit Computer`

<img width="1000" height="1000" alt="cpu_top" src="https://github.com/user-attachments/assets/f4067d79-61c8-43de-8c53-6c3925896d13" />

**Flow:** LibreLane (successor to OpenLane 2) &nbsp;|&nbsp; **PDK:** SkyWater SKY130 (`sky130A`) &nbsp;|&nbsp; **Standard Cell Library:** `sky130_fd_sc_hd`

---

## 1. Project Overview

This repository documents the complete RTL-to-GDSII (RTL2GDS) physical implementation of the `cpu_top` design, carried out using the LibreLane flow on the open-source SkyWater SKY130 process design kit. The scope covers synthesis, floorplanning, placement, clock tree synthesis, routing, and full physical signoff (DRC, LVS, antenna, XOR), producing a manufacturable GDSII layout.

The README is organized around the flow configuration and the resulting implementation metrics, since these define the physical characteristics and quality of the final layout.

---

## 2. Design Description

| Attribute | Value |
|---|---|
| Top-level module | `cpu_top` |
| Clock port | `clk` |
| Target clock period | 25 ns (40 MHz) |
| Power/ground nets | `vdd` / `vss` |
| I/O pin count | 34 |
| Hard macros | None (pure standard-cell implementation) |
| Synthesis hierarchy | Flattened |

---

## 3. Environment

The implementation environment is provisioned through a **Nix Shell**, which resolves a reproducible, version-pinned toolchain (Yosys, OpenROAD, Magic, Netgen, KLayout) required by LibreLane. All flow stages in this repository were executed within this environment to ensure tool-version consistency and result reproducibility.

---

## 4. RTL-to-GDS Flow

| Stage | Engine |
|---|---|
| RTL | Verilog source, `cpu_top` |
| Synthesis | Yosys |
| Floorplanning & PDN generation | OpenROAD |
| Placement | OpenROAD (global + detailed) |
| Clock Tree Synthesis | OpenROAD |
| Timing repair (resizing) | OpenROAD |
| Global & detailed routing | OpenROAD |
| Signoff (DRC / LVS / antenna / XOR) | Magic, KLayout, Netgen |
| GDSII streamout | Magic / KLayout |

---

## 5. Configuration Overview

The following parameters, drawn from `config.json`, materially influence the implementation and its results. Parameters left at LibreLane defaults and without direct bearing on this design's outcome are omitted.

### 5.1 Design & Technology Setup

| Parameter | Value | Effect |
|---|---|---|
| `DESIGN_NAME` | `cpu_top` | Top-level module identifier for the flow |
| `PDK` | `sky130A` | Target process design kit |
| `CLOCK_PORT` / `CLOCK_PERIOD` | `clk` / 25 ns | Defines the primary clock and the 40 MHz timing target used throughout PnR and STA |
| `VDD_NETS` / `GND_NETS` | `vdd` / `vss` | Power/ground net names used for PDN generation and LVS matching |
| `VERILOG_POWER_DEFINE` | `USE_POWER_PINS` | Enables explicit power-pin connectivity in the synthesized netlist |

### 5.2 RTL Linting

| Parameter | Value | Effect |
|---|---|---|
| `LINTER_ERROR_ON_LATCH` | `true` | Fails the flow on inferred latches, enforcing a fully synchronous design |
| `LINTER_ERROR_ON_MULTIDRIVEN` | `true` | Fails the flow on multiply-driven nets, catching unintended net conflicts prior to synthesis |

### 5.3 Synthesis

| Parameter | Value | Effect |
|---|---|---|
| `SYNTH_STRATEGY` | `AREA 0` | Directs Yosys/ABC technology mapping to prioritize area minimization |
| `SYNTH_HIERARCHY_MODE` | `flatten` | Flattens module hierarchy prior to mapping, permitting cross-module optimization |
| `SYNTH_SHARE_RESOURCES` | `true` | Enables sharing of functionally equivalent operators to reduce cell count |
| `SYNTH_ADDER_TYPE` | `YOSYS` | Uses Yosys's native adder inference rather than a Booth or custom adder architecture |
| `SYNTH_TIE_UNDEFINED` | `low` | Ties undriven/undefined signals to logic 0 |

### 5.4 Floorplanning

| Parameter | Value | Effect |
|---|---|---|
| `FP_SIZING` | `absolute` | Die and core dimensions are set explicitly rather than derived from a utilization target |
| `DIE_AREA` | `[0, 0, 170, 170]` | 170 µm × 170 µm die (28,900 µm²) |
| `CORE_AREA` | `[10, 10, 160, 160]` | 150 µm × 150 µm core region, with a 10 µm margin on all edges for the PDN ring and I/O routing |
| `FP_ASPECT_RATIO` | 1 | Square floorplan |

Because `FP_SIZING` is `absolute`, `DIE_AREA`/`CORE_AREA` are the operative sizing parameters; `FP_CORE_UTIL` (75) is configured but not the active driver of floorplan geometry in this mode. Achieved core utilization is reported in [Section 6](#6-results-and-metrics).

### 5.5 Power Distribution Network

| Parameter | Value | Effect |
|---|---|---|
| `FP_PDN_CORE_RING` / `FP_PDN_ENABLE_RAILS` | `true` / `true` | Generates a core power ring and standard-cell row rails |
| `FP_PDN_HORIZONTAL_LAYER` / `FP_PDN_VERTICAL_LAYER` | `met5` / `met4` | Metal layers used for the PDN ring |
| Ring width / spacing | 3.1 µm / 1.7 µm | Core ring conductor width and spacing |
| `PDN_VPITCH` / `PDN_HPITCH` | 36.965 µm | Strap pitch on the vertical/horizontal PDN layers |
| `PDN_VWIDTH` / `PDN_HWIDTH` | 1.6 µm | Strap conductor width |

### 5.6 I/O Pin Placement

| Parameter | Value | Effect |
|---|---|---|
| `IO_PIN_PLACEMENT_MODE` | `matching` | Pin order is taken from an external configuration file rather than placed automatically |
| `IO_PIN_ORDER_CFG` | `cons/pin_order.cfg` | Defines the fixed I/O pin sequence per die edge |
| `IO_PIN_H_LAYER` / `IO_PIN_V_LAYER` | `met3` / `met2` | Metal layers for horizontal/vertical I/O pin routing |

### 5.7 Placement

| Parameter | Value | Effect |
|---|---|---|
| `PL_TARGET_DENSITY_PCT` | 60 | Target density passed to the global placer |
| `PL_TIMING_DRIVEN` | `false` | Global placement optimizes wirelength/routability rather than timing directly |
| `PL_ROUTABILITY_DRIVEN` | `true` | Placement includes congestion-aware adjustment to reduce downstream routing violations |
| `PL_WIRE_LENGTH_COEF` | 0.25 | Wirelength weighting in the analytical placer's objective function |
| `PL_MAX_DISPLACEMENT_X` / `_Y` | 500 µm / 100 µm | Maximum permitted cell movement during legalization |

With `PL_TIMING_DRIVEN` disabled, timing closure is deferred to the post-placement and post-routing resizer stages (Section 5.9) rather than being optimized during initial placement.

### 5.8 Clock Tree Synthesis

| Parameter | Value | Effect |
|---|---|---|
| `CTS_APPLY_NDR` | `half` | Applies a half-width/spacing non-default routing rule to clock-tree nets, reducing clock net resistance and coupling |
| `CTS_SINK_CLUSTERING_ENABLE` | `true` | Clusters nearby flip-flop clock pins prior to tree construction, reducing buffer count and skew |

### 5.9 Timing Repair (Resizer)

| Parameter | Value | Effect |
|---|---|---|
| `DESIGN_REPAIR_MAX_SLEW_PCT` / `MAX_CAP_PCT` | 20 / 20 | Slew/capacitance repair margin applied post-global-placement |
| `GRT_DESIGN_REPAIR_MAX_SLEW_PCT` / `MAX_CAP_PCT` | 10 / 10 | Tighter slew/capacitance repair margin applied post-global-routing |
| `PL_RESIZER_SETUP_SLACK_MARGIN` / `HOLD_SLACK_MARGIN` | 0.05 ns / 0.10 ns | Target slack margins for post-CTS resizer repair |
| `GRT_RESIZER_SETUP_SLACK_MARGIN` / `HOLD_SLACK_MARGIN` | 0.025 ns / 0.05 ns | Target slack margins for post-global-routing resizer repair |

### 5.10 Routing

| Parameter | Value | Effect |
|---|---|---|
| `GRT_ADJUSTMENT` | 0.3 | Congestion margin applied to global-routing resource capacity |
| `DRT_OPT_ITERS` | 64 | Maximum detailed-routing optimization iterations |
| `DIODE_ON_PORTS` | `none` | No antenna diodes inserted at top-level ports by default |
| `GRT_ANTENNA_REPAIR_ITERS` / `DRT_ANTENNA_REPAIR_ITERS` | 3 / 3 | Iteration limits for antenna-violation repair at global and detailed routing stages |

### 5.11 Signoff Gating

All signoff checkers (`ERROR_ON_MAGIC_DRC`, `ERROR_ON_KLAYOUT_DRC`, `ERROR_ON_LVS_ERROR`, `ERROR_ON_XOR_ERROR`, `ERROR_ON_PDN_VIOLATIONS`, `ERROR_ON_TR_DRC`, `ERROR_ON_DISCONNECTED_PINS`, `ERROR_ON_ILLEGAL_OVERLAPS`) are configured to hard-fail the flow on any violation. The flow therefore only completes successfully if DRC, LVS, antenna, XOR, and PDN checks are fully clean.

---

## 6. Results and Metrics

All values below are drawn from the flow's exported `metrics.csv`.

### 6.1 Physical Implementation

| Metric | Value |
|---|---|
| Die area | 170 × 170 µm (28,900 µm²) |
| Core area (configured) | 150 × 150 µm (22,500 µm²) |
| Core area (achieved, row-snapped) | 21,958.6 µm² |
| Core utilization | 52.22 % |
| I/O pins | 34 |
| Placement rows | 54 |
| Total instances | 4,183 |
| Standard-cell area | 11,467.2 µm² |
| — Sequential cells | 185 |
| — Multi-input combinational cells | 544 |
| — Inverters | 14 |
| — Clock buffers / inverters | 18 / 14 |
| — Timing-repair buffers | 35 |
| — Hold buffers | 2 |
| — Tap cells | 308 |
| Fill cells | 3,065 |
| Max legalization displacement | 10.92 µm (mean 0.018 µm) |

### 6.2 Power (`nom_tt_025C_1v80` corner)

| Component | Power |
|---|---|
| Internal | 2.131 mW |
| Switching | 1.440 mW |
| Leakage | 19.85 nW |
| **Total** | **3.570 mW** |

### 6.3 Timing — 9 PVT Corners

| Corner | Setup WS (ns) | Hold WS (ns) | Setup Viol. | Hold Viol. |
|---|---:|---:|---:|---:|
| nom_tt_025C_1v80 | 5.097 | 0.301 | 0 | 0 |
| nom_ss_100C_1v60 | 0.024 | 0.818 | 0 | 0 |
| nom_ff_n40C_1v95 | 6.998 | 0.114 | 0 | 0 |
| min_tt_025C_1v80 | 5.120 | 0.299 | 0 | 0 |
| min_ss_100C_1v60 | 0.073 | 0.814 | 0 | 0 |
| min_ff_n40C_1v95 | 7.013 | 0.112 | 0 | 0 |
| max_tt_025C_1v80 | 5.071 | 0.303 | 0 | 0 |
| **max_ss_100C_1v60** | **-0.033** | 0.821 | **1** | 0 |
| max_ff_n40C_1v95 | 6.980 | 0.116 | 0 | 0 |

**Worst-case rollup:** Setup WNS = -0.033 ns, TNS = -0.033 ns (1 violating path, `max_ss_100C_1v60` corner). Hold WNS = 0 ns, TNS = 0 ns (clean on all corners). Maximum transition and maximum capacitance checks report 0 violations on every corner. Worst-case clock skew is approximately ±0.21–0.23 ns across all corners.

### 6.4 Routing

| Metric | Value |
|---|---|
| Final routed wirelength | 27,825 µm |
| Max net length | 542.15 µm |
| Routed nets | 813 signal + 2 special |
| Vias (final route) | 6,781 (all single-cut) |
| Detailed-route DRC errors (final) | 0 |

### 6.5 Signoff / Verification

| Check | Result |
|---|---|
| Magic DRC | 0 errors |
| KLayout DRC | 0 errors |
| LVS | Clean (0 mismatches) |
| XOR (layout consistency) | 0 differences |
| Antenna violations | 0 |
| PDN violations | 0 |
| Disconnected pins | 0 |
| Worst IR drop | 0.167 mV (avg. 0.044 mV) on a 1.8 V rail |

### 6.6 Runtime

Per-stage runtime is not captured in the exported `metrics.csv`/`metrics.json`; stage-level timing, if required, is available in the flow's per-run log output (`runs/<tag>/info.log`).

---

## 7. Directory Structure

```
.
├── config.json               # LibreLane flow configuration
├── *.v                      # RTL sources (VERILOG_FILES: dir::*.v)
├── cons/
│   ├── signoff.sdc            # Timing constraints (PNR_SDC_FILE / SIGNOFF_SDC_FILE)
│   └── pin_order.cfg          # Fixed I/O pin placement (IO_PIN_ORDER_CFG)
├── signoff/
│   ├── metrics.json            # Full LibreLane run metrics
│   └── metrics.csv
├── runs/                    # LibreLane flow outputs (synthesis, PnR, GDS, reports)
└── README.md
```

---

## 8. References

- LibreLane — RTL-to-GDSII flow infrastructure, successor to OpenLane 2: https://github.com/librelane/librelane
- OpenROAD — floorplanning, placement, CTS, routing, STA: https://theopenroadproject.org/
- Yosys — RTL synthesis: https://github.com/YosysHQ/yosys
- Magic / KLayout — physical layout, DRC: http://opencircuitdesign.com/magic/ , https://www.klayout.de/
- Netgen — LVS: http://opencircuitdesign.com/netgen/
- SkyWater SKY130 PDK: https://github.com/google/skywater-pdk
