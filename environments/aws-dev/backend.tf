# Environment-specific backend configuration
# Using local backend for initial testing (S3 backend will be configured later)

terraform {
  # Local backend for initial development/testing
  # To migrate to S3 backend later, run:
  # terraform init -migrate-state -backend-config="bucket=your-bucket" ...
}

# Future S3 Backend Configuration:
# terraform {
#   backend "s3" {
#     bucket         = "your-terraform-state-bucket-dev"
#     key            = "environments/dev/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "terraform-state-lock-dev"
#   }
# }
