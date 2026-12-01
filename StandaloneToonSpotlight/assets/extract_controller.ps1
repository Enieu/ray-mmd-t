$ErrorActionPreference = "Stop"
$source = Join-Path $PSScriptRoot "SpotLight.pmx.base64"
$target = Join-Path $PSScriptRoot "SpotLight.pmx"
$encoded = (Get-Content -Raw -LiteralPath $source) -replace "\s", ""
[System.IO.File]::WriteAllBytes($target, [System.Convert]::FromBase64String($encoded))
Write-Host "Created $target"
