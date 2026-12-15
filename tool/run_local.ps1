# Runs the Flutter app with Neon dart-defines from tool/local.env (gitignored).
$ErrorActionPreference = 'Stop'
$envFile = Join-Path $PSScriptRoot 'local.env'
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

$defines = @(
  "--dart-define=NEON_DATA_API_URL=$env:NEON_DATA_API_URL",
  "--dart-define=NEON_AUTH_URL=$env:NEON_AUTH_URL"
)
if ($env:GOOGLE_CLIENT_ID) {
  $defines += "--dart-define=GOOGLE_CLIENT_ID=$env:GOOGLE_CLIENT_ID"
}

Set-Location (Join-Path $PSScriptRoot '..')
flutter run @defines @args
