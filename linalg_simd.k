namespace linalg_simd;

import std;
import math;
import .internal.linalg_simd_core;

struct SimdResult {
    ok:        bool    = false,
    rc:        i64     = 0,
    len:       i64     = 0,
    blocks:    i64     = 0,
    tail:      i64     = 0,
    reduction: f64     = 0.0,
    out:       f64[32] = [0.0; 32],
}

fn simd_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported lane width"; }
    if rc == 2 { return "invalid opcode"; }
    return "invalid vector length";
}

// op: 0=ADD, 1=MUL, 2=FMA(scale*a+b), 3=DOT
fn apply_lanes(a: const f64[:], b: const f64[:], lanes: i64, op: i64, scale: f64) -> SimdResult {
    if !(lanes == 2 || lanes == 4 || lanes == 8) {
        return SimdResult { ok: false, rc: 1, .. };
    }
    if op < 0 || op > 3 {
        return SimdResult { ok: false, rc: 2, .. };
    }
    let n = a.len;
    if n < 1 || n > 32 || b.len != n {
        return SimdResult { ok: false, rc: 3, .. };
    }
    var res = SimdResult { ok: true, rc: 0, len: n, blocks: n / lanes, tail: n % lanes, .. };
    var idx: i64 = 0;
    while idx + lanes <= n {
        for l in 0..lanes {
            let i = idx + l;
            if op == 3 {
                let p = a[i] * b[i];
                res.out[i] = p;
                res.reduction += p;
            } else {
                let v = linalg_simd_core::lane_op(op, a[i], b[i], scale);
                res.out[i] = v;
                res.reduction += v;
            }
        }
        idx += lanes;
    }
    while idx < n {
        if op == 3 {
            let p = a[idx] * b[idx];
            res.out[idx] = p;
            res.reduction += p;
        } else {
            let v = linalg_simd_core::lane_op(op, a[idx], b[idx], scale);
            res.out[idx] = v;
            res.reduction += v;
        }
        idx += 1;
    }
    return res;
}
