# 高吞吐压缩接口草案

建议导入名为 `archive_zstd`。以下为讨论用伪签名，未承诺 K ABI。

```text
decompress_block(input, options) -> Result
zstd_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 归档输入与资源预算，首个夹具使用「为高吞吐压缩构造最小有效归档输入与资源预算，调用 decompress_block。对照组覆盖空文件、嵌套目录与大块数据」 |
| 成功 | 返回数据块与元信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。损坏数据或超过额度时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 扩展接口

- `is_zstd(s) -> bool`：检查缓冲区是否以 Zstandard 帧魔数或可跳过帧魔数开头。
- `compress_raw(data, check, out) -> i64`：将输入编码为单段 Zstandard 帧（自动选择原始块或 RLE 块，可选 XXH64 低 32 位校验和）。
- `decompress(s, limit, out) -> i64`：一次性解压 Zstandard 帧到 `out` 的便捷封装。
