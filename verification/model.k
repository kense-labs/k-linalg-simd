import std;
import math;
import linalg_simd from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let lane_opts = [1, 2, 4, 8];
    let a = [1.0, 2.0, 3.0, 4.0, 5.0];
    let b = [2.0, 3.0, 4.0, 5.0, 6.0];
    for li in 0..4 {
        let lanes = lane_opts[li];
        for op in 0..5 {
            let res = linalg_simd::apply_lanes(a[..], b[..], lanes, op, 3.0);
            let exp = (lanes == 2 || lanes == 4 || lanes == 8) && op >= 0 && op <= 3;
            var post = !exp && res.rc > 0;
            if exp {
                var exp_sum = 0.0;
                for i in 0..5 {
                    let v = if op == 0 { a[i] + b[i] } else if op == 1 || op == 3 { a[i] * b[i] } else { 3.0 * a[i] + b[i] };
                    exp_sum += v;
                }
                post = res.rc == 0 && res.blocks == 5 / lanes && res.tail == 5 % lanes && abs(res.reduction - exp_sum) < 1.0e-12;
            }
            law(idx, exp, res.ok, post);
            idx += 1;
        }
    }
}
