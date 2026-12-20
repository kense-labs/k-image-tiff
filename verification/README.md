# 有限域契约验证

- 实现提交 `5b9a053cd753c955998a46d49b168bfa2d795c90`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为纯 K TIFF 多页 IFD 链遍历器，支持小端(II)与大端(MM)字节序，校验魔数 42、IFD 偏移边界并防御环形 IFD 死循环。
- [独立判据及枚举](model.k) 生成 32 个观察值，期望为真的有 6 个，为假的有 26 个。
- 输入边界为字节序(II/MM)、页数 1..4、环路注入与偏移截断共 32 组 TIFF IFD 验证。
- 契约文件 SHA-256 为 `989c098d8d8c11c8c01933c2828b1e5db6cf5a434b8e628c03cd86235567bcd5`。

## 结果

```text
states: 63 generated, 32 distinct, 0 left on queue, depth 2
actions (times enabled): Done=31 Evaluate=31
VERDICT: PASS
states: 65 generated, 33 distinct, 0 left on queue, depth 2
actions (times enabled): Done=32 Evaluate=32
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if image_tiff_core::u16_ord(data, 2, be) != 42 {` 改为 `    if image_tiff_core::u16_ord(data, 2, be) == 0 {` 后，第 9 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
