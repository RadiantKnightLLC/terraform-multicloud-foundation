# Kind Local Environment

This directory is for reference only. Local Kind (Kubernetes IN Docker) clusters are **not** managed by Terraform.

## Why Kind is Not Managed by Terraform

Kind clusters are designed for local development and CI/CD testing. They:
- Run inside Docker containers on your local machine
- Have ephemeral lifecycles (created/destroyed frequently)
- Require no cloud infrastructure
- Are best managed via the `kind` CLI or simple shell scripts

## Creating a Local Kind Cluster

### Prerequisites

- Docker installed and running
- `kind` CLI installed (`brew install kind` or see https://kind.sigs.k8s.io/)
- `kubectl` installed

### Quick Start

```bash
# Create a cluster
kind create cluster --name gitops-finops-local

# Verify
kubectl cluster-info --context kind-gitops-finops-local

# Delete when done
kind delete cluster --name gitops-finops-local
```

### Advanced Configuration

Create a `kind-config.yaml` file:

```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
name: gitops-finops-local
nodes:
  - role: control-plane
    kubeadmConfigPatches:
      - |
        kind: InitConfiguration
        nodeRegistration:
          kubeletExtraArgs:
            node-labels: "ingress-ready=true"
    extraPortMappings:
      - containerPort: 80
        hostPort: 80
        protocol: TCP
      - containerPort: 443
        hostPort: 443
        protocol: TCP
  - role: worker
    labels:
      workload: general
  - role: worker
    labels:
      workload: general
```

Create with config:
```bash
kind create cluster --config kind-config.yaml
```

## Integration with GitOps

Kind clusters can be used to test GitOps workflows locally before deploying to AWS:

1. Install ArgoCD or Flux on the Kind cluster
2. Point them to your Git repository
3. Test application deployments
4. Validate before promoting to dev/prod

## Cost Benefits

Using Kind for local development:
- **$0** infrastructure cost
- No AWS data transfer charges
- No NAT Gateway costs
- No EC2 instance costs
- Fast iteration cycles

## When to Use Kind vs AWS Dev

| Use Case | Kind | AWS Dev |
|----------|------|---------|
| Local development | Yes | No |
| CI/CD testing | Yes | Limited |
| Testing AWS integrations | No | Yes |
| Testing IRSA/IAM | No | Yes |
| Load testing | Limited | Yes |
| Multi-node scenarios | Limited | Yes |
| Long-running environments | No | Yes |

## Resources

- [Kind Documentation](https://kind.sigs.k8s.io/)
- [Kind Quick Start](https://kind.sigs.k8s.io/docs/user/quick-start/)
- [Local Kubernetes Development](https://kubernetes.io/blog/2020/05/21/wsl-docker-kubernetes-on-windows-home/)
