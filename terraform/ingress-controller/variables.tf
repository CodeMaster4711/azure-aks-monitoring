variable "ingress_nginx_helm_version" {
  description = "Helm chart version für NGINX Ingress Controller"
  type        = string
  default     = "4.7.1"
}

variable "namespace" {
  description = "Namespace für den Ingress Controller"
  type        = string
  default     = "ingress-nginx"
}

variable "replica_count" {
  description = "Anzahl der Ingress Controller Replicas"
  type        = number
  default     = 1
}

variable "additional_values" {
  description = "Zusätzliche Helm Values"
  type        = string
  default     = ""
}

# Grafana Variablen
variable "grafana_namespace" {
  description = "Namespace des Grafana-Services"
  type        = string
  default     = "grafana"  # Anpassen an deinen tatsächlichen Namespace
}

variable "grafana_service_name" {
  description = "Name des Grafana-Services"
  type        = string
  default     = "grafana"  # Anpassen an deinen tatsächlichen Service-Namen
}

variable "grafana_service_port" {
  description = "Port des Grafana-Services"
  type        = number
  default     = 80  # Anpassen an deinen tatsächlichen Service-Port
}

# DevLake Variablen
variable "devlake_namespace" {
  description = "Namespace des DevLake-Services"
  type        = string
  default     = "devlake"  # Anpassen an deinen tatsächlichen Namespace
}

variable "devlake_service_name" {
  description = "Name des DevLake-Services"
  type        = string
  default     = "devlake"  # Anpassen an deinen tatsächlichen Service-Namen
}

variable "devlake_service_port" {
  description = "Port des DevLake-Services"
  type        = number
  default     = 80  # Anpassen an deinen tatsächlichen Service-Port
}