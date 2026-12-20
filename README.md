# k-error-dedup

K0075 · 重复错误合并 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

重复错误指纹合并表，按 (code, site_id) 键聚合重复错误并累计出现次数与首次/末次时间戳，满容时不覆盖已有分组。

## 架构与安装

根门面 [`error_dedup.k`](error_dedup.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import error_dedup;`：

```sh
k add kense-labs/k-error-dedup --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](error_dedup.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：容量上限 1..3 下依次注入相同错误码但不同位置及重复事件，校验精确双键去重、计数守恒与满表拒绝。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
