import std;
import math;
import linalg_simd from "..";

fn main() {
    let a = [1.0, 2.0, 3.0, 4.0, 5.0];
    let b = [10.0, 20.0, 30.0, 40.0, 50.0];
    let r = linalg_simd::apply_lanes(a[..], b[..], 4, 2, 2.0);
    assert(r.ok && r.blocks == 1 && r.tail == 1 && abs(r.out[0] - 12.0) < 1.0e-12 && abs(r.out[4] - 60.0) < 1.0e-12);

    let bad = linalg_simd::apply_lanes(a[..], b[..], 3, 0, 1.0);
    assert(!bad.ok && bad.rc == 1);
    assert(linalg_simd::simd_diagnostic(bad.rc) == "unsupported lane width");

    let dot = linalg_simd::apply_lanes(a[..], b[..], 8, 3, 1.0);
    assert(dot.ok && dot.blocks == 0 && dot.tail == 5 && abs(dot.reduction - 550.0) < 1.0e-12);

    let bad_op = linalg_simd::apply_lanes(a[..], b[..], 4, 9, 1.0);
    assert(!bad_op.ok && bad_op.rc == 2);
    assert(linalg_simd::simd_diagnostic(0) == "ok");
    assert(linalg_simd::simd_diagnostic(2) == "invalid opcode");
    let short_b = [1.0, 2.0];
    let bad_len = linalg_simd::apply_lanes(a[..], short_b[..], 4, 0, 1.0);
    assert(!bad_len.ok && bad_len.rc == 3);
    assert(linalg_simd::simd_diagnostic(3) == "invalid vector length");
    let dot2 = linalg_simd::apply_lanes(a[..], b[..], 4, 3, 1.0);
    assert(dot2.ok && dot2.blocks == 1 && dot2.tail == 1 && abs(dot2.reduction - 550.0) < 1.0e-12);
    print("E2E OK");
}
