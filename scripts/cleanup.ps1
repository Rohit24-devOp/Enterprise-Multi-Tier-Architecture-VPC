# Enterprise Multi-Tier AWS Network Architecture Teardown Script (PowerShell)
# Cleans up all Terraform-managed resources and verifies deletion.

$ErrorActionPreference = "Stop"

Write-Host "====================================================" -ForegroundColor Yellow
Write-Host "       STARTING RESOURCE TEARDOWN PROCEDURE         " -ForegroundColor Yellow
Write-Host "====================================================" -ForegroundColor Yellow

# Check if Terraform is installed
if (-not (Get-Command terraform -ErrorAction SilentlyContinue)) {
    Write-Error "Terraform is not installed or not in PATH."
    exit 1
}

# Initialize terraform
Write-Host "`nStep 1: Initializing Terraform environment..." -ForegroundColor White
terraform init

# Run terraform destroy
Write-Host "`nStep 2: Commencing Terraform Teardown..." -ForegroundColor White
terraform destroy -auto-approve

# Verification Check
Write-Host "`nStep 3: Verification Check..." -ForegroundColor Green
Write-Host "Verifying if any assets are left behind..." -ForegroundColor White

$remainingState = terraform state list 2>$null
$remainingCount = ($remainingState | Measure-Object).Count

if ($remainingCount -eq 0) {
    Write-Host "SUCCESS: All resources have been completely destroyed!" -ForegroundColor Green
    Write-Host "No AWS charges will accumulate from this project." -ForegroundColor Green
} else {
    Write-Host "WARNING: $remainingCount resources are still present in Terraform state!" -ForegroundColor Red
    Write-Host "Please inspect 'terraform state list' and destroy them manually if necessary." -ForegroundColor Red
}

Write-Host "====================================================" -ForegroundColor Yellow
Write-Host "              TEARDOWN PROCESS COMPLETE             " -ForegroundColor Yellow
Write-Host "====================================================" -ForegroundColor Yellow
