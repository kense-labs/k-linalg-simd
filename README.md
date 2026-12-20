# k-linalg-simd

K1620 · 向量化内核 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

定宽通道（2/4/8 通道）向量化算子内核，支持 ADD/MUL/FMA/DOT 分块与尾部标量收尾，检验长度一致性与通道宽度。

## 架构与安装

根门面 [`linalg_simd.k`](linalg_simd.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import linalg_simd;`：

```sh
k add kense-labs/k-linalg-simd --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](linalg_simd.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：通道宽度 1..8、算子类型 0..4 与向量长度 0..7 共 40 组状态，对照独立标量参考结果。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
