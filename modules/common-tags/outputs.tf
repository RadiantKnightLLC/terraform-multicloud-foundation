output "common_tags" {
  description = "Map of common tags for resource tagging"
  value       = local.common_tags
}

output "all_tags" {
  description = "All tags including additional custom tags"
  value       = local.all_tags
}

output "environment" {
  description = "Normalized environment name"
  value       = var.environment
}
