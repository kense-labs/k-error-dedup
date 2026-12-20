namespace error_dedup_core;
import std;

fn sum_counts(counts: i64[32], n: i64) -> i64 {
    var s: i64 = 0;
    for i in n { s += counts[i]; }
    return s;
}
