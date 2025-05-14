terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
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

provider "azurerm" {
  features {}
}

# Azure AKS Cluster-Modul
module "azure_aks" {
  source = "./azure-aks"
  
  # Parameter können hier definiert oder durch Variablen übergeben werden
  resource_group_name = "devlake-metrics-rg"
  location            = "westeurope"
  cluster_name_prefix = "devlake-aks"
  kubernetes_version  = "1.26.0"
  node_count          = 1
  vm_size             = "Standard_D2_v2"
  environment         = "development"
}

# Kubernetes Provider konfigurieren
provider "kubernetes" {
  host                   = module.azure_aks.host
  client_certificate     = base64decode(module.azure_aks.client_certificate)
  client_key             = base64decode(module.azure_aks.client_key)
  cluster_ca_certificate = base64decode(module.azure_aks.cluster_ca_certificate)
}

# Helm Provider konfigurieren
provider "helm" {
  kubernetes {
    host                   = module.azure_aks.host
    client_certificate     = base64decode(module.azure_aks.client_certificate)
    client_key             = base64decode(module.azure_aks.client_key)
    cluster_ca_certificate = base64decode(module.azure_aks.cluster_ca_certificate)
  }
}

# Prometheus-Modul für Kubernetes-Deployment
module "prometheus" {
  source = "./prometheus"
  
  # Das AKS-Modul muss diese Outputs bereitstellen
  kubernetes_config_path = module.azure_aks.kube_config_path
  kubernetes_namespace   = "monitoring"
}

module "grafana" {
  source = "./grafana"
  
  kubernetes_namespace = "monitoring"
}

# Outputs zusammenfassen
output "prometheus_url" {
  description = "URL für den Prometheus-Server"
  value       = module.prometheus.prometheus_url
}

output "prometheus_port_forward" {
  description = "Befehl zum Port-Forwarding für Prometheus"
  value       = module.prometheus.prometheus_port_forward_command
}

output "grafana_url" {
  description = "URL für den Grafana-Server"
  value       = module.grafana.grafana_url
}

output "grafana_port_forward" {
  description = "Befehl zum Port-Forwarding für Grafana"
  value       = module.grafana.grafana_port_forward_command
}

output "aks_cluster_ids" {
  description = "IDs der bereitgestellten AKS-Cluster"
  value       = module.azure_aks.cluster_ids
}

output "aks_kube_configs" {
  description = "Kubeconfig für den Zugriff auf die AKS-Cluster"
  value       = module.azure_aks.kube_configs
  sensitive   = true
}