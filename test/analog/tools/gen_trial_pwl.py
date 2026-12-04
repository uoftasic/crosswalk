#!/usr/bin/env python3
"""Generate an ideal-SAR stimulus for the S/H + CDAC + comparator integration test.

For a given Vin it prints, ready to paste into an ngspice testbench:
  * PWL sources for Dtrial[7:0] (what an ideal SAR would drive in P0..P9)
  * the expected comp_bit for every decision period P1..P8
  * .meas lines that read comp_bit at the end of each decision period

Conventions follow docs/interfaces.md of uoftasic/crosswalk:
  * 4 MHz clk_sar, one 250 ns period per phase, P0 sample, P1..P8 decide, P9 output
  * Dtrial bit = 1 -> bottom plate on VDD (Vref)
  * comp_bit = 1 when Vtop > Vcm  (trial above Vin) -> SAR CLEARS the tested bit (proposed polarity)
  * Dtrial updates on the clk_sar falling edge (period start) + FF delay; the comparator
    evaluates on the clk_sar rising edge (mid-period).

Usage:  python3 gen_trial_pwl.py 0.5379            (Vin in volts)
        python3 gen_trial_pwl.py 0.5379 --vref 1.8 --period 250e-9 --ffdelay 5e-9
"""
import argparse


def sar(vin, vref, nbits=8):
    code, trials, comps = 0, [], []
    for b in range(nbits - 1, -1, -1):
        t = code | (1 << b)
        trials.append(t)
        vtrial = vref * t / 2 ** nbits
        comp = 1 if vtrial > vin else 0        # Vtop = Vcm + (Vtrial - Vin) > Vcm
        comps.append(comp)
        if comp == 0:                          # keep the bit
            code = t
    return code, trials, comps


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("vin", type=float)
    ap.add_argument("--vref", type=float, default=1.8)
    ap.add_argument("--period", type=float, default=250e-9)
    ap.add_argument("--ffdelay", type=float, default=5e-9)
    ap.add_argument("--edge", type=float, default=100e-12)
    a = ap.parse_args()

    code, trials, comps = sar(a.vin, a.vref)
    # Dtrial per period: P0 = 1000 0000 (reset load, gated off by clk_sh), P1..P8 = trials, P9 = final
    per = [0x80] + trials + [code]
    T, d, e = a.period, a.ffdelay, a.edge
    vh = "{VDD}"
    print(f"* ideal SAR stimulus for Vin = {a.vin} V  ->  final code {code} (0b{code:08b})")
    print("* Dtrial per period P0..P9: " + " ".join(f"{c:08b}" for c in per))
    for bit in range(7, -1, -1):
        vals = [(c >> bit) & 1 for c in per]
        pts = [f"0 {vh if vals[0] else '0'}"]
        for k in range(1, len(vals)):
            if vals[k] != vals[k - 1]:
                t0 = k * T + d
                pts.append(f"{t0 * 1e9:.3f}n {vh if vals[k - 1] else '0'}")
                pts.append(f"{(t0 + e) * 1e9:.3f}n {vh if vals[k] else '0'}")
        print(f"Vd{bit} d{bit} 0 PWL({' '.join(pts)})")
    print("* expected comp_bit at the end of P1..P8 (1 = clear, 0 = keep):")
    print("*   " + " ".join(str(c) for c in comps))
    for k, c in enumerate(comps, start=1):
        t = (k + 1) * T - 2 * d
        print(f".meas tran cb_p{k} FIND v(comp_bit) AT={t * 1e9:.3f}n  ; expect {'VDD' if c else '0'} (b{8 - k})")


if __name__ == "__main__":
    main()
