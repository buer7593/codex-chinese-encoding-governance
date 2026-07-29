# 另一台电脑 Codex 中文编码部署指南

## 一、目标

在 Windows 电脑上统一 Codex、Windows PowerShell 5.1、PowerShell 7 和项目文本文件的编码习惯，减少 UTF-8、GBK、系统 ANSI 代码页混用导致的中文乱码。

最终约定：

- 普通新文本统一使用 UTF-8。
- 需要由 Windows PowerShell 5.1 执行的 `.ps1` 使用 UTF-8 BOM。
- 修改旧文件前先检测编码，默认保留原编码。
- 不对已经乱码的文本反复猜测转码。
- Windows PowerShell 5.1 和 PowerShell 7 都配置 UTF-8 控制台环境。

## 二、部署前准备

1. 确认项目统一放在 `G:\Wrok`。
2. 如果电脑没有 `G:` 盘，先创建或挂载 `G:` 盘，不要擅自改用其他项目根目录。
3. 保留现有 `AGENTS.md` 和 PowerShell Profile 内容，只追加本指南中的配置，不要覆盖已有个人规则。
4. 建议安装 PowerShell 7，但不要卸载 Windows 自带的 PowerShell 5.1，两者可以并存：

```text
powershell.exe  = Windows PowerShell 5.1
pwsh.exe        = PowerShell 7
```

## 三、复制治理项目

把整个 `Codex中文编码治理` 文件夹复制到另一台电脑：

```text
G:\Wrok\提效工具目录\Codex中文编码治理
```

至少应包含：

```text
.editorconfig
检测文本编码.ps1
验证编码环境.ps1
中文编码验证样本.txt
```

## 四、配置 Codex 全局规则

Codex 全局规则文件：

```text
%USERPROFILE%\.codex\AGENTS.md
```

如果文件已存在，在末尾追加以下内容；如果不存在，则新建并保存为 UTF-8：

```markdown
## 中文与文本文件编码规则
- 新建文本文件统一使用 UTF-8；除非目标工具明确要求，否则不使用 GBK。
- 修改已有文本文件前，必须先检测原始编码和 BOM，不得直接假设文件是 UTF-8。
- 修改已有文件时默认保留原始编码；确需转码时，必须说明转码范围和兼容性影响。
- 禁止使用编码不明确的重定向、`Out-File`、`Set-Content` 或跨 shell 管道覆盖含中文的关键文件。
- PowerShell 读写文本时必须显式指定编码；Python 读写文本时必须显式填写 `encoding`。
- 对未知编码文件，先检查原始字节，再选择 UTF-8、GBK 或其他编码读取；不得对乱码文本反复猜测转码。
- 修改完成后必须以目标编码重新读取，并检查 `�`、`锟斤拷`、`浣犲ソ` 等常见乱码特征。
- 终端显示异常时，先区分“显示解码错误”和“文件字节已损坏”，未经确认不得写回原文件。
```

保存后重新启动 Codex，或新建一个 Codex 任务，使全局规则重新加载。

## 五、配置 Windows PowerShell 5.1

打开 Windows PowerShell 5.1，执行：

```powershell
$PROFILE.CurrentUserAllHosts
```

通常返回：

```text
C:\Users\<用户名>\Documents\WindowsPowerShell\profile.ps1
```

在该文件末尾追加：

```powershell
# Codex UTF-8 environment
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[Console]::InputEncoding = $utf8NoBom
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding = $utf8NoBom

$PSDefaultParameterValues['Out-File:Encoding'] = 'utf8'
$PSDefaultParameterValues['Set-Content:Encoding'] = 'utf8'
$PSDefaultParameterValues['Add-Content:Encoding'] = 'utf8'
$PSDefaultParameterValues['Get-Content:Encoding'] = 'utf8'
$PSDefaultParameterValues['Export-Csv:Encoding'] = 'utf8'
$PSDefaultParameterValues['Import-Csv:Encoding'] = 'utf8'
$PSDefaultParameterValues['Select-String:Encoding'] = 'utf8'
```

必须把 `profile.ps1` 保存为 UTF-8 BOM。关闭并重新打开 Windows PowerShell 后生效。

注意：这会让未显式指定编码的文本命令默认使用 UTF-8。读取旧 GBK/ANSI 文件时，不要依赖默认值，应明确使用正确编码或专用转换工具。

## 六、安装和配置 PowerShell 7

优先按照微软官方安装说明安装适合当前 Windows 的受支持版本：

```text
https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows
```

安装后运行：

```powershell
pwsh
$PSVersionTable.PSVersion
$PROFILE.CurrentUserAllHosts
```

在 PowerShell 7 的 `CurrentUserAllHosts` Profile 末尾追加：

```powershell
# Codex UTF-8 environment for PowerShell 7+
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)
[Console]::InputEncoding = $utf8NoBom
[Console]::OutputEncoding = $utf8NoBom
$OutputEncoding = $utf8NoBom

$PSDefaultParameterValues['Out-File:Encoding'] = 'utf8'
$PSDefaultParameterValues['Set-Content:Encoding'] = 'utf8'
$PSDefaultParameterValues['Add-Content:Encoding'] = 'utf8'
$PSDefaultParameterValues['Get-Content:Encoding'] = 'utf8'
$PSDefaultParameterValues['Export-Csv:Encoding'] = 'utf8'
$PSDefaultParameterValues['Import-Csv:Encoding'] = 'utf8'
$PSDefaultParameterValues['Select-String:Encoding'] = 'utf8'
```

当前验证过的兼容版本是 PowerShell 7.4.18 LTS。若新版 PowerShell 报告 Windows 不完整支持 CET，应先更新 Windows；暂时无法更新时，可在仍受微软支持的前提下使用兼容的 PowerShell 版本。

## 七、为每个项目加入 `.editorconfig`

将治理项目中的 `.editorconfig` 复制到每个项目根目录，内容如下：

```ini
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true

[*.{bat,cmd}]
end_of_line = crlf

[*.ps1]
charset = utf-8-bom
```

`.editorconfig` 只约束支持它的编辑器和工具，不能自动修复已有文件，也不能替代修改前的编码检测。

## 八、验证部署

分别在 Windows PowerShell 5.1 和 PowerShell 7 中执行：

```powershell
& 'G:\Wrok\提效工具目录\Codex中文编码治理\验证编码环境.ps1'
```

预期结果：

```text
OutputEncoding  : utf-8
ConsoleInput    : utf-8
ConsoleOutput   : utf-8
FirstLine       : 中文编码验证：你好，世界。
ChineseTextPass : True
```

检查任意文件的 BOM 和 UTF-8 有效性：

```powershell
& 'G:\Wrok\提效工具目录\Codex中文编码治理\检测文本编码.ps1' -Path '需要检查的文件'
```

检测结果为 `Not valid UTF-8` 时，不代表文件一定损坏；它可能是 GBK、其他旧编码或二进制文件。未经确认不要覆盖。

## 九、日常使用规则

- 新建 Markdown、JSON、YAML、C#、JavaScript、Python 等文本时使用 UTF-8。
- 需要兼容 Windows PowerShell 5.1 的 `.ps1` 使用 UTF-8 BOM。
- Python 必须显式填写 `encoding="utf-8"` 或文件的真实编码。
- 不使用编码不明确的 `>`、`Out-File` 或跨 shell 管道覆盖中文关键文件。
- 修改后重新读取文件，并检查 `�`、`锟斤拷` 等乱码特征。
- Git 中突然出现整文件中文变化时，先检查是否发生整文件转码。

## 十、出现问题时

### 终端乱码但文件正常

检查：

```powershell
[Console]::InputEncoding.WebName
[Console]::OutputEncoding.WebName
$OutputEncoding.WebName
```

重新打开终端，确认 Profile 已加载。

### PowerShell 5.1 无法解析含中文的 `.ps1`

把脚本保存为 UTF-8 BOM。仅修改控制台编码不能解决 PowerShell 5.1 对无 BOM 脚本的解析问题。

### 文件已经出现 `�`

停止写入。优先从 Git、备份或原始来源恢复，因为替换字符通常说明原始字节信息已经丢失。

### 需要读取 GBK 文件

先备份原文件，再明确按代码页 936 读取。不要先按 UTF-8 错误读取后再写回。

## 十一、完成标准

满足以下条件即可视为部署完成：

- Codex 全局 `AGENTS.md` 中存在中文编码规则。
- PowerShell 5.1 验证脚本通过。
- PowerShell 7 验证脚本通过。
- 中文样本能被两种 PowerShell 正确读取。
- 项目根目录存在 `.editorconfig`。
- 未对任何原有 GBK 或未知编码文件进行未经确认的批量转码。
