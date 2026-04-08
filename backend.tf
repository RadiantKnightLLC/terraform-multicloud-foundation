# S3 Backend Configuration Template
# Copy this file to environments/<env>/backend.tf and customize per environment

# terraform {
#   backend "s3" {
#     bucket         = "your-terraform-state-bucket"
#     key            = "terraform-multicloud-foundation/state.tfstate"
#     region         = "us-west-2"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock"
#     
#     # Enable versioning for state recovery
#     versioning = true
#     
#     # Enable MFA delete for additional security (optional)
#     # mfa_delete = true
#   }
# }

# IMPORTANT: Replace the following before use:
# - bucket: Your S3 bucket name for Terraform state
# - key: Unique path per environment (e.g., "dev/eks/terraform.tfstate")
# - region: Your preferred AWS region
# - dynamodb_table: DynamoDB table for state locking (prevents concurrent modifications)
#
# Example for dev environment:
# key = "environments/dev/terraform.tfstate"
#
# Example for prod environment:
# key = "environments/prod/terraform.tfstate"

# Alternative: Use partial configuration with -backend-config flags
# terraform init -backend-config="bucket=your-bucket" -backend-config="key=dev/state.tfstate"
