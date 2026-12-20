# k-image-tiff

K1407 · 多页图像 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

纯 K TIFF 多页 IFD 链遍历器，支持小端(II)与大端(MM)字节序，校验魔数 42、IFD 偏移边界并防御环形 IFD 死循环。

## 架构与安装

根门面 [`image_tiff.k`](image_tiff.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import image_tiff;`：

```sh
k add kense-labs/k-image-tiff --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](image_tiff.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：字节序(II/MM)、页数 1..4、环路注入与偏移截断共 32 组 TIFF IFD 验证。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
