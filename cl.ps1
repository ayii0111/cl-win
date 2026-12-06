<#
.SYNOPSIS
  cl：在指定目錄啟動 claude，結束後自動回到原目錄

.DESCRIPTION
  cl                 於當前目錄啟動 claude
  cl <目錄>          於指定目錄啟動 claude（可用相對路徑）
  cl -r [目錄]       以 resume 模式啟動（claude --resume）
  cl -c [目錄]       以 continue 模式啟動（claude --continue）
#>
[CmdletBinding()]
param(
    [switch]$r,
    [switch]$c,
    [Parameter(Position = 0)]
    [string]$Path = '.'
)

if ($r -and $c) {
    Write-Host 'Error: -r 與 -c 不能同時使用' -ForegroundColor Red
    exit 1
}

if (-not (Get-Command claude -CommandType Application -ErrorAction SilentlyContinue)) {
    Write-Host 'Error: 找不到 claude 指令，請先安裝 Claude Code' -ForegroundColor Red
    exit 1
}

$target = Resolve-Path -LiteralPath $Path -ErrorAction SilentlyContinue
if (-not $target -or -not (Test-Path -LiteralPath $target.ProviderPath -PathType Container)) {
    Write-Host "Error: 找不到目錄 $Path" -ForegroundColor Red
    exit 1
}

$claudeArgs = @()
if ($r) { $claudeArgs += '--resume' }
if ($c) { $claudeArgs += '--continue' }

# Pop-Location 放在 finally：claude 被 Ctrl+C 中斷時也會回到原目錄
Push-Location -LiteralPath $target.ProviderPath
try {
    & claude @claudeArgs
} finally {
    Pop-Location
}
exit $LASTEXITCODE
