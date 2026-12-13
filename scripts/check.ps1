# Analyses the app and runs the app, AI worker and Stripe tests.
$root = Split-Path -Parent $PSScriptRoot
$failed = @()

function Invoke-Step($name, $folder, $command) {
    Write-Host "`n== $name" -ForegroundColor Cyan
    Push-Location "$root\$folder"
    try {
        & $command
        if ($LASTEXITCODE -ne 0) { $script:failed += $name }
    } finally { Pop-Location }
}

Invoke-Step 'Analyze' 'app' { flutter analyze --no-fatal-infos }
Invoke-Step 'App tests' 'app' { flutter test }
Invoke-Step 'AI worker tests' 'backend\ai-worker' { node --test }
Invoke-Step 'Stripe tests' 'backend\stripe' { python -B -m unittest }

if ($failed.Count -gt 0) {
    Write-Host "`nFailed: $($failed -join ', ')" -ForegroundColor Red
    exit 1
}
Write-Host "`nEverything passed." -ForegroundColor Green
