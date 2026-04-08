# FinOps Tagging Policy

## Overview

This document defines the mandatory and optional tagging strategy for all resources in the GitOps-FinOps showcase. Proper tagging enables:

- **Cost Allocation**: Attribute costs to teams, projects, and environments
- **Resource Discovery**: Quickly find resources by purpose or owner
- **Automation**: Trigger workflows based on tag values
- **Compliance**: Demonstrate governance and control
- **Lifecycle Management**: Identify stale or abandoned resources

## Mandatory Tags

All resources created by this Terraform configuration **must** include these tags:

| Tag | Description | Example Values |
|-----|-------------|----------------|
| `environment` | Deployment environment | `dev`, `staging`, `prod` |
| `owner` | Team or individual responsible | `platform-team`, `data-engineering` |
| `cost-center` | Cost allocation bucket | `engineering`, `marketing`, `r&d` |
| `initiative` | Project or program name | `gitops-finops-showcase` |
| `managed-by` | Management tool | `terraform` |
| `offhours` | Shutdown eligibility | `on`, `off` |

## Tag Specifications

### environment

**Purpose**: Identify the lifecycle stage of the resource

**Values**:
- `dev` / `development`: Development and testing
- `staging`: Pre-production validation
- `prod` / `production`: Customer-facing workloads

**Usage**:
```hcl
tags = {
  environment = "dev"
}
```

**Cost Impact**: Used to allocate spend by environment. Development resources typically cost 70% less than production due to smaller instance sizes and off-hours shutdown.

### owner

**Purpose**: Establish accountability and escalation path

**Values**: Team name, email, or identifier
- `platform-team`
- `sre-team`
- `data-engineering`

**Usage**:
```hcl
tags = {
  owner = "platform-team"
}
```

**Automation**: Lambdas can send cost alerts to owners based on this tag.

### cost-center

**Purpose**: Map resources to budget categories

**Values**:
- `engineering`
- `infrastructure`
- `research`
- `marketing`

**Usage**:
```hcl
tags = {
  cost-center = "engineering"
}
```

**Billing Integration**: Export AWS Cost and Usage Reports with this tag for chargeback.

### initiative

**Purpose**: Track resources by project or program

**Values**:
- `gitops-finops-showcase`
- `migration-2024`
- `platform-modernization`

**Usage**:
```hcl
tags = {
  initiative = "gitops-finops-showcase"
}
```

**Reporting**: Use in Cost Explorer filters and custom reports.

### managed-by

**Purpose**: Identify resources under infrastructure-as-code management

**Values**:
- `terraform`
- `cloudformation`
- `manual` (for exceptions)

**Usage**:
```hcl
tags = {
  managed-by = "terraform"
}
```

**Governance**: Identify drift by comparing tagged resources with IaC state.

### offhours

**Purpose**: Enable automated start/stop schedules

**Values**:
- `on`: Can be shut down during off-hours (dev environments)
- `off`: Must remain running (production)

**Usage**:
```hcl
tags = {
  offhours = "on"
}
```

**Automation**: Lambda functions can read this tag and stop/start instances accordingly.

**Potential Savings**: 60-70% for development environments running only during business hours.

## Optional Tags

These tags provide additional context when applicable:

| Tag | Use Case | Example |
|-----|----------|---------|
| `data-classification` | Security level | `public`, `internal`, `confidential` |
| `backup-policy` | Backup requirements | `daily`, `weekly`, `none` |
| `auto-shutdown` | Specific shutdown time | `20:00` |
| `auto-start` | Specific start time | `08:00` |
| `expiration-date` | Resource lifetime | `2024-12-31` |
| `workload-type` | Resource purpose | `web`, `api`, `database`, `cache` |

## Tag Implementation

### Using the Common Tags Module

```hcl
module "common_tags" {
  source = "./modules/common-tags"

  environment = "dev"
  owner       = "platform-team"
  cost_center = "engineering"
  offhours    = "on"
}

# Apply to all resources
resource "aws_instance" "example" {
  # ... configuration ...
  tags = module.common_tags.all_tags
}
```

### Provider Default Tags (AWS)

```hcl
provider "aws" {
  default_tags {
    tags = {
      managed-by = "terraform"
      initiative = "gitops-finops-showcase"
    }
  }
}
```

### Resource-Specific Tags

Merge common tags with resource-specific values:

```hcl
tags = merge(
  module.common_tags.all_tags,
  {
    Name        = "${var.cluster_name}-worker-node"
    workload    = "general"
    backup-policy = "none"
  }
)
```

## Tag Validation

### Terraform Validation Rules

```hcl
variable "environment" {
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "offhours" {
  validation {
    condition     = contains(["on", "off"], var.offhours)
    error_message = "Offhours must be on or off."
  }
}
```

### Policy as Code (OPA/Sentinel)

Example Sentinel policy:

```python
import "tfplan"

mandatory_tags = ["environment", "owner", "cost-center", "managed-by"]

main = rule {
    all tfplan.resources.aws_eks_cluster as _, instances {
        all instances as _, r {
            all mandatory_tags as t {
                r.applied.tags contains t
            }
        }
    }
}
```

## Cost Allocation Reports

### AWS Cost Explorer

1. Navigate to Cost Explorer
2. Select "Tags" as a dimension
3. Filter by mandatory tags
4. Save as custom report

### Example Queries

**Cost by Environment**:
```
GROUP BY: environment
FILTER: None
TIME: Last 30 days
```

**Cost by Owner**:
```
GROUP BY: owner
FILTER: environment = dev
TIME: Month-to-date
```

**Cost of GitOps-FinOps Project**:
```
GROUP BY: cost-center
FILTER: initiative = gitops-finops-showcase
TIME: This quarter
```

## Tagging Compliance

### Automated Enforcement

Use AWS Config rules to detect untagged resources:

```yaml
Resources:
  RequiredTagsRule:
    Type: AWS::Config::ConfigRule
    Properties:
      ConfigRuleName: required-resource-tags
      Source:
        Owner: AWS
        SourceIdentifier: REQUIRED_TAGS
      InputParameters:
        tag1Key: environment
        tag2Key: owner
        tag3Key: cost-center
```

### Monthly Audit

Run monthly compliance reports:

```bash
# Find untagged resources
aws resourcegroupstaggingapi get-resources \
  --tag-filters Key=environment,Values= \
  --resource-type-filters eks:cluster ec2:instance

# Report on missing tags
aws config get-compliance-details-by-config-rule \
  --config-rule-name required-resource-tags
```

## FinOps Best Practices

1. **Tag at Creation**: Always include tags in Terraform code
2. **Standardize Values**: Use controlled vocabularies to ensure consistency
3. **Automate Validation**: Use policy-as-code to reject untagged resources
4. **Monitor Costs**: Review Cost Explorer reports weekly
5. **Right-size**: Use tags to identify underutilized resources
6. **Schedule Shutdown**: Act on `offhours=on` tags for savings
7. **Chargeback**: Use `cost-center` for internal billing

## Tagging Cost Impact

| Strategy | Potential Savings |
|----------|-------------------|
| Off-hours shutdown (dev) | 60-70% |
| Right-sizing based on workload tags | 20-30% |
| Cleanup of expired resources | 10-15% |
| Reserved Instances for stable workloads | 30-60% |

## Troubleshooting

| Issue | Solution |
|-------|----------|
| Tags not appearing in Cost Explorer | Activate tags in Billing console first (can take 24 hours) |
| Inconsistent tag values | Use Terraform validation and Sentinel policies |
| Manual resources untagged | Implement AWS Config rules for detection |
| Too many tag values | Standardize with allowed-values lists |

## References

- [AWS Tagging Best Practices](https://docs.aws.amazon.com/general/latest/gr/aws_tagging.html)
- [FinOps Foundation](https://www.finops.org/)
- [AWS Cost Allocation Tags](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/cost-alloc-tags.html)
