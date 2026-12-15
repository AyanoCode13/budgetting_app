# Refreshes Neon Data API schema cache for a branch (safe empty PATCH — no settings change).
# Use after applying SQL migrations on production / preview branches.
#
# Required in tool/local.env (or process env):
#   NEON_API_KEY
#   NEON_PROJECT_ID
#   NEON_BRANCH_ID   (production branch id, e.g. br-xxxxx)
# Optional:
#   NEON_DATABASE    (default: neondb)

$ErrorActionPreference = 'Stop'

$envFile = Join-Path $PSScriptRoot 'local.env'
if (Test-Path $envFile) {
  Get-Content $envFile | ForEach-Object {
    if ($_ -match '^\s*#' -or $_ -match '^\s*$') { return }
    $name, $value = $_ -split '=', 2
    if ($name -and $value -and -not [Environment]::GetEnvironmentVariable($name.Trim())) {
      Set-Item -Path "Env:$($name.Trim())" -Value $value.Trim()
    }
  }
}

$apiKey = $env:NEON_API_KEY
$projectId = $env:NEON_PROJECT_ID
$branchId = $env:NEON_BRANCH_ID
$database = if ($env:NEON_DATABASE) { $env:NEON_DATABASE } else { 'neondb' }

if (-not $apiKey -or -not $projectId -or -not $branchId) {
  Write-Error @"
Missing Neon credentials. Set NEON_API_KEY, NEON_PROJECT_ID, and NEON_BRANCH_ID
in tool/local.env (see tool/local.env.example), then re-run.

Console fallback: Neon → Postgres → Data API → Refresh schema cache
(on the production branch).
"@
}

$url = "https://console.neon.tech/api/v2/projects/$projectId/branches/$branchId/data-api/$database"
Write-Host "Refreshing Data API schema cache for $projectId / $branchId / $database ..."

$response = Invoke-WebRequest `
  -Method Patch `
  -Uri $url `
  -Headers @{
    Authorization = "Bearer $apiKey"
    'Content-Type' = 'application/json'
    Accept = 'application/json'
  } `
  -Body '{}'

Write-Host "Done (HTTP $($response.StatusCode)). New tables/columns should be visible to the Data API."
