param(
    [switch]$Preview,
    [switch]$NoClean
)

$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $repoRoot

if (-not (Get-Command quarto -ErrorAction SilentlyContinue)) {
    Write-Error "Quarto CLI is not installed or not on PATH. Install from https://quarto.org/docs/get-started/."
}

$docsPath = Join-Path $repoRoot "docs"

if (-not $NoClean) {
    Write-Host "Cleaning docs/ before render..." -ForegroundColor Yellow
    if (-not (Test-Path $docsPath)) {
        New-Item -ItemType Directory -Path $docsPath | Out-Null
    } else {
        Get-ChildItem -Path $docsPath -Force |
            Where-Object { $_.Name -notin @("CNAME", ".nojekyll") } |
            Remove-Item -Recurse -Force
    }
}

Write-Host "Rendering Quarto project to docs/..." -ForegroundColor Cyan
quarto render

if ($LASTEXITCODE -ne 0) {
    Write-Error "Quarto render failed with exit code $LASTEXITCODE"
}

Write-Host "Render complete. Output is in docs/." -ForegroundColor Green

if ($Preview) {
    Write-Host "Starting local preview server..." -ForegroundColor Cyan
    quarto preview --no-browser
}
