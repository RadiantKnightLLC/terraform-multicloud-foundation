# GCP Development Environment Configuration

# GCP Configuration
project_id = "gitops-finops-dev"
region     = "us-central1"
zone       = "us-central1-a"

# Cluster Configuration
cluster_name       = "gitops-finops-gke-dev"
kubernetes_version = "1.32"
release_channel    = "REGULAR"

# VPC Configuration
subnet_cidr   = "10.0.0.0/24"
pods_cidr     = "10.4.0.0/14"
services_cidr = "10.0.32.0/20"

# Node Pool Configuration
node_count   = 2
machine_type = "e2-medium"
disk_size_gb = 50

# Tagging Configuration
environment = "dev"
owner       = "platform-team"
cost_center = "engineering"
initiative  = "gitops-finops-showcase"
offhours    = "on"
