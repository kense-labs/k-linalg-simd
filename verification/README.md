# 有限域契约验证

- 实现提交 `6ebb2b1a2465efe576df82ce20572a1716394b6f`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为定宽通道（2/4/8 通道）向量化算子内核，支持 ADD/MUL/FMA/DOT 分块与尾部标量收尾，检验长度一致性与通道宽度。
- [独立判据及枚举](model.k) 生成 20 个观察值，期望为真的有 12 个，为假的有 8 个。
- 输入边界为通道宽度 1..8、算子类型 0..4 与向量长度 0..7 共 40 组状态，对照独立标量参考结果。
- 契约文件 SHA-256 为 `b9032cae5f90ad3a90800a18157d2990539c57837ae46d3557093a9263658234`。

## 结果

```text
states: 39 generated, 20 distinct, 0 left on queue, depth 2
actions (times enabled): Done=19 Evaluate=19
VERDICT: PASS
states: 41 generated, 21 distinct, 0 left on queue, depth 2
actions (times enabled): Done=20 Evaluate=20
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if !(lanes == 2 || lanes == 4 || lanes == 8) {` 改为 `    if !(lanes == 2 || lanes == 4) {` 后，第 15 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
