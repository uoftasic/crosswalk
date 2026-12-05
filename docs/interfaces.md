# CrossWalk interface table

**Supply:** 1.8 V (Vref = VDD). All digital signals are 0 to 1.8 V.

| Signal | Type | From | To | Notes |
|---|---|---|---|---|
| `Vin` | analog | external pin | S/H + CDAC | input voltage, single-ended, 0 to Vref |
| `Vref` | analog | supply | S/H + CDAC | = VDD |
| `Vcm` | analog | supply or bias (TBD) | S/H + CDAC, Comparator | Vref / 2 = 0.9 V |
| `clk_in` | clock | external pin | Clocks | 4 MHz (proposed) |
| `clk_sar` | clock | Clocks | SAR logic, Comparator, CDAC switch logic | 4 MHz, 100 ns high, 150 ns low |
| `clk_sh` | clock | Clocks | S/H + CDAC | high for the first 100 ns of P0 only, 400 kHz |
| `rst_n` | digital | Clocks | SAR logic | active-low: low during P0, high during P1 to P9 |
| `Dtrial[7:0]` | digital, 8-bit | SAR logic | CDAC switch logic | trial code |
| `Vdac` | analog | S/H + CDAC | Comparator | CDAC top plate, compared against `Vcm` |
| `comp_bit` | digital | Comparator (latched) | SAR logic | 1 = `Vdac` below `Vcm` (keep the bit) |
| `final_code[7:0]` | digital, 8-bit | SAR logic | Output register | unsigned binary |
| `clk_door` | clock | Clocks | Output register | high during P9, captures on its rising edge, 400 kHz |
| `D[7:0]` | digital, 8-bit | Output register | external pins | final output, unsigned binary |

## Clock edges

| Edge | Action |
|---|---|
| `clk_sar` rising | Comparator fires |
| `clk_sar` high (100 ns) | Comparator resolves and the output latch holds the result |
| `clk_sar` falling | SAR logic latches `comp_bit`, keeps or clears the current bit, sets the next trial bit |
| `clk_sar` low (150 ns) | CDAC switches flip and `Vdac` settles |

## Frame (10 slots of 250 ns = 2.5 us)

| Slot | `clk_sar` high | `clk_sar` low |
|---|---|---|
| P0 | `clk_sh` high: sample `Vin`. `rst_n` low: SAR logic reset. Comparator result ignored. | CDAC applies the reset code `1000 0000` and settles |
| P1 | Compare bit 7 | Latch bit 7, apply bit 6 trial |
| P2 | Compare bit 6 | Latch bit 6, apply bit 5 trial |
| P3 to P7 | Compare bits 5 to 1 | Latch the bit, apply the next trial |
| P8 | Compare bit 0 | Latch bit 0, `final_code` complete |
| P9 | `clk_door` rises: output register captures `final_code` | Hold |

## CDAC switch logic

| Switch | Connects | Closed when |
|---|---|---|
| `S_top` (one, shared) | top plate to `Vcm` | `clk_sh` |
| `S_in` (every capacitor) | bottom plate to `Vin` | `clk_sh` |
| `S_vdd[i]` | bottom plate to VDD | `~clk_sar & Dtrial[i]` |
| `S_gnd[i]` | bottom plate to GND | `~clk_sar & ~Dtrial[i]` |
| Dummy capacitor | `S_in`, and `S_gnd` only | `S_in = clk_sh`, `S_gnd = ~clk_sar` |

- Switches on the same bottom plate must be non-overlapping (break before make). This matters most at 100 ns in P0, where `S_in` opens as `S_vdd` or `S_gnd` closes.
- `S_top` should open slightly before `S_in` (reduces signal-dependent charge injection).
- While `clk_sar` is high in P1 to P9, the bottom plates are disconnected and the CDAC holds its charge. Confirm in simulation.

## Decisions

**Nov 1**
- Comparator clock: shares `clk_sar` (one decision per cycle).
- Input: single-ended, 0 to Vref (= VDD).
- Output: unsigned binary, 0 to 255.
- Clocking: synchronous.

**Dec 5**
- Sample/hold and CDAC are one block.
- `clk_sar` is 100 ns high, 150 ns low (replaces 50% duty).
- Comparator fires on the rising edge. SAR logic updates on the falling edge.
- Reset is `rst_n`, active-low, asserted for all of P0.
- Comparator output is latched so it is still valid at the falling edge.
