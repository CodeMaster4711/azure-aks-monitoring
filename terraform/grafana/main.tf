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
    name = "grafana"
  }
}

# Deploy Grafana using Helm
resource "helm_release" "grafana" {
  name       = "grafana"
  repository = "https://grafana.github.io/helm-charts"
  chart      = "grafana"
  namespace  = kubernetes_namespace.grafana.metadata[0].name

  # Basic Grafana configuration
  set {
    name  = "adminUser"
    value = "admin"
  }

  set {
    name  = "adminPassword"
    value = "admin" # Change this in production
  }

  # local testing without load balancer
  set {
    name  = "service.type"
    value = "NodePort"
  }
  
  # Set specific nodePort for easy access
  set {
    name  = "service.nodePort"
    value = "30300"
  }

  # Volume configuration (similar to your Docker setup)
  set {
    name  = "persistence.enabled"
    value = "true"
  }
  
  set {
    name  = "persistence.size"
    value = "10Gi"
  }
}

# output the Grafana service URL
output "grafana_access" {
  value = <<-EOT
    Your Grafana installation is ready!

    Access URL:
      Docker Desktop/KinD: http://localhost:30300
      Minikube: Run 'minikube service grafana -n grafana' and click the URL
      
    Login with:
      Username: admin
      Password: admin
  EOT
}