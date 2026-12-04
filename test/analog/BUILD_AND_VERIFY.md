# CrossWalk front end: build and verify in xschem, one block at a time

Scope: the merged **S/H + CDAC** block and the **comparator** (repo folders `analog/cdac`, `analog/sample_hold`, `analog/comparator`, tests in `test/analog`).
Numbers come from the repo's `docs/spec.md`, `docs/interfaces.md` and `docs/verification.md` (as of Dec 4).

**Status: none of these testbenches has been run yet.** They were written without a SPICE install. Expect small ngspice syntax fixes the first time you run each one.

---

## 0. First: where the repo spec differs from the earlier draft design

Oscar's first-draft front-end design was made before the repo spec settled. Where the two differ, build to the repo.

| Item | Earlier draft | Repo (build to this) | What it means for you |
|---|---|---|---|
| Clock | 2 MHz, 500 ns per bit | **4 MHz, 250 ns per bit**, 2.5 us frame, 400 kS/s | Only **half a period (125 ns)** for FF + switch + CDAC settling. CDAC tau <= **16 ns**. |
| Comparator clock | separate `cmp_clk` = NOT clk | **shares `clk_sar`**: evaluates on one edge, SAR updates on the other | Same idea. The StrongARM evaluates while `clk_sar` is high. |
| Names | Vx, trial, comp | **`Vtop`, `Dtrial[7:0]`, `comp_bit`**; switches `S_in`, `S_vdd`, `S_gnd`, `S_top` | Use the repo names in every xschem cell and testbench. |
| comp polarity | comp = 1 when Vcm > Vx (keep) | **Proposed: `comp_bit` = 1 when Vtop > Vcm (clear the bit)** | No circuit change: wire the comparator `inp = Vtop`, `inn = Vcm`. Still to be agreed with the SAR owner. |
| Comparator offset | estimated sigma 1.4 mV | **3 sigma <= 3.5 mV, so sigma <= 1.17 mV** | The draft sizing likely **fails**. Start with M1/M2 = 40/1 um and M3/M4 = 8/0.3 um (estimated sigma about 1.0 mV) and let Monte Carlo decide. |
| Comparator noise | <= 0.3 to 0.5 mV | budget 2.0 mV rms (verification.md proposes < 0.5 mV) | The draft design should pass easily. |
| Vcm | on-chip 2 x 200k divider | owner TBD; **an ideal 0.9 V source is fine for early sims** | Use an ideal source until someone owns Vcm. |
| Switch-drive logic | inside the DRV | "not assigned yet" | Build it as its own cell (`cdac_timing` + per-bit logic) so it can move later. |

---

## 1. How to break it down

Build **bottom-up**. Every cell gets its own xschem schematic + symbol and its own testbench. Only move up a level once the level below passes at **typical** (tt, 1.8 V, 27 C).

```
shcdac  (S/H + CDAC, top)                    comparator  (top)
 ├─ cdac_timing   (clk_sh → sh_d1, sh_d1_n,   ├─ preamp     (M1 M2 MT MB R1 R2)
 │                 en, en_n, clk_sh_n)        ├─ strongarm  (M3–M9, S1–S4)
 ├─ S_top         (tg, Vtop ↔ Vcm)            └─ srlatch    (2 × nand2) + buffer (2 × inv)
 ├─ cdac_slice ×9 (nand2, nor2, S_vdd, S_gnd, S_in = tg)
 └─ cap array     (256 × unit MIM, 128C … 1C + dummy)
shared primitives: inv, nand2, nor2, tg  (build once, reuse everywhere)
```

Rule of thumb from your lead: **when something breaks, you want it to break in the smallest cell possible.**

## 2. The build-and-verify ladder

| # | Build (xschem cell) | Testbench (`test/analog/tb/`) | Pass (typical first) | Repo row |
|---|---|---|---|---|
| 0 | Tool check: one `nfet_01v8`, one `inv` | your own: Id–Vds curve, inverter VTC | Curves look right; corners switch | – |
| 1 | `tg` (S_in, S_top), output devices (S_vdd PMOS, S_gnd NMOS) | `01_tg_ron.spice` | S_in(b7) Ron_max <= 3.9 kΩ over 0–1.8 V; S_top Ron <= 1 kΩ at 0.9 V; S_vdd/S_gnd(b7) <= 12 kΩ | S/H, CDAC |
| 2 | `cdac_timing` | `02_switch_timing.spice` | S_top opens before S_in, S_in before S_vdd/S_gnd; drivers off before S_in closes; every gap > 200 ps | (interfaces.md rule) |
| 3 | `cdac_slice` (one bit: logic + 3 switches) | `03_slice_states.spice` | Bottom plate = Vin / VDD / 0 in the right phases; settles to 0.5 mV within 115 ns; no shoot-through spikes | CDAC |
| 4 | Cap array alone with **ideal** switches, then `shcdac` with the real slices | `04_cdac_sweep.spice` + `tools/dnl_inl.py` | All 256 levels; \|DNL\|, \|INL\| < 0.5 LSB; no missing codes | CDAC |
| 4b | `shcdac` | `05_msb_step.spice` | 0.9 V and 0.45 V steps settle to 0.5 mV within 115 ns | CDAC (tau <= 16 ns) |
| 5 | `shcdac` + pad model (500 Ω, 5 pF) | `06_sample_accuracy.spice` | Error spread over Vin <= 0.5 mV (signal-dependent); mean <= 1 mV; full-scale acquisition inside P0 | Sample/hold |
| 6 | `preamp` | `07_preamp.spice` | CM 1.3–1.6 V, gain 4–8, f3dB >= 20 MHz, input noise <= 0.5 mV rms | Comparator |
| 7 | `strongarm` + `srlatch` → `comparator` | `08_comp_delay.spice` | Toggles correctly down to 0.1 mV; delay <= 100 ns (expect a few ns); comp_bit held during precharge | Comparator |
| 7b | `comparator` | `09_comp_offset_mc.spice` | Monte Carlo: 3 sigma offset <= 3.5 mV | Comparator |
| 7c | `comparator` + floating 2.56 pF | `10_kickback.spice` | Residual kick on Vtop <= 0.5 mV | Comparator |
| 8 | `shcdac` + `comparator` + ideal SAR | `11_frontend_seq.spice` + `tools/gen_trial_pwl.py` | comp_bit sequence matches the ideal SAR for ~10 Vin values (rails, mid-codes, 0.2 LSB from a code edge) | Full ADC (pre-SAR) |
| 9 | Steps 1–8 across corners + Monte Carlo | same files, change the corner/supply/temp | Same pass criteria at tt/ss/ff/sf/fs × 1.7/1.8/1.9 V × −40/27/125 C | verification.md "Corners" |
| 10 | Closed loop with the digital team's `sar.v` (ngspice d_cosim / Verilator), then post-layout | – | DNL/INL ramp, ENOB with an FFT | Full ADC checks |

### Two habits that save the most time
1. **Swap in one real block at a time.** For example, in step 4 first prove the capacitor array with ideal switches (`.model SW`). Only then put the real `cdac_slice` cells in. If the DNL gets worse, the switches are the cause, not the capacitors.
2. **Keep the ideal versions** (ideal switch, ideal comparator `B` source, ideal 0.9 V Vcm) as alternate symbols. You'll keep using them to isolate failures.

## 3. xschem workflow for each cell

1. Draw the cell in its block folder (e.g. `analog/cdac/cdac_slice.sch`). Use `sky130_fd_pr/nfet_01v8.sym` / `pfet_01v8.sym`, and set W, L and nf on each device.
2. **Make the symbol:** Symbol → *Make symbol from schematic*. Put the pins in the order listed at the top of the matching testbench file (e.g. `cdac_slice  bp dtrial vin sh_d1 sh_d1_n en en_n vref vdd vss`).
3. Make the **testbench schematic** in `test/analog/<block>/tb_<cell>.sch`:
   - Place your symbol, plus the sources shown in the `.spice` file. Or paste the source lines into a `code_shown.sym` block, which is faster.
   - Add `sky130_fd_pr/corner.sym` (sets the `.lib` corner). Alternatively paste `00_common.spice`.
   - Paste the `.control … .endc` part into a second `code_shown.sym` block.
4. **Netlist → Simulate.** Read the `print`/`meas` output in the ngspice console. Add an xschem graph (`devices/launcher.sym` + graph) if you want waveforms in the schematic.
5. When it passes, record it (section 5) and move up the ladder.

## 4. Corners and Monte Carlo (after typical passes)

- **Corners:** change the corner in `corner.sym` (tt, ss, ff, sf, fs), the `VDD` value (1.7 / 1.8 / 1.9), and `.temp` (−40 / 27 / 125). The worst cases are usually **ss / 1.7 V / 125 C** for settling and Ron, and **ff / 125 C** for leakage and droop.
- **Monte Carlo:** needed for the CDAC (matching) and the comparator (offset). Use the PDK's mismatch-enabled sections (look for `_mm` in `sky130.lib.spice` and check how your PDK version enables mismatch). 200 runs gives sigma to about ±10 %.
  - Cross-check the CDAC against the behavioral model `tools/sar_sim.py`. At sigma_unit = 0.9 % it predicts a 99th-percentile |DNL| of about 0.37 LSB.

## 5. Recording results (from the repo's verification.md)

For each block README (`analog/cdac/README.md`, `analog/comparator/README.md`, `analog/sample_hold/README.md`):
- The test, the conditions (corner, VDD, temperature) and the numbers, plus a plot or table.
- Which row of the verification.md table it covers.
- In the pull request, list which checks pass.

## 6. Files in `test/analog/`

| File | What it does |
|---|---|
| `tb/00_common.spice` … `tb/11_frontend_seq.spice` | One testbench per ladder step. The DUT line is commented out because xschem places your symbol. |
| `tools/dnl_inl.py` | Reads the `wrdata` dump from step 4 and prints level error, DNL, INL, missing codes and worst settling time. Self-tested on a synthetic waveform. |
| `tools/sar_sim.py` | Behavioral Python model of the S/H + CDAC + comparator (mismatch, kT/C, comparator noise/offset). It gives the ENOB and DNL estimates. |
| `tools/gen_trial_pwl.py` | Given Vin, prints the ideal-SAR `Dtrial` PWL sources and the expected `comp_bit` per period, plus `.meas` lines. Uses the repo's proposed polarity and 4 MHz timing. |
