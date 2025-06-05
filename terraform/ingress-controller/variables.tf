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
  default     = "grafana"  # Korrekt, beide Dienste befinden sich im selben Namespace
}

variable "grafana_service_name" {
  description = "Name des Grafana-Services"
  type        = string
  default     = "devlake-grafana"  # Korrigiert nach tatsächlichem Service-Namen
}

variable "grafana_service_port" {
  description = "Port des Grafana-Services"
  type        = number
  default     = 80  # Korrekt laut Service-Konfiguration
}

# DevLake Variablen
variable "devlake_namespace" {
  description = "Namespace des DevLake-Services"
  type        = string
  default     = "grafana"  # Korrigiert - beide Services sind im grafana Namespace
}

variable "devlake_service_name" {
  description = "Name des DevLake-Services"
  type        = string
  default     = "devlake-lake"  # Korrigiert nach tatsächlichem Service-Namen
}

variable "devlake_service_port" {
  description = "Port des DevLake-Services"
  type        = number
  default     = 8080  # Korrigiert nach tatsächlichem Service-Port
}

variable "dns_prefix" {
  description = "DNS Prefix für den Ingress Controller"
  type        = string
  default     = "devlake-aks" # Kann über main.tf überschrieben werden
}

variable "ingress_class" {
  description = "Name der Ingress Class"
  type        = string
  default     = "nginx"
}

variable "cert_ns" {
  type    = string
  default = "cert-manager"
}

variable "cert_issuer_staging" {
  type    = string
  default = "letsencrypt-staging-issuer"
}

variable "cert_issuer_prod" {
  type    = string
  default = "letsencrypt-prod-issuer"
}
