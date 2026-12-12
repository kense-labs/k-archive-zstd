# 有限域契约验证

- 实现提交 `6f0d572b73436bc49f4578bc86c98a797759aa30`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://www.rfc-editor.org/rfc/rfc8878 读取普通、拼接和可跳过帧，支持原始、RLE、FSE 序列、Huffman 字面量、重复距离、帧长度及校验和。返回输出范围和窗口大小，限制输出与帧数。具名接口拒绝目录越界。不加载字典或写文件，使用内存缓冲，未穷举所有熵表或错误编码。
- [独立判据及枚举](model.k) 生成 456 个观察值，期望为真的有 76 个，为假的有 380 个。
- 输入边界为原始、RLE、保留块类型搭配 0–7 字节及预算和声明长度变异。另按系统 zstd 的固定压缩帧逐字节翻转与三档限额交叉核对。端到端用 zstd 级别 1、3、15 的空文件、256 KiB 重复内容、多行文本，覆盖串联、可跳过帧、截断、校验损坏及逐字节扰动。
- 契约文件 SHA-256 为 `888e27df37421b81d8c028e159f69bc2689557db3c50bdea55a0ff39e656228e`。

## 结果

```text
states: 911 generated, 456 distinct, 0 left on queue, depth 2
actions (times enabled): Done=455 Evaluate=455
VERDICT: PASS
states: 913 generated, 457 distinct, 0 left on queue, depth 2
actions (times enabled): Done=456 Evaluate=456
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if expected > limit` 改为 `if expected >= limit` 后，第 0 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
