# Destroy GKE Cluster
# This script safely destroys the GKE cluster to avoid unnecessary charges

param(
    [switch]$Force = $false
)

$Red = [System.ConsoleColor]::Red
$Yellow = [System.ConsoleColor]::Yellow
$Green = [System.ConsoleColor]::Green

function Write-Warning-Custom {
    Write-Host "⚠ $args" -ForegroundColor $Yellow
}

function Write-Info {
    Write-Host "✓ $args" -ForegroundColor $Green
}

Write-Warning-Custom "WARNING: This will destroy all GKE cluster resources!"
Write-Host "This action cannot be undone." -ForegroundColor $Red
Write-Host ""

if (-not $Force) {
    $response = Read-Host "Type 'destroy' to confirm"
    if ($response -ne "destroy") {
        Write-Host "Cancelled" -ForegroundColor $Yellow
        exit 0
    }
}

Write-Host "Destroying cluster..." -ForegroundColor Cyan
Push-Location ".\terraform\environments\dev"

terraform destroy

if ($LASTEXITCODE -eq 0) {
    Write-Info "Cluster destroyed successfully"
    Write-Host ""
    Write-Info "Don't forget to:"
    Write-Host "  - Check GCP Console for any remaining resources"
    Write-Host "  - Verify no compute instances are running"
    Write-Host "  - Check billing for any pending charges"
} else {
    Write-Host "Destroy failed. Check the error messages above." -ForegroundColor $Red
}

Pop-Location
