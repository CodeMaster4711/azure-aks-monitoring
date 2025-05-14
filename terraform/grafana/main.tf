terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.20"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.9"
    }
  }
}

variable "kubernetes_namespace" {
  description = "Namespace für Grafana"
  default     = "monitoring"
}

# Grafana mit Helm Chart installieren
resource "helm_release" "grafana" {
  name       = "grafana"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "grafana"
  namespace  = var.kubernetes_namespace
  
  set {
    name  = "service.type"
    value = "ClusterIP"
  }
  
  set {
    name  = "persistence.enabled"
    value = "true"
  }
  
  set {
    name  = "persistence.size"
    value = "5Gi"
  }
  
  # Default admin Passwort 
  set {
    name  = "adminPassword"
    value = "admin"
  }
}

# Ausgabe der Grafana-URL
output "grafana_url" {
  value = "http://grafana.${var.kubernetes_namespace}.svc.cluster.local"
}

# Ausgabe für Zugriff über kubectl port-forward
output "grafana_port_forward_command" {
  value = "kubectl port-forward svc/grafana 3000:80 -n ${var.kubernetes_namespace}"
}