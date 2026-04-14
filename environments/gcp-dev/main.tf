# GCP Development Environment GKE Cluster

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}

# Common Tags Module (used as labels for GCP)
module "common_tags" {
  source = "../../modules/common-tags"

  environment   = var.environment
  owner         = var.owner
  cost_center   = var.cost_center
  initiative    = var.initiative
  offhours      = var.offhours
}

# GCP VPC Module
module "gcp_vpc" {
  source = "../../modules/gcp-vpc"

  name       = var.cluster_name
  region     = var.region
  subnet_cidr = var.subnet_cidr
  pods_cidr   = var.pods_cidr
  services_cidr = var.services_cidr
  enable_nat_gateway = true
}

# GKE Cluster Module
module "gcp_gke_cluster" {
  source = "../../modules/gcp-gke-cluster"

  cluster_name            = var.cluster_name
  project_id              = var.project_id
  zone                    = var.zone
  kubernetes_version      = var.kubernetes_version
  release_channel         = var.release_channel
  network_name            = module.gcp_vpc.network_name
  subnetwork_name         = module.gcp_vpc.subnet_name
  pods_range_name         = module.gcp_vpc.pods_range_name
  services_range_name     = module.gcp_vpc.services_range_name
  node_count              = var.node_count
  machine_type            = var.machine_type
  disk_size_gb            = var.disk_size_gb
  labels                  = module.common_tags.all_tags
}
