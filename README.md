# Terraform Multicloud Foundation

Terraform infrastructure repository for provisioning EKS clusters across multiple environments with FinOps tagging and GitOps-ready configuration.

## Overview

This repository provides a modular, reusable Terraform configuration for deploying Amazon EKS clusters with:

- **Managed Node Groups** for simplified cluster operations
- **IRSA (IAM Roles for Service Accounts)** for fine-grained pod permissions
- **VPC with Public/Private Subnets** following AWS best practices
- **NAT Gateway** for secure outbound connectivity
- **Kubernetes 1.28+** with latest features and security patches
- **FinOps-compliant tagging** for cost allocation and governance

## Repository Structure

```
terraform-multicloud-foundation/
├── README.md                 # This file
├── versions.tf              # Terraform and provider version constraints
├── providers.tf             # AWS provider configuration
├── backend.tf               # S3 backend template
├── modules/
│   ├── aws-eks-cluster/     # EKS cluster module
│   ├── common-tags/         # Shared tagging module
│   └── vpc/                 # VPC networking module
└── environments/
    ├── aws-dev/             # Development environment
    └── kind-local/          # Local Kind cluster (reference)
```

## Quick Start

### Prerequisites

- Terraform >= 1.5.0
- AWS CLI configured with appropriate credentials
- kubectl installed

### Initial Setup

1. **Configure backend**: Edit `backend.tf` and `environments/aws-dev/backend.tf` with your S3 bucket details

2. **Initialize Terraform**:
   ```bash
   cd environments/aws-dev
   terraform init
   ```

3. **Review the plan**:
   ```bash
   terraform plan
   ```

4. **Apply the configuration**:
   ```bash
   terraform apply
   ```

## Module Documentation

- [AWS EKS Cluster Module](modules/aws-eks-cluster/README.md)
- [Common Tags Module](modules/common-tags/)
- [VPC Module](modules/vpc/)

## Environment Configuration

### Development (aws-dev)

Located in `environments/aws-dev/`, this environment provides:
- Single AZ deployment for cost optimization
- t3.medium node instances
- Public endpoint access for development convenience

See [environments/aws-dev/terraform.tfvars](environments/aws-dev/terraform.tfvars) for configurable parameters.

## Documentation

- [State Management Strategy](docs/state-strategy.md)
- [Tagging Policy](docs/tagging-policy.md)

## Outputs

After successful deployment, the following outputs are available:

- `cluster_endpoint` - EKS cluster API endpoint
- `cluster_name` - EKS cluster name
- `cluster_arn` - EKS cluster ARN
- `kubeconfig_command` - Command to update kubeconfig
- `node_security_group_id` - Security group ID for worker nodes
- `oidc_provider_arn` - OIDC provider ARN for IRSA

## Security Notes

- IRSA is enabled by default for pod-level IAM permissions
- Private subnets are used for worker nodes
- NAT Gateway provides outbound internet access without exposing nodes
- Cluster endpoint public access can be disabled for private clusters

## Cost Optimization

- Use `environments/kind-local/` for local development with Kind
- Consider graviton-based instance types for ARM workloads
- Monitor costs using the FinOps tagging policy

## Contributing

Follow the GitOps-FinOps showcase conventions and ensure all resources include proper tagging.

## License

MIT License - See LICENSE file for details
