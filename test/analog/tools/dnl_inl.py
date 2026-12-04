#!/usr/bin/env python3
"""DNL / INL / settling from an ngspice `wrdata` dump of the CDAC code-sweep testbench.

The testbench (tb_cdac_sweep.spice) holds code n on Dtrial from  t0 + n*tstep  to  t0 + (n+1)*tstep.
This script reads the waveform, samples Vtop near the end of each code step, and reports:
  * max |error| vs the ideal level  code * Vref / 256   (mV and LSB)
  * DNL / INL (endpoint fit), missing codes
  * worst settling time: time after each code step until Vtop stays within --tol of its final value

Usage:  python3 dnl_inl.py cdac_sweep.txt --t0 400e-9 --tstep 200e-9
wrdata format: two columns per vector, "time value" (ngspice writes one pair per saved vector).
"""
import argparse, bisect


def load(path):
    ts, vs = [], []
    with open(path) as f:
        for line in f:
            p = line.split()
            if len(p) < 2:
                continue
            try:
                ts.append(float(p[0])); vs.append(float(p[1]))
            except ValueError:
                continue
    return ts, vs


def at(ts, vs, t):
    i = bisect.bisect_left(ts, t)
    if i <= 0:
        return vs[0]
    if i >= len(ts):
        return vs[-1]
    t0, t1 = ts[i - 1], ts[i]
    return vs[i - 1] + (vs[i] - vs[i - 1]) * (t - t0) / (t1 - t0)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("file")
    ap.add_argument("--t0", type=float, default=400e-9)
    ap.add_argument("--tstep", type=float, default=200e-9)
    ap.add_argument("--vref", type=float, default=1.8)
    ap.add_argument("--n", type=int, default=256)
    ap.add_argument("--margin", type=float, default=5e-9, help="sample this long before the step ends")
    ap.add_argument("--tol", type=float, default=0.5e-3, help="settling tolerance in volts")
    a = ap.parse_args()

    ts, vs = load(a.file)
    lsb = a.vref / 256
    lv = [at(ts, vs, a.t0 + (n + 1) * a.tstep - a.margin) for n in range(a.n)]
    err = [(v - n * lsb) for n, v in enumerate(lv)]
    lsb_fit = (lv[-1] - lv[0]) / (a.n - 1)
    dnl = [(lv[n] - lv[n - 1]) / lsb_fit - 1 for n in range(1, a.n)]
    inl = [(lv[n] - lv[0]) / lsb_fit - n for n in range(a.n)]
    worst_settle, worst_code = 0.0, None
    for n in range(1, a.n):
        ts0, ts1 = a.t0 + n * a.tstep, a.t0 + (n + 1) * a.tstep
        final = lv[n]
        i0, i1 = bisect.bisect_left(ts, ts0), bisect.bisect_left(ts, ts1)
        last_out = ts0
        for i in range(i0, i1):
            if abs(vs[i] - final) > a.tol:
                last_out = ts[i]
        s = last_out - ts0
        if s > worst_settle:
            worst_settle, worst_code = s, n
    print(f"LSB (ideal) = {lsb*1e3:.3f} mV, LSB (endpoint fit) = {lsb_fit*1e3:.3f} mV")
    print(f"max |level error| = {max(map(abs, err))*1e3:.3f} mV = {max(map(abs, err))/lsb:.3f} LSB")
    print(f"DNL: min {min(dnl):+.3f}  max {max(dnl):+.3f} LSB   (pass: |DNL| < 0.5)")
    print(f"INL: min {min(inl):+.3f}  max {max(inl):+.3f} LSB   (pass: |INL| < 0.5)")
    print(f"missing codes (DNL <= -1): {[n for n, d in enumerate(dnl, start=1) if d <= -1] or 'none'}")
    print(f"worst settling to {a.tol*1e3:.2f} mV: {worst_settle*1e9:.1f} ns at code {worst_code}   (pass: well under the 115 ns window)")


if __name__ == "__main__":
    main()
