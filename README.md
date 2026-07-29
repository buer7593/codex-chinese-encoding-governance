# Codex 中文编码治理

这是公司提效工具目录下独立维护的 Codex 中文编码治理工具，用于检测 UTF-8、BOM、GBK 和常见乱码风险，并提供 Windows 环境部署、验证与修复规范。

项目目录：`G:\Wrok\提效工具目录\Codex中文编码治理`

已落地的配置：

- Windows PowerShell 5.1 用户级全局 Profile：统一控制台输入、输出和外部命令管道为 UTF-8。
- PowerShell 7.4.18 LTS：已从官方 GitHub 发布资产安装，并启用 Microsoft Update。
- PowerShell 7 用户级全局 Profile：为 `pwsh` 提供相同 UTF-8 基线。
- Codex 全局 `AGENTS.md`：加入修改前检测、保留原编码、显式读写编码和写后验证规则。
- `.editorconfig`：普通文本默认使用 UTF-8 和 LF；兼容 Windows PowerShell 5.1 的 `.ps1` 使用 UTF-8 BOM；批处理文件使用 CRLF。
- `检测文本编码.ps1`：检测 BOM 和严格 UTF-8 有效性，不会修改目标文件。

检查文件：

```powershell
& 'G:\Wrok\提效工具目录\Codex中文编码治理\检测文本编码.ps1' -Path '目标文件路径'
```

验证当前 PowerShell 环境：

```powershell
& 'G:\Wrok\提效工具目录\Codex中文编码治理\验证编码环境.ps1'
```

注意：无 BOM 的纯 ASCII 文件同时也是合法 UTF-8；不带编码声明的 GBK 文件只能结合内容和目标软件进一步确认。

当前 Windows 版本无法启动 PowerShell 7.6.3，运行时会报告 CET 支持不足，因此使用仍在微软支持周期内的 PowerShell 7.4.18 LTS。Windows 完成系统更新后可再升级到新版 PowerShell。
