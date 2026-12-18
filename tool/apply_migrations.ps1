# Applies db/migrations/*.sql to Neon Postgres (ordered by filename).
# Requires DATABASE_URL in tool/local.env or the environment.
#
#   .\tool\apply_migrations.ps1
#
# Then refresh Data API schema cache:
#   .\tool\refresh_neon_schema_cache.ps1
# or Neon Console → Data API → Refresh schema cache.

$ErrorActionPreference = 'Stop'

$root = Resolve-Path (Join-Path $PSScriptRoot '..')

$envFile = Join-Path $PSScriptRoot 'local.env'
if (Test-Path $envFile) {
  Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*#' -or $_ -match '^\s*$') { return }
    $name, $value = $_ -split '=', 2
    if ($name -and $null -ne $value -and -not [Environment]::GetEnvironmentVariable($name.Trim())) {
      Set-Item -Path "Env:$($name.Trim())" -Value $value.Trim()
    }
  }
}

if (-not $env:DATABASE_URL) {
  Write-Error @"
DATABASE_URL is missing. Add it to tool/local.env from Neon Console →
Connection details (URI with sslmode=require), then re-run:

  .\tool\apply_migrations.ps1
"@
}

$py = Join-Path $PSScriptRoot '_apply_migrations.py'
if (-not (Test-Path $py)) {
  Write-Error "Missing tool/_apply_migrations.py"
}
python $py
if ($LASTEXITCODE -ne 0) {
  Write-Error "Migration script failed (exit $LASTEXITCODE)"
}

$refresh = Join-Path $PSScriptRoot 'refresh_neon_schema_cache.ps1'
if ($env:NEON_API_KEY -and $env:NEON_PROJECT_ID -and $env:NEON_BRANCH_ID) {
  Write-Host "Refreshing Data API schema cache..."
  & $refresh
} else {
  Write-Host "Done. In Neon Console → Data API, click Refresh schema cache."
}
