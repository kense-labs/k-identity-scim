# k-identity-scim

K0490 · 账户同步 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

SCIM 2.0 账户同步与乐观并发控制：校验 externalId、ETag 版本一致性、幂等更新与停用状态迁移。

## 架构与安装

根门面 [`identity_scim.k`](identity_scim.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import identity_scim;`：

```sh
k add kense-labs/k-identity-scim --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](identity_scim.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：新建/更新/停用操作、期望版本匹配与冲突、非法用户名与满表边界组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
