# Behavioral SAR simulation of the CrossWalk front end (top-plate-sampled CDAC).
# Models charge conservation on the top plate incl. parasitic Cp, unit-cap mismatch,
# comparator offset + noise, and kT/C sampled on the top plate.
# Pure Python, no dependencies:  python3 sar_sim.py
import random, math, json

kT = 1.380649e-23 * 300


def make_chip(sig_u, Cu, seed):
    r = random.Random(seed)
    caps = [sum(Cu * (1 + r.gauss(0, sig_u)) for _ in range(2 ** i)) for i in range(8)]
    dummy = Cu * (1 + r.gauss(0, sig_u))
    return caps, dummy


def convert(vin, caps, dummy, Cp, Vref, Vcm, vos, sn, r, ktc=True, trace=None):
    Ctot = sum(caps) + dummy
    # P0 sampling: top plate at Vcm (+ kT/C), all bottom plates at Vin
    vtop_s = Vcm + (r.gauss(0, math.sqrt(kT / (Ctot + Cp))) if ktc else 0)
    Q = Ctot * (vtop_s - vin) + Cp * vtop_s
    code = 0
    for b in range(7, -1, -1):
        t = code | (1 << b)
        vb = sum(caps[i] * Vref for i in range(8) if t >> i & 1)
        vx = (Q + vb) / (Ctot + Cp)          # charge conservation, dummy + Cp on Vss
        if trace is not None:
            trace.append(vx)
        # comparator: + = Vcm, - = Vx ; comp = 1 (keep) when Vcm > Vx
        if Vcm - vx + vos + r.gauss(0, sn) > 0:
            code = t
    return code


def sndr(codes, N, k):
    m = sum(codes) / N
    c = sum((x - m) * math.cos(2 * math.pi * k * n / N) for n, x in enumerate(codes))
    s = sum((x - m) * math.sin(2 * math.pi * k * n / N) for n, x in enumerate(codes))
    ps = 2 * (c * c + s * s) / N / N
    pt = sum((x - m) ** 2 for x in codes) / N
    return 10 * math.log10(ps / (pt - ps))


def enob_run(Vref, sig_u, Cp, vos, sn, ktc, chips=8):
    N, k, res = 1024, 13, []
    for ch in range(chips):
        caps, d = make_chip(sig_u, 10e-15, 100 + ch)
        r = random.Random(7 + ch)
        amp = Vref / 2 * 0.98
        codes = [convert(Vref / 2 + amp * math.sin(2 * math.pi * k * n / N), caps, d, Cp,
                         Vref, Vref / 2, vos, sn, r, ktc) for n in range(N)]
        res.append((sndr(codes, N, k) - 1.76) / 6.02)
    res.sort()
    return round(sum(res) / len(res), 2), round(res[0], 2)


if __name__ == "__main__":
    out = {}
    for Vref in (1.0, 1.8):
        rows = []
        cfg = [("Ideal quantizer only", 0, 0, 0, 0, False),
               ("+ cap mismatch su = 1 %", 0.01, 0, 0, 0, False),
               ("+ Cp = 140 fF", 0.01, 140e-15, 0, 0, False),
               ("+ kT/C on top plate", 0.01, 140e-15, 0, 0, True),
               ("+ comparator noise 0.3 mV rms", 0.01, 140e-15, 0, 0.3e-3, True),
               ("+ comparator offset 2 mV", 0.01, 140e-15, 2e-3, 0.3e-3, True)]
        for name, su, cp, vos, sn, ktc in cfg:
            m, w = enob_run(Vref, su, cp, vos, sn, ktc)
            rows.append(dict(cfg=name, enob=m, worst=w))
        out[str(Vref)] = rows
    # Vx trace for the worked example Vin = 0.3 V, Vref = 1 V
    tr, caps = [], [10e-15 * 2 ** i for i in range(8)]
    out["code"] = convert(0.3, caps, 10e-15, 0, 1.0, 0.5, 0, 0, random.Random(1), ktc=False, trace=tr)
    out["trace"] = [round(v, 6) for v in tr]
    # decisions must be independent of Cp (Cp only attenuates the residue)
    out["cp_invariant"] = all(
        convert(v / 1000 + 1.234e-5, caps, 10e-15, cp, 1.0, 0.5, 0, 0, random.Random(1), False) ==
        convert(v / 1000 + 1.234e-5, caps, 10e-15, 0, 1.0, 0.5, 0, 0, random.Random(1), False)
        for v in range(0, 1000, 7) for cp in (0, 140e-15, 500e-15))
    print(json.dumps(out, indent=1))
