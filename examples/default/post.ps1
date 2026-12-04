$ErrorActionPreference = "Stop"

$environmentPath = Join-Path $PSScriptRoot ".env"
$ownershipPath = Join-Path $PSScriptRoot ".env.avm-owned"
if (-not (Test-Path -LiteralPath $ownershipPath)) {
  return
}

Remove-Item -LiteralPath $environmentPath -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath $ownershipPath -Force -ErrorAction SilentlyContinue
