# 有限域契约验证

- 实现提交 `bffeefa6e8f7d490a363fb8659bab58d9f2025f3`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为重复错误指纹合并表，按 (code, site_id) 键聚合重复错误并累计出现次数与首次/末次时间戳，满容时不覆盖已有分组。
- [独立判据及枚举](model.k) 生成 19 个观察值，期望为真的有 8 个，为假的有 11 个。
- 输入边界为容量上限 1..3 下依次注入相同错误码但不同位置及重复事件，校验精确双键去重、计数守恒与满表拒绝。
- 契约文件 SHA-256 为 `a77b135c2852782b0d8061bb64c17e923c28ef65383ddf1f0e3b720de225f905`。

## 结果

```text
states: 37 generated, 19 distinct, 0 left on queue, depth 2
actions (times enabled): Done=18 Evaluate=18
VERDICT: PASS
states: 39 generated, 20 distinct, 0 left on queue, depth 2
actions (times enabled): Done=19 Evaluate=19
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if tbl.codes[(i) & 31] == ev.code && tbl.sites[(i) & 31] == ev.site_id {` 改为 `if tbl.codes[(i) & 31] == ev.code {` 后，第 3 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
