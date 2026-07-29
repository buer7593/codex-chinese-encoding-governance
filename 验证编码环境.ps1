$samplePath = Join-Path $PSScriptRoot '中文编码验证样本.txt'
$expectedFirstLine = '中文编码验证：你好，世界。'
$actualFirstLine = Get-Content -LiteralPath $samplePath -TotalCount 1

$result = [pscustomobject]@{
    PowerShellVersion = $PSVersionTable.PSVersion.ToString()
    OutputEncoding    = $OutputEncoding.WebName
    ConsoleInput      = [Console]::InputEncoding.WebName
    ConsoleOutput     = [Console]::OutputEncoding.WebName
    FirstLine         = $actualFirstLine
    ChineseTextPass   = ($actualFirstLine -eq $expectedFirstLine)
}

$result

if ($result.OutputEncoding -ne 'utf-8' -or
    $result.ConsoleInput -ne 'utf-8' -or
    $result.ConsoleOutput -ne 'utf-8' -or
    -not $result.ChineseTextPass) {
    throw 'UTF-8 environment verification failed.'
}

