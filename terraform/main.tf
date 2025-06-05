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
    kubectl = {
      source  = "gavinbunney/kubectl"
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

  cert_issuer_staging        = var.cert_issuer_staging
  cert_issuer_prod           = var.cert_issuer_prod
  ingress_class              = var.ingress_class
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

provider "kubectl" {
  host                   = module.azure_aks.host
  client_certificate     = base64decode(module.azure_aks.client_certificate)
  client_key             = base64decode(module.azure_aks.client_key)
  cluster_ca_certificate = base64decode(module.azure_aks.cluster_ca_certificate)
  load_config_file       = false
}

module "services" {
  source = "./services"

  domain_name = "${var.cluster_name_prefix}.${var.location}.cloudapp.azure.com"
  cert_issuer_prod = var.cert_issuer_prod
  cert_issuer_staging = var.cert_issuer_staging
}

