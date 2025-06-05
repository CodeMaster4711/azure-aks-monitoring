variable "node_count" {
  description = "Anzahl der zu erstellenden Nodes"
  type        = number
  default     = 1  # Fallback-Wert, falls keine Variable gesetzt wird
}

variable "resource_group_name" {
  description = "Name der Azure Resource Group"
  type        = string
  default     = "devlake-rg"  # Fallback-Wert
}

variable "ingress_class" {
  description = "Name der Ingress Class"
  type        = string
  default     = "nginx"
}


variable "cert_issuer_staging" {
  type    = string
  default = "letsencrypt-staging-issuer"
}

variable "cert_issuer_prod" {
  type    = string
  default = "letsencrypt-prod-issuer"
}
