output "network_id" {
  description = "ID of the created VPC network"
  value       = google_compute_network.main.id
}

output "network_name" {
  description = "Name of the created VPC network"
  value       = google_compute_network.main.name
}

output "subnet_id" {
  description = "ID of the created subnetwork"
  value       = google_compute_subnetwork.main.id
}

output "subnet_name" {
  description = "Name of the created subnetwork"
  value       = google_compute_subnetwork.main.name
}

output "subnet_cidr" {
  description = "Primary CIDR block of the subnetwork"
  value       = google_compute_subnetwork.main.ip_cidr_range
}

output "pods_range_name" {
  description = "Name of the secondary IP range for pods"
  value       = google_compute_subnetwork.main.secondary_ip_range[0].range_name
}

output "services_range_name" {
  description = "Name of the secondary IP range for services"
  value       = google_compute_subnetwork.main.secondary_ip_range[1].range_name
}
