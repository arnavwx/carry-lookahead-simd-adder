# Carry Look-Ahead Adder

**Registered 4-bit CMOS datapath and reconfigurable 8-bit SIMD adder, implemented from transistor-level circuits through physical layout and FPGA validation.**

**Tools & platforms:** `Verilog` · `Icarus Verilog` · `ngspice` · `Magic` · `Vivado` · `Spartan-7 FPGA`

**Core skills:** **CMOS circuit design** · **Physical layout & parasitic extraction** · **Timing & power analysis** · **RTL verification** · **FPGA implementation**

The 170-transistor carry look-ahead core is extended to a 348-transistor registered datapath by adding nine launch and five capture 12T true single-phase clock (TSPC) flip-flops, plus five output inverter loads. An 8-bit SIMD extension supports either one 8-bit addition or two independent 4-bit additions. The implementation covers transistor sizing, hierarchical layout, parasitic extraction, timing and power characterization, exhaustive RTL verification, and board-level demonstration.

- **CMOS operating point:** verified registered operation at a **1.78 ns post-layout period** under the nominal simulation conditions below.
- **Arithmetic verification:** **512 CLA and 262,144 SIMD combinations** checked exhaustively against arithmetic reference models.
- **FPGA implementation:** synthesized and routed for a Spartan-7 with a **100 MHz clock constraint**; board photos and oscilloscope captures document operation.

[Design report](report.pdf) · [Schematic and layout PDF](schematic-layout.pdf) · [RTL and testbenches](hardware/fpga/) · [Hardware evidence](hardware/fpga/images/)

## Schematic and physical layout

### Transistor schematic

[![Complete 348-transistor registered carry look-ahead adder schematic](hardware/cla4/ngspice/schematic/cla-schematic.png)](schematic-layout.pdf#page=1)

The registered circuit contains nine launch DFFs, the combinational core, five capture DFFs, and five output inverter loads. An operation launches at one rising edge and is captured at the next.

```text
A[3:0], B[3:0], C₀ → Launch registers → Carry look-ahead core → Capture registers → S[3:0], C₄
```

[Schematic netlists](hardware/cla4/ngspice/schematic/) · [Full-resolution schematic](hardware/cla4/ngspice/schematic/cla-schematic.png)

### Physical layout

[![Annotated physical layout of the registered carry look-ahead adder](hardware/cla4/magic-layouts/layout_images/cla-layout.png)](schematic-layout.pdf#page=2)

The layout follows the datapath from launch registers through leaf logic, prefix and carry stages, transmission-gate sums, and capture registers. Its bounding box is **197.10 × 237.60 µm** at λ = 0.09 µm.

[Layout source files](hardware/cla4/magic-layouts/) · [Full-resolution layout](hardware/cla4/magic-layouts/layout_images/cla-layout.png)

The [combined PDF](schematic-layout.pdf) contains the transistor schematic on page 1, the registered physical layout on page 2, and the layer key and cell layouts on page 3.

## Implementation decisions

| Decision | Engineering rationale | Implementation and evidence |
| --- | --- | --- |
| Sparse prefix carries with OR propagation | Carry generation uses `G = A AND B` and `P = A OR B` for bits 0–2, allowing NAND/NOR and AOI/OAI stages. Bit 3 reuses its XOR half-sum for propagation. | [170T core](hardware/cla4/ngspice/schematic/cla_dual_fast_b.spice) |
| Transmission-gate sums | Reuses the available half-sum and complementary carry signals for a compact sum implementation. | [Primitive circuits](hardware/cla4/ngspice/schematic/primitives.spice) |
| 12T TSPC registers | Uses one clock phase for launch and capture. Evaluation-device resizing addresses falling-output contention; rising and falling timing are characterized separately. | [Register circuit](hardware/cla4/magic-layouts/cells/tspc_dff.mag), [timing evidence](hardware/cla4/ngspice/plots/register-timing/) |
| Hierarchical physical design | Separates reusable cells, functional modules, and integrated macros. Extracted capacitance exposes the effect of routing and loading on timing. | [Layout hierarchy](hardware/cla4/magic-layouts/), [extracted netlists](hardware/cla4/ngspice/extracted/) |
| Carry gating for SIMD | An 8T gate controls the carry between two 4-bit cores. `Mode = 0` couples the lanes; `Mode = 1` sets the upper carry-in to zero. Mode is registered with operands in the RTL pipeline. | [SIMD circuits](hardware/simd8/ngspice/schematic/), [RTL](hardware/fpga/verilog/simd_cla8.v) |

The direct 8-bit baseline contains 340 transistors; the reconfigurable SIMD implementation contains 348. External carry-in applies only to the lower lane in independent mode, and both lane carry-outs remain observable.

## Measured results

CMOS results use the supplied 180 nm model at **1.8 V and 27 °C**. The [design report](report.pdf) describes the stimuli and measurement definitions.

| CMOS measurement | Before layout | After extraction | Evidence |
| --- | --- | --- | --- |
| Screened worst 4-bit core delay | 388.83 ps | 1,146.30 ps | [Critical-path plots](hardware/cla4/ngspice/plots/critical-path/) |
| Verified registered clock period | 869.565 ps | 1,780 ps | [Pipeline boundary cases](hardware/cla4/ngspice/plots/pipeline-verification/) |
| Registered power at the respective periods above | 0.7621 mW | 0.9833 mW | [Power measurements](hardware/cla4/ngspice/plots/power-analysis/) |

The retained **1,775 ps failing case** bounds the tested post-layout operating point. Power values above use different clock periods; matched-period comparison data is also retained in the power-analysis folder.

| Extracted 8-bit implementation | Screened worst delay | Ten-cycle average power at a common 3,250 ps period |
| --- | --- | --- |
| Direct baseline | 2,817.45 ps | 506.47 µW |
| SIMD, coupled lanes | 2,459.48 ps | 534.29 µW |
| SIMD, independent lanes | 1,140.18 ps | 400.36 µW |

[SIMD delay comparison](hardware/simd8/ngspice/plots/critical_path_comparison.png) · [SIMD power comparison](hardware/simd8/ngspice/plots/power_comparison.png)

The report attributes the coupled SIMD timing improvement to interstage loading and drive partitioning. This result describes these layouts and screened transitions, rather than a general speed advantage from adding a carry gate.

The FPGA implementation targets `xc7s50csga324-1`. The report records setup slack of **6.317 ns for CLA** and **5.306 ns for SIMD** against the **10 ns clock constraint**. These are FPGA implementation results, separate from the CMOS timing above.

**Measurement scope:** extraction includes capacitance without extracted interconnect resistance. The CMOS results cover nominal conditions and tested stimuli, rather than a complete process, voltage, and temperature sweep. Reported DRC and sizing checks are documented in the report; the repository link checks do not constitute a new physical signoff.

## Hardware demonstration

The Real Digital Boolean board exposes operands on switches, results on LEDs, and selected signals on Pmod pins. Board wrappers synchronize button controls and provide a divided 1 kHz carry-in stimulus for scope observation.

| FPGA board setup | Carry and sum observed on the oscilloscope |
| --- | --- |
| [<img src="hardware/fpga/images/board/cla-2-board_1.jpg" width="420" alt="Real Digital Boolean Spartan-7 board with switches, LEDs, and Pmod connections">](hardware/fpga/images/board/cla-2-board_1.jpg) | [<img src="hardware/fpga/images/dso/cla-2-C4_vs_S3_a.jpg" width="560" alt="Oscilloscope capture showing carry-out and sum-bit transitions in opposite directions at approximately 1 kHz">](hardware/fpga/images/dso/cla-2-C4_vs_S3_a.jpg) |

For `A = F`, `B = 0`, toggling carry-in changes the four-bit result between `C₄:S = 0:F` and `1:0`; carry-out and S₃ therefore switch in opposite directions. The scope capture shows that functional relationship. Its timebase demonstrates the stimulus and output behavior, rather than resolving transistor-level propagation delay.

[Board photos](hardware/fpga/images/board/) · [All scope captures](hardware/fpga/images/dso/) · [Board wrappers](hardware/fpga/vivado/wrappers/) · [Pin and clock constraints](hardware/fpga/vivado/xdc/)

## Reproduce the verification

Run the commands below from the repository root. They use the committed circuit and RTL files directly and do not depend on local helper scripts.

| Task | Tool |
| --- | --- |
| RTL simulation | Icarus Verilog 12.0 (`iverilog`, `vvp`) |
| Circuit simulation | ngspice 45.2; graphical display for waveform windows |
| Layout inspection | Magic 8.3.684; graphical display for the editor |
| FPGA build or programming | Vivado targeting `xc7s50csga324-1`; Boolean board for hardware checks |

### RTL arithmetic

```bash
mkdir -p build/rtl
iverilog -g2012 -Wall -s tb_comb_truth -o build/rtl/tb_comb_truth.vvp \
  hardware/fpga/verilog/*.v hardware/fpga/vivado/wrappers/*.v \
  hardware/fpga/tb/tb_comb_truth.v
vvp build/rtl/tb_comb_truth.vvp
```

Expected output includes `PASS: standalone cla_adder, 512 exhaustive vectors` and `PASS: standalone simd_cla8, 262144 exhaustive vectors`.

The [eight testbenches](hardware/fpga/tb/) also cover registered arithmetic, reset, mode alignment, Pmod mapping, synchronized controls, and automatic carry stimulus. To compile another bench, replace `tb_comb_truth` in the command with its module and filename.

### Extracted circuit timing

These interactive examples open the saved carry-propagation waveforms. Each runs from its own `sims/` directory so relative `.include` paths resolve correctly.

```bash
# Four-bit core: carry-in to sum and carry outputs
(
  cd hardware/cla4/ngspice/sims
  ngspice core_carry_propagation_postlayout.cir
)

# Coupled SIMD: carry-in to S7
(
  cd hardware/simd8/ngspice/sims
  ngspice simd_coupled_carry_to_sum7_postlayout.cir
)
```

The first deck measures approximately **1,074.27 ps** for rising C₀ to falling S₃ and **1,089.98 ps** for falling C₀ to rising S₃. The second measures approximately **1,751.56 ps** for rising C₀ to falling S₇. Exit ngspice with `quit` before starting the next example.

### Physical layout

```bash
# Registered four-bit top
(
  cd hardware/cla4/magic-layouts/top
  magic -T ../../../models/SCN6M_DEEP.09.tech27 top_cla4_reg.mag
)

# Reconfigurable eight-bit top
(
  cd hardware/simd8/magic-layouts
  magic -T ../../models/SCN6M_DEEP.09.tech27 simd_cla8.mag
)
```

The saved hierarchy paths resolve relative to the loaded cell directories. The four-bit folder contains the primitive cells, functional modules, and integrated macros; the SIMD top references the same four-bit core.

## Repository structure

```text
report.pdf                      Design analysis, measurements, and hardware results
schematic-layout.pdf            Schematic, physical layout, layer key, and cell details
hardware/
  cla4/
    magic-layouts/              Primitive cells, modules, top-level macros
      layout_images/            Saved layouts and annotated layout preview
    ngspice/                    Schematic/extracted netlists, simulation decks, plots
      schematic/                Transistor netlists and annotated schematic image
  simd8/
    magic-layouts/              Baseline, carry gate, SIMD macro, saved image
    ngspice/                    Baseline/SIMD netlists, simulation decks, comparison plots
  fpga/                         RTL, testbenches, board wrappers, XDC, bitstreams, photos
  models/                       Shared SPICE model card and layout technology file
```
