$ErrorActionPreference = "Stop"

$keyDirectory = Join-Path ([IO.Path]::GetTempPath()) "avm-hci-ssh-$([guid]::NewGuid().ToString('N'))"
$privateKeyPath = Join-Path $keyDirectory "id_rsa"
$publicKeyPath = "$privateKeyPath.pub"
$environmentPath = Join-Path $PSScriptRoot ".env"
$ownershipPath = Join-Path $PSScriptRoot ".env.avm-owned"

if (Test-Path -LiteralPath $environmentPath) {
  throw "Refusing to overwrite the existing $environmentPath file."
}
Set-Content -LiteralPath $ownershipPath -Value "owned-by-pre" -Encoding utf8NoBOM
New-Item -ItemType Directory -Path $keyDirectory -ErrorAction Stop | Out-Null
try {
  & ssh-keygen -q -t rsa -b 4096 -N "" -f $privateKeyPath
  if ($LASTEXITCODE -ne 0) {
    throw "ssh-keygen failed with exit code $LASTEXITCODE."
  }

  $publicKey = (Get-Content -LiteralPath $publicKeyPath -Raw -ErrorAction Stop).Trim()
  "TF_VAR_ssh_public_key=$publicKey" | Set-Content -LiteralPath $environmentPath -Encoding utf8NoBOM
}
finally {
  Remove-Item -LiteralPath $keyDirectory -Recurse -Force -ErrorAction Stop
}
