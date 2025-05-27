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


#INGRESS CONFIG

variable "grafana_service_name" {
  description = "Name des Grafana-Services"
  type        = string
  default     = "devlake-grafana"
}

variable "grafana_service_port" {
  description = "Port des Grafana-Services"
  type        = number
  default     = 80
}

# DevLake Variablen
variable "devlake_namespace" {
  description = "Namespace des DevLake-Services"
  type        = string
  default     = "grafana"
}

variable "devlake_service_name" {
  description = "Name des DevLake-Services"
  type        = string
  default     = "devlake-lake"
}

variable "devlake_service_port" {
  description = "Port des DevLake-Services"
  type        = number
  default     = 8080
}