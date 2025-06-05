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
