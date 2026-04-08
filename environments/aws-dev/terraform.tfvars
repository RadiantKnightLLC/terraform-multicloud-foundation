# AWS Development Environment Configuration
# Copy this file and customize values as needed

# AWS Configuration
aws_region = "us-east-1"

# Cluster Configuration
cluster_name       = "gitops-finops-dev"
kubernetes_version = "1.28"

# VPC Configuration
vpc_cidr                = "10.0.0.0/16"
availability_zone_count = 2

# Node Group Configuration
node_instance_types = ["t3.medium"]
node_desired_size   = 2
node_min_size       = 1
node_max_size       = 3

# Security - restrict to your IP for production use
cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"]

# Logging (reduced for cost savings in dev)
cluster_enabled_log_types  = ["api", "audit"]
cluster_log_retention_days = 3

# Tagging Configuration
environment   = "dev"
owner         = "platform-team"
cost_center   = "engineering"
initiative    = "gitops-finops-showcase"
offhours      = "on"

# IMPORTANT: Before applying:
# 1. Update backend.tf with your S3 bucket and DynamoDB table names
# 2. Replace "0.0.0.0/0" with your specific IP range for security
# 3. Adjust instance types and sizes based on your workload requirements
# 4. Ensure you have the necessary AWS permissions
