#!/bin/bash

# Enterprise Multi-Tier AWS Network Architecture Teardown Script
# Strictly cleans up all Terraform-managed resources and verifies deletion.

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0;31m' # No Color
YELLOW='\033[1;33m'

echo -e "${YELLOW}====================================================${NC}"
echo -e "${YELLOW}       STARTING RESOURCE TEARDOWN PROCEDURE         ${NC}"
echo -e "${YELLOW}====================================================${NC}"

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}Error: Terraform is not installed or not in PATH.${NC}"
    exit 1
fi

# Initialize terraform just in case
echo -e "\nStep 1: Initializing Terraform environment..."
terraform init

# Run terraform destroy
echo -e "\nStep 2: Commencing Terraform Teardown..."
terraform destroy -auto-approve

echo -e "\n${GREEN}Step 3: Verification Check...${NC}"
echo "Verifying if any assets are left behind..."

# Check state
REMAINING_RESOURCES=$(terraform state list 2>/dev/null | wc -l)

if [ "$REMAINING_RESOURCES" -eq 0 ]; then
    echo -e "${GREEN}SUCCESS: All resources have been completely destroyed!${NC}"
    echo -e "${GREEN}No AWS charges will accumulate from this project.${NC}"
else
    echo -e "${RED}WARNING: $REMAINING_RESOURCES resources are still present in Terraform state!${NC}"
    echo "Please inspect 'terraform state list' and destroy them manually if necessary."
fi

echo -e "${YELLOW}====================================================${NC}"
echo -e "${YELLOW}              TEARDOWN PROCESS COMPLETE             ${NC}"
echo -e "${YELLOW}====================================================${NC}"
