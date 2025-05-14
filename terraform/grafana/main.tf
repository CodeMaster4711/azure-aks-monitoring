terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.20.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.9.0"
    }
  }
}

provider "kubernetes" {
  config_path    = "~/.kube/config"
}

provider "helm" {
  kubernetes {
    config_path = "~/.kube/config"
  }
}

# Create namespace for Grafana
resource "kubernetes_namespace" "grafana" {
  metadata {
    name = var.grafana_namespace
  }
}

# Deploy Grafana using Helm
resource "helm_release" "grafana" {
  name       = "prometheus-grafana"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.grafana.metadata[0].name
  values     = [templatefile("${path.module}/prometheus.values.tftpl", {
    GRAFANA_ADMIN_USER     = var.grafana_admin_user,
    GRAFANA_ADMIN_PASSWORD = var.grafana_admin_password,

  })]

}