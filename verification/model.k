import std;
import error_dedup from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for cap in 1..3 {
        for code in 0..3 {
            for site in 0..3 {
                var tbl = error_dedup::DedupTable { max_groups: cap, .. };
                var g0: i64 = -1;
                let _ = error_dedup::group_errors(tbl, error_dedup::ErrorEvent { code: 1, site_id: 1, ts: 10 }, g0);
                let is_dup = code == 1 && site == 1;
                let want = code > 0 && (is_dup || cap >= 2);
                var g: i64 = -1;
                let rc = error_dedup::group_errors(tbl, error_dedup::ErrorEvent { code: code, site_id: site, ts: 20 }, g);
                var ok = error_dedup::invariant_total(tbl);
                if want {
                    if rc != 0 || (is_dup && (g != 0 || tbl.group_count != 1)) || (!is_dup && (g != 1 || tbl.group_count != 2)) { ok = false; }
                } else {
                    if rc == 0 || g != -1 || tbl.group_count != 1 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
}
