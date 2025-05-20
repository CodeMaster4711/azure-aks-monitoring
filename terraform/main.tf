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
  resource_group_name = "rg-jung-stillecke"
  location            = "westeurope"
  cluster_name_prefix = "devlake-aks"
  kubernetes_version  = "1.33.0"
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

module "services" {
  source = "./services"
  # Stell sicher, dass das AKS-Modul zuerst ausgeführt wird
  depends_on = [module.azure_aks]
}