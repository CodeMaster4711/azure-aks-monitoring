terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
    }
    helm = {
      source  = "hashicorp/helm"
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
  resource_group_name = var.resource_group_name
  location            = "westeurope"
  cluster_name_prefix = "devlake-aks"
  kubernetes_version  = "1.33.0"
  node_count          = var.node_count
  vm_size             = "Standard_B2s" 
  environment         = "development"
}

module "ingress_controller" {
  source = "./ingress-controller"

  static_ip                  = module.azure_aks.public_ip_address
  ingress_nginx_helm_version = "4.7.1"  
  namespace                  = "ingress-nginx"
  replica_count              = 1
  additional_values          = ""  
  
  depends_on = [module.azure_aks]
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
  domain_name = module.azure_aks.domain_name
}