namespace error_dedup_core;
import std;

inline fn sum_counts(counts: const i64[32]&, n: i64) -> i64 {
    var s: i64 = 0;
    for i in n { s += counts[(i) & 31]; }
    return s;
}
