# 重复错误合并接口草案

建议导入名为 `error_dedup`。以下为讨论用伪签名，未承诺 K ABI。

```text
group_errors(tbl, ev, group_idx) -> i64
invariant_total(tbl) -> bool
find_group(tbl, code, site_id) -> i64
top_group(tbl) -> i64
group_span(tbl, idx) -> i64
unique_ratio_bps(tbl) -> i64
reset_table(tbl)
dedup_diagnostic(rc) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 结构化错误，首个夹具使用「为重复错误合并构造最小有效结构化错误，调用 group_errors。对照组覆盖单层和三层嵌套失败」 |
| 成功 | 返回可追溯诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。缺少位置时仍能读取原始原因 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
