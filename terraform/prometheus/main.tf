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

# Variablen definieren
variable "kubernetes_config_path" {
  description = "Pfad zur Kubernetes-Konfigurationsdatei"
  default     = "~/.kube/config"
}

variable "kubernetes_namespace" {
  description = "Kubernetes Namespace für Prometheus"
  default     = "monitoring"
}

# Provider-Konfiguration für Kubernetes
provider "kubernetes" {
  config_path = var.kubernetes_config_path
}

provider "helm" {
  kubernetes {
    config_path = var.kubernetes_config_path
  }
}

# Namespace erstellen
resource "kubernetes_namespace" "monitoring" {
  metadata {
    name = var.kubernetes_namespace
  }
}

# Prometheus mit Helm Chart installieren
resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "prometheus"
  namespace  = kubernetes_namespace.monitoring.metadata[0].name
  
  # Werte für das Chart konfigurieren
  set {
    name  = "server.persistentVolume.enabled"
    value = "true"
  }
  
  set {
    name  = "server.persistentVolume.size"
    value = "8Gi"
  }
  
  set {
    name  = "server.service.type"
    value = "ClusterIP"  # Oder LoadBalancer für externe Erreichbarkeit
  }
}

# Ausgabe der Prometheus-URL
output "prometheus_url" {
  value = "http://prometheus-server.${kubernetes_namespace.monitoring.metadata[0].name}.svc.cluster.local"
}

# Ausgabe für Zugriff über kubectl port-forward
output "prometheus_port_forward_command" {
  value = "kubectl port-forward svc/prometheus-server 9090:80 -n ${kubernetes_namespace.monitoring.metadata[0].name}"
}