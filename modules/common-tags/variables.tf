variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string

  validation {
    condition     = contains(["dev", "development", "staging", "prod", "production"], var.environment)
    error_message = "Environment must be one of: dev, development, staging, prod, production."
  }
}

variable "owner" {
  description = "Team or individual responsible for these resources"
  type        = string
}

variable "cost_center" {
  description = "Cost center for billing allocation"
  type        = string
}

variable "initiative" {
  description = "Project or initiative name"
  type        = string
  default     = "gitops-finops-showcase"
}

variable "offhours" {
  description = "Whether resources can be stopped during off-hours (on/off)"
  type        = string
  default     = "on"

  validation {
    condition     = contains(["on", "off"], var.offhours)
    error_message = "Offhours must be either 'on' or 'off'."
  }
}

variable "additional_tags" {
  description = "Additional tags to merge with common tags"
  type        = map(string)
  default     = {}
}
