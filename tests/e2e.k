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
    // 05: find_group, top_group, group_span, unique_ratio_bps, reset_table
    assert(error_dedup::find_group(tbl, 404, 2) == 1 && error_dedup::find_group(tbl, 500, 3) == -1);
    assert(error_dedup::top_group(tbl) == 0 && error_dedup::group_span(tbl, 0) == 15 && error_dedup::group_span(tbl, 1) == 20 && error_dedup::group_span(tbl, 9) == -1);
    assert(error_dedup::unique_ratio_bps(tbl) == 5000);
    error_dedup::reset_table(tbl);
    assert(tbl.group_count == 0 && tbl.total_events == 0 && error_dedup::top_group(tbl) == -1 && error_dedup::unique_ratio_bps(tbl) == 0);
    print("E2E OK");
}
