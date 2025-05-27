provider "azurerm" {
  features {}
}

data "azurerm_resource_group" "aks_rg" {
  name = var.resource_group_name
}

resource "azurerm_kubernetes_cluster" "aks" {
  count               = var.node_count
  name                = "${var.cluster_name_prefix}-${count.index + 1}"
  location            = data.azurerm_resource_group.aks_rg.location
  resource_group_name = data.azurerm_resource_group.aks_rg.name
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

  network_profile {
    network_plugin     = "azure"
    load_balancer_sku  = "Standard"
    outbound_type      = "loadBalancer"
    
    load_balancer_profile {
      managed_outbound_ip_count = 0
      outbound_ip_address_ids   = [azurerm_public_ip.public_ip.id]
    }
  }

  tags = {
    Environment = var.environment
  }
}

# Static public IP for each AKS cluster
resource "azurerm_public_ip" "public_ip" {
  name                = "${var.cluster_name_prefix}-ip"
  location            = data.azurerm_resource_group.aks_rg.location
  resource_group_name = data.azurerm_resource_group.aks_rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  domain_name_label   = "${var.cluster_name_prefix}"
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


# Export der Public IP als Output
output "public_ip_address" {
  value = azurerm_public_ip.public_ip.ip_address
}

output "node_resource_group" {
  value = azurerm_kubernetes_cluster.aks[0].node_resource_group
}

output "domain_name" {
  value = azurerm_public_ip.public_ip.fqdn
}