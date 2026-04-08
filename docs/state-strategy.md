# Terraform State Management Strategy

## Overview

This document outlines the strategy for managing Terraform state across environments in the GitOps-FinOps showcase.

## State Storage

### Backend: AWS S3 with DynamoDB Locking

We use S3 with DynamoDB for state locking to ensure:
- **Durability**: S3 provides 99.999999999% (11 9's) durability
- **Consistency**: DynamoDB prevents concurrent modifications
- **Security**: State files are encrypted at rest
- **Auditability**: S3 versioning provides historical state tracking

### State File Organization

```
s3://your-terraform-state-bucket/
├── environments/
│   ├── dev/
│   │   └── terraform.tfstate
│   ├── staging/
│   │   └── terraform.tfstate
│   └── prod/
│       └── terraform.tfstate
└── global/
    └── terraform.tfstate  # For cross-environment resources
```

## Environment Separation

Each environment maintains its own state file:

| Environment | State Path | Lock Table |
|-------------|------------|------------|
| dev | `environments/dev/terraform.tfstate` | `terraform-state-lock-dev` |
| staging | `environments/staging/terraform.tfstate` | `terraform-state-lock-staging` |
| prod | `environments/prod/terraform.tfstate` | `terraform-state-lock-prod` |

## State Isolation Strategies

### 1. Workspace-based Isolation (Not Used)

Terraform workspaces allow multiple states in one backend configuration.

**Pros:**
- Simple configuration
- Easy switching between environments

**Cons:**
- Risk of applying to wrong environment
- Limited visibility into which workspace is active
- Not suitable for production separation

**Status:** ❌ Not used in this project

### 2. File-based Isolation (Implemented)

Separate backend configurations per environment with distinct state files.

**Pros:**
- Strong environment separation
- Independent backend configurations
- Clear per-environment credentials

**Cons:**
- More configuration files
- Requires directory switching

**Status:** ✅ Used for this project

## State Security

### Encryption

- **At Rest**: SSE-S3 or SSE-KMS encryption on S3 bucket
- **In Transit**: TLS 1.2+ for all API communications

### Access Control

```hcl
# S3 Bucket Policy (example)
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::your-terraform-state-bucket/*",
      "Condition": {
        "Bool": {
          "aws:SecureTransport": "false"
        }
      }
    }
  ]
}
```

### Sensitive Data

State files may contain sensitive values. We mitigate this by:

1. **Marking outputs as sensitive**:
   ```hcl
   output "database_password" {
     value     = aws_db_instance.main.password
     sensitive = true
   }
   ```

2. **Using AWS Secrets Manager** for credentials instead of storing in state

3. **S3 bucket policies** restricting access to specific roles

## State Recovery

### S3 Versioning

Enable versioning on the state bucket for recovery:

```bash
aws s3api put-bucket-versioning \
  --bucket your-terraform-state-bucket \
  --versioning-configuration Status=Enabled
```

### State Backup

Create periodic backups using:

```bash
# Download current state
aws s3 cp s3://your-bucket/environments/dev/terraform.tfstate \
  ./backups/terraform-$(date +%Y%m%d).tfstate
```

### Recovery Procedures

#### Scenario 1: Corrupted State

```bash
# List versions
aws s3api list-object-versions \
  --bucket your-terraform-state-bucket \
  --prefix environments/dev/terraform.tfstate

# Restore previous version
aws s3api copy-object \
  --copy-source your-bucket/environments/dev/terraform.tfstate?versionId=xxx \
  --bucket your-bucket \
  --key environments/dev/terraform.tfstate
```

#### Scenario 2: Lost State

If state is completely lost:

1. Import existing resources:
   ```bash
   terraform import aws_vpc.main vpc-xxx
   terraform import aws_eks_cluster.main cluster-name
   ```

2. Use `terraform plan` to verify alignment

## Lock Management

### Force Unlock (Emergency Only)

If a lock persists after a failed operation:

```bash
# Get lock ID from error message
terraform force-unlock <LOCK_ID>
```

⚠️ **Warning**: Only use when no other process is running

### DynamoDB Lock Table Schema

```json
{
  "LockID": {
    "S": "your-bucket/environments/dev/terraform.tfstate"
  },
  "Info": {
    "S": "{...}"
  }
}
```

## CI/CD Integration

### GitHub Actions Example

```yaml
- name: Terraform Init
  run: |
    terraform init \
      -backend-config="bucket=${{ secrets.TF_STATE_BUCKET }}" \
      -backend-config="key=environments/dev/terraform.tfstate" \
      -backend-config="dynamodb_table=${{ secrets.TF_LOCK_TABLE }}"
```

### Terraform Cloud Alternative

For teams preferring SaaS:
- Native VCS integration
- Remote execution
- Cost estimation
- Policy enforcement

## Best Practices

1. **Always run `terraform plan` before apply**
2. **Use CI/CD pipelines** for production changes
3. **Review state changes** in plan output
4. **Enable S3 versioning** for rollback capability
5. **Separate state per environment** (never share)
6. **Use remote state** for team collaboration
7. **Lock state** during operations (automatic with DynamoDB)
8. **Regular state backups** for disaster recovery

## Troubleshooting

| Issue | Cause | Solution |
|-------|-------|----------|
| State locked | Previous operation failed | `terraform force-unlock` |
| State out of sync | Manual AWS changes | `terraform refresh` or `import` |
| Backend config error | Wrong bucket/table name | Verify backend.tf values |
| Permission denied | IAM insufficient | Check S3/DynamoDB permissions |

## Migration Guide

### Migrating from Local to Remote State

```bash
# 1. Configure backend
cat > backend.tf << 'EOF'
terraform {
  backend "s3" {
    bucket = "your-bucket"
    key    = "path/to/state"
    region = "us-west-2"
  }
}
EOF

# 2. Initialize with migration
terraform init -migrate-state

# 3. Verify
terraform state list
```
