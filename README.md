# k-archive-zstd

K0284 · 高吞吐压缩 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc8878 读取普通、拼接和可跳过帧，支持原始、RLE、FSE 序列、Huffman 字面量、重复距离、帧长度及校验和。返回输出范围和窗口大小，限制输出与帧数。具名接口拒绝目录越界。不加载字典或写文件，使用内存缓冲，未穷举所有熵表或错误编码。

## 架构与安装

根门面 [`archive_zstd.k`](archive_zstd.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import archive_zstd;`：

```sh
k add kense-labs/k-archive-zstd --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](archive_zstd.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：原始、RLE、保留块类型搭配 0–7 字节及预算和声明长度变异。另按系统 zstd 的固定压缩帧逐字节翻转与三档限额交叉核对。端到端用 zstd 级别 1、3、15 的空文件、256 KiB 重复内容、多行文本，覆盖串联、可跳过帧、截断、校验损坏及逐字节扰动。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
