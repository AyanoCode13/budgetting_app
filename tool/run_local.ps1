# Runs the Flutter app with Neon dart-defines from tool/local.env (gitignored).
# Also writes tool/dart_defines.json for IDE launches (--dart-define-from-file).
$ErrorActionPreference = 'Stop'
$envFile = Join-Path $PSScriptRoot 'local.env'
$definesFile = Join-Path $PSScriptRoot 'dart_defines.json'
if (-not (Test-Path $envFile)) {
  Write-Error "Missing $envFile — copy local.env.example to local.env and fill in Neon URLs."
}

Get-Content $envFile | ForEach-Object {
  $line = $_.Trim()
  if ($line -eq '' -or $line.StartsWith('#')) { return }
  $parts = $line.Split('=', 2)
  if ($parts.Length -ne 2) { return }
  Set-Item -Path "Env:$($parts[0])" -Value $parts[1].Trim("'").Trim('"')
}

if (-not $env:NEON_DATA_API_URL) {
  Write-Error 'NEON_DATA_API_URL must be set in tool/local.env'
}
if (-not $env:NEON_AUTH_URL) {
  Write-Error 'NEON_AUTH_URL must be set in tool/local.env'
}

# JSON for --dart-define-from-file (Flutter / IDE).
$defineMap = [ordered]@{
  NEON_DATA_API_URL = $env:NEON_DATA_API_URL
  NEON_AUTH_URL     = $env:NEON_AUTH_URL
}
if ($env:GOOGLE_CLIENT_ID) {
  $defineMap.GOOGLE_CLIENT_ID = $env:GOOGLE_CLIENT_ID
}
if ($env:STRIPE_PUBLISHABLE_KEY) {
  $defineMap.STRIPE_PUBLISHABLE_KEY = $env:STRIPE_PUBLISHABLE_KEY
}
if ($env:NEON_FUNCTION_URL) {
  $defineMap.NEON_FUNCTION_URL = $env:NEON_FUNCTION_URL
}
$json = $defineMap | ConvertTo-Json -Compress
[System.IO.File]::WriteAllText($definesFile, $json)

Set-Location (Join-Path $PSScriptRoot '..')
flutter run "--dart-define-from-file=$definesFile" @args
