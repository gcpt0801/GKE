# GKE Terraform Setup Script
# Run this script to set up your GKE cluster on free tier

param(
    [string]$ProjectId = $null,
    [string]$Region = "us-central1"
)

# Colors for output
$Green = [System.ConsoleColor]::Green
$Red = [System.ConsoleColor]::Red
$Yellow = [System.ConsoleColor]::Yellow

function Write-Info {
    Write-Host "✓ $args" -ForegroundColor $Green
}

function Write-Error-Custom {
    Write-Host "✗ $args" -ForegroundColor $Red
}

function Write-Warning-Custom {
    Write-Host "⚠ $args" -ForegroundColor $Yellow
}

# Step 1: Check prerequisites
Write-Host "Checking prerequisites..." -ForegroundColor Cyan

# Check gcloud
try {
    $null = gcloud --version
    Write-Info "Google Cloud SDK installed"
} catch {
    Write-Error-Custom "Google Cloud SDK not found. Please install it first."
    exit 1
}

# Check Terraform
try {
    $null = terraform --version
    Write-Info "Terraform installed"
} catch {
    Write-Error-Custom "Terraform not found. Please install it first."
    exit 1
}

# Check kubectl
try {
    $null = kubectl version --client
    Write-Info "kubectl installed"
} catch {
    Write-Warning-Custom "kubectl not found. Installing..."
    gcloud components install kubectl
}

# Step 2: Get Project ID if not provided
if (-not $ProjectId) {
    $ProjectId = gcloud config get-value project
    if (-not $ProjectId) {
        Write-Error-Custom "Project ID not set. Run: gcloud config set project YOUR_PROJECT_ID"
        exit 1
    }
}

Write-Info "Using Project ID: $ProjectId"
Write-Info "Using Region: $Region"

# Step 3: Enable required APIs
Write-Host "Enabling required APIs..." -ForegroundColor Cyan
gcloud services enable container.googleapis.com --project=$ProjectId
gcloud services enable compute.googleapis.com --project=$ProjectId
Write-Info "APIs enabled successfully"

# Step 4: Update terraform.tfvars
Write-Host "Updating terraform configuration..." -ForegroundColor Cyan
$tfvars_path = ".\terraform\environments\dev\terraform.tfvars"

if (Test-Path $tfvars_path) {
    $content = Get-Content $tfvars_path -Raw
    $content = $content -replace 'project_id\s*=\s*"[^"]*"', "project_id = `"$ProjectId`""
    $content = $content -replace 'region\s*=\s*"[^"]*"', "region = `"$Region`""
    Set-Content -Path $tfvars_path -Value $content
    Write-Info "Configuration updated"
} else {
    Write-Error-Custom "terraform.tfvars not found at $tfvars_path"
    exit 1
}

# Step 5: Initialize Terraform
Write-Host "Initializing Terraform..." -ForegroundColor Cyan
Push-Location ".\terraform\environments\dev"
terraform init
if ($LASTEXITCODE -ne 0) {
    Write-Error-Custom "Terraform init failed"
    Pop-Location
    exit 1
}
Write-Info "Terraform initialized"

# Step 6: Show plan
Write-Host "Creating Terraform plan..." -ForegroundColor Cyan
terraform plan -out=tfplan
if ($LASTEXITCODE -ne 0) {
    Write-Error-Custom "Terraform plan failed"
    Pop-Location
    exit 1
}

# Step 7: Ask for confirmation
Write-Host "Ready to deploy GKE cluster?" -ForegroundColor Yellow
Write-Host "This will create resources and may incur costs." -ForegroundColor Yellow
$response = Read-Host "Type 'yes' to proceed"

if ($response -eq "yes") {
    Write-Host "Deploying cluster..." -ForegroundColor Cyan
    terraform apply tfplan
    
    if ($LASTEXITCODE -eq 0) {
        Write-Info "GKE cluster deployed successfully!"
        Write-Host ""
        Write-Host "Next steps:" -ForegroundColor Cyan
        Write-Host "1. Configure kubectl: gcloud container clusters get-credentials gke-cluster-dev --region $Region"
        Write-Host "2. Verify cluster: kubectl get nodes"
        Write-Host "3. Deploy applications: kubectl apply -f your-app.yaml"
    } else {
        Write-Error-Custom "Deployment failed"
        Pop-Location
        exit 1
    }
} else {
    Write-Warning-Custom "Deployment cancelled"
}

Pop-Location
Write-Host ""
Write-Info "Setup complete!"
