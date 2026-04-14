terraform {
  backend "gcs" {
    bucket = "gitops-tfstate-gitops-finops-dev"
    prefix = "environments/gcp-dev/terraform.tfstate"
  }
}
