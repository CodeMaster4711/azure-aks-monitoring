provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "aks_rg" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_kubernetes_cluster" "aks" {
  count               = 1
  name                = "${var.cluster_name_prefix}-${count.index + 1}"
  location            = azurerm_resource_group.aks_rg.location
  resource_group_name = azurerm_resource_group.aks_rg.name
  dns_prefix          = "${var.cluster_name_prefix}-${count.index + 1}"
  kubernetes_version  = var.kubernetes_version

  default_node_pool {
    name       = "default"
    node_count = var.node_count
    vm_size    = var.vm_size
  }

  identity {
    type = "SystemAssigned"
  }

  tags = {
    Environment = var.environment
  }
}

# Lokale Datei mit kubeconfig für jeden Cluster
resource "local_file" "kubeconfig" {
  count    = length(azurerm_kubernetes_cluster.aks)
  content  = azurerm_kubernetes_cluster.aks[count.index].kube_config_raw
  filename = "${path.module}/kubeconfig-${count.index + 1}.yaml"
}

# Outputs, die in der Hauptdatei verwendet werden
output "host" {
  value     = azurerm_kubernetes_cluster.aks[0].kube_config.0.host
  sensitive = true
}

output "client_certificate" {
  value     = azurerm_kubernetes_cluster.aks[0].kube_config.0.client_certificate
  sensitive = true
}

output "client_key" {
  value     = azurerm_kubernetes_cluster.aks[0].kube_config.0.client_key
  sensitive = true
}

output "cluster_ca_certificate" {
  value     = azurerm_kubernetes_cluster.aks[0].kube_config.0.cluster_ca_certificate
  sensitive = true
}

output "kube_config_path" {
  value = local_file.kubeconfig[0].filename
}

output "cluster_ids" {
  value = [for cluster in azurerm_kubernetes_cluster.aks : cluster.id]
}

output "kube_configs" {
  value     = [for cluster in azurerm_kubernetes_cluster.aks : cluster.kube_config_raw]
  sensitive = true
}