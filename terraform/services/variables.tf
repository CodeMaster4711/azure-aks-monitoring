variable "grafana_namespace" {
  description = "Kubernetes namespace for Grafana"
  type        = string
  default     = "grafana"
}

variable "grafana_admin_user" {
  description = "Admin username for Grafana"
  type        = string
  default     = "admin"
}

variable "grafana_admin_password" {
  description = "Admin password for Grafana"
  type        = string
  default     = "admin"
  sensitive   = true
}


