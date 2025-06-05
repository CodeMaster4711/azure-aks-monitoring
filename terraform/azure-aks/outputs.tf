output "aks_ids" {
  value = azurerm_kubernetes_cluster.aks[*].id
}

output "aks_kube_configs" {
  value     = [for k in azurerm_kubernetes_cluster.aks : k.kube_config_raw]
  sensitive = true
}

output "cluster_fqdn" {
  value = azurerm_kubernetes_cluster.aks[0].fqdn
  description = "The FQDN of the Azure Kubernetes Service managed cluster."
}

# Entferne den nicht deklarierten public_ip Output
output "host" {
  value = azurerm_kubernetes_cluster.aks[0].kube_config.0.host
}

output "client_certificate" {
  value = azurerm_kubernetes_cluster.aks[0].kube_config.0.client_certificate
}

output "client_key" {
  value = azurerm_kubernetes_cluster.aks[0].kube_config.0.client_key
}

output "cluster_ca_certificate" {
  value = azurerm_kubernetes_cluster.aks[0].kube_config.0.cluster_ca_certificate
}