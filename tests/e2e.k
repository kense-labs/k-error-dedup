import std;
import error_dedup from "..";

fn main() {
    var tbl = error_dedup::DedupTable { max_groups: 2, .. };
    var g: i64 = -1;
    // 01: same (code, site) merges; same code different site creates new group
    assert(error_dedup::group_errors(tbl, error_dedup::ErrorEvent { code: 404, site_id: 1, ts: 10 }, g) == 0 && g == 0);
    assert(error_dedup::group_errors(tbl, error_dedup::ErrorEvent { code: 404, site_id: 1, ts: 25 }, g) == 0 && g == 0 && tbl.hits[0] == 2);
    assert(error_dedup::group_errors(tbl, error_dedup::ErrorEvent { code: 404, site_id: 2, ts: 30 }, g) == 0 && g == 1 && tbl.group_count == 2);
    assert(error_dedup::invariant_total(tbl) && tbl.total_events == 3);

    // 02: full table rejects new group
    let rc_full = error_dedup::group_errors(tbl, error_dedup::ErrorEvent { code: 500, site_id: 3, ts: 40 }, g);
    assert(rc_full == 2 && error_dedup::dedup_diagnostic(rc_full) == "dedup group table full");

    // 03: existing group still accepted when table is full
    assert(error_dedup::group_errors(tbl, error_dedup::ErrorEvent { code: 404, site_id: 2, ts: 50 }, g) == 0 && g == 1 && tbl.hits[1] == 2);

    // 04: invalid error code diagnostic
    let rc_inv = error_dedup::group_errors(tbl, error_dedup::ErrorEvent { code: 0, site_id: 1, ts: 60 }, g);
    assert(rc_inv == 1 && g == -1 && error_dedup::dedup_diagnostic(rc_inv) == "invalid error code or table limit");
    assert(error_dedup::dedup_diagnostic(0) == "ok");
    print("E2E OK");
}
