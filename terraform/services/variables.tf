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

variable "cluster_name_prefix" {
  description = "Präfix für den Clusternamen, wird für den FQDN verwendet"
  type        = string
  default     = "devlake"
}

variable "location" {
  description = "Azure-Region für den Cluster"
  type        = string
  default     = "westeurope"
}

variable "domain_name" {
  type = string
}

variable "cert_issuer_staging" {
  type    = string
  default = "letsencrypt-staging-issuer"
}

variable "cert_issuer_prod" {
  type    = string
  default = "letsencrypt-prod-issuer"
}