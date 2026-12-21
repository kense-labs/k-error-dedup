namespace error_dedup;
import std;
import .internal.error_dedup_core;

struct ErrorEvent {
    code:    i64 = 0,
    site_id: i64 = 0,
    ts:      i64 = 0,
}

struct DedupTable {
    max_groups:   i64     = 16,
    group_count:  i64     = 0,
    total_events: i64     = 0,
    codes:        i64[32] = [0; 32],
    sites:        i64[32] = [0; 32],
    hits:         i64[32] = [0; 32],
    first_ts:     i64[32] = [0; 32],
    last_ts:      i64[32] = [0; 32],
}

fn dedup_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid error code or table limit"; }
    return "dedup group table full";
}

fn group_errors(tbl: DedupTable&, ev: ErrorEvent, group_idx: i64&) -> i64 {
    group_idx = -1;
    if ev.code <= 0 || ev.site_id < 0 || tbl.max_groups < 1 || tbl.max_groups > 32 {
        return 1;
    }
    for i in tbl.group_count {
        if tbl.codes[i] == ev.code && tbl.sites[i] == ev.site_id {
            tbl.hits[(i) & 31] += 1;
            if ev.ts < tbl.first_ts[(i) & 31] { tbl.first_ts[(i) & 31] = ev.ts; }
            if ev.ts > tbl.last_ts[(i) & 31] { tbl.last_ts[(i) & 31] = ev.ts; }
            tbl.total_events += 1;
            group_idx = i;
            return 0;
        }
    }
    if tbl.group_count >= tbl.max_groups {
        return 2;
    }
    let idx = tbl.group_count;
    tbl.codes[(idx) & 31] = ev.code;
    tbl.sites[(idx) & 31] = ev.site_id;
    tbl.hits[(idx) & 31] = 1;
    tbl.first_ts[(idx) & 31] = ev.ts;
    tbl.last_ts[(idx) & 31] = ev.ts;
    tbl.group_count += 1;
    tbl.total_events += 1;
    group_idx = idx;
    return 0;
}

fn invariant_total(tbl: DedupTable&) -> bool {
    return error_dedup_core::sum_counts(tbl.hits, tbl.group_count) == tbl.total_events;
}
