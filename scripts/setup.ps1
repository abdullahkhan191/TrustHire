# Checks the tools and downloads the project's packages.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

foreach ($tool in 'flutter', 'node', 'python') {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        Write-Host "Missing: $tool is not on PATH." -ForegroundColor Red
        exit 1
    }
}

Push-Location "$root\app"
try {
    flutter pub get
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} finally { Pop-Location }

Write-Host "Ready. The AI worker and Stripe tool need no packages for their tests."
