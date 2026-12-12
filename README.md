# k-archive-zstd

K0284 · 高吞吐压缩 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc8878 读取普通、拼接和可跳过帧，支持原始、RLE、FSE 序列、Huffman 字面量、重复距离、帧长度及校验和。返回输出范围和窗口大小，限制输出与帧数。具名接口拒绝目录越界。不加载字典或写文件，使用内存缓冲，未穷举所有熵表或错误编码。

## 使用与验证

在消费项目运行 `k add kense-labs/k-archive-zstd` 和 `k lock`，然后在源码中使用 `import archive_zstd;`。

[实现](archive_zstd.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

原始、RLE、保留块类型搭配 0–7 字节及预算和声明长度变异。另按系统 zstd 的固定压缩帧逐字节翻转与三档限额交叉核对。端到端用 zstd 级别 1、3、15 的空文件、256 KiB 重复内容、多行文本，覆盖串联、可跳过帧、截断、校验损坏及逐字节扰动。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
