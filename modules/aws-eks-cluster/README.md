# AWS EKS Cluster Module

Terraform module for provisioning an Amazon EKS cluster with managed node groups and IRSA support.

## Features

- **Managed Node Groups**: Simplified node lifecycle management
- **IRSA (IAM Roles for Service Accounts)**: Fine-grained IAM permissions for pods
- **Cluster Encryption**: KMS envelope encryption for secrets
- **Logging**: CloudWatch logging for control plane components
- **Security Groups**: Properly configured security groups for cluster and nodes
- **OIDC Provider**: OIDC identity provider for IRSA

## Usage

```hcl
module "eks_cluster" {
  source = "./modules/aws-eks-cluster"

  cluster_name     = "my-cluster"
  kubernetes_version = "1.28"
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.private_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids

  eks_managed_node_groups = {
    default = {
      name           = "default-node-group"
      instance_types = ["t3.medium"]
      
      scaling_config = {
        desired_size = 2
        min_size     = 1
        max_size     = 3
      }

      labels = {
        workload = "general"
      }
    }
  }

  tags = {
    environment = "dev"
    owner       = "platform-team"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| aws | ~> 5.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| cluster_name | Name of the EKS cluster | `string` | n/a | yes |
| kubernetes_version | Kubernetes version | `string` | `"1.28"` | no |
| vpc_id | VPC ID for the cluster | `string` | n/a | yes |
| subnet_ids | Subnet IDs for control plane | `list(string)` | n/a | yes |
| private_subnet_ids | Private subnet IDs for nodes | `list(string)` | n/a | yes |
| cluster_endpoint_private_access | Enable private endpoint | `bool` | `true` | no |
| cluster_endpoint_public_access | Enable public endpoint | `bool` | `true` | no |
| eks_managed_node_groups | Node group configuration | `any` | `{}` | no |
| tags | Resource tags | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_endpoint | EKS control plane endpoint |
| cluster_name | EKS cluster name |
| cluster_arn | EKS cluster ARN |
| cluster_certificate_authority_data | Base64 encoded CA certificate |
| kubeconfig_command | Command to update kubeconfig |
| node_security_group_id | Security group ID for nodes |
| oidc_provider_arn | OIDC provider ARN for IRSA |

## IRSA Usage Example

After cluster creation, create IAM roles for service accounts:

```hcl
module "cluster_autoscaler_irsa" {
  source = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"

  role_name                        = "cluster-autoscaler"
  attach_cluster_autoscaler_policy = true
  cluster_autoscaler_cluster_names = [module.eks_cluster.cluster_name]

  oidc_providers = {
    main = {
      provider_arn               = module.eks_cluster.oidc_provider_arn
      namespace_service_accounts = ["kube-system:cluster-autoscaler"]
    }
  }
}
```

## Security Considerations

1. **Private Endpoints**: Consider disabling public endpoint access in production
2. **Security Groups**: Review and customize security group rules as needed
3. **KMS Encryption**: Use customer-managed KMS keys for enhanced control
4. **Node IAM**: Follow least privilege principle for node IAM policies

## Troubleshooting

### Node groups not joining cluster
- Verify subnet tags: `kubernetes.io/cluster/<cluster-name> = shared`
- Check IAM role policies are attached
- Review security group rules

### IRSA not working
- Verify OIDC provider thumbprint is up to date
- Check service account annotation: `eks.amazonaws.com/role-arn`
- Ensure trust policy allows the service account
