namespace linalg_simd_core;

import std;

inline fn lane_op(op: i64, x: f64, y: f64, scale: f64) -> f64 {
    if op == 0 { return x + y; }
    if op == 1 { return x * y; }
    return scale * x + y;
}
