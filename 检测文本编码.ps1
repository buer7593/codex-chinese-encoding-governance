param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Path
)

$resolvedPath = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).Path
$bytes = [System.IO.File]::ReadAllBytes($resolvedPath)

function Test-StrictUtf8 {
    param([byte[]]$InputBytes)

    try {
        $strictUtf8 = New-Object System.Text.UTF8Encoding($false, $true)
        [void]$strictUtf8.GetString($InputBytes)
        return $true
    }
    catch {
        return $false
    }
}

$encoding = 'Unknown'
$bomLength = 0

if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
    $encoding = 'UTF-8 BOM'
    $bomLength = 3
}
elseif ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
    $encoding = 'UTF-16 LE BOM'
    $bomLength = 2
}
elseif ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF) {
    $encoding = 'UTF-16 BE BOM'
    $bomLength = 2
}
elseif (Test-StrictUtf8 -InputBytes $bytes) {
    $encoding = 'UTF-8 (no BOM) or ASCII'
}
else {
    $encoding = 'Not valid UTF-8; likely GBK/legacy encoding or binary'
}

[pscustomobject]@{
    Path       = $resolvedPath
    ByteLength = $bytes.Length
    Encoding   = $encoding
    BomLength  = $bomLength
}

