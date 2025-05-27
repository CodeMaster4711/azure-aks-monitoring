variable "ingress_nginx_helm_version" {
  description = "Die Version des NGINX Ingress Controller Helm Charts"
  type        = string
  default     = "4.7.1"  # Aktuellste Version zum Zeitpunkt der Erstellung
}

variable "namespace" {
  description = "Der Kubernetes Namespace für den Ingress Controller"
  type        = string
  default     = "ingress-nginx"
}

variable "replica_count" {
  description = "Anzahl der Replikate für den Ingress Controller"
  type        = number
  default     = 2
}

variable "additional_values" {
  description = "Zusätzliche Helm-Werte als YAML formatierter String"
  type        = string
  default     = ""
}