output "aks_ids" {
  value = azurerm_kubernetes_cluster.aks[*].id
}

output "aks_kube_configs" {
  value     = [for k in azurerm_kubernetes_cluster.aks : k.kube_config_raw]
  sensitive = true
}

output "cluster_fqdn" {
  value = azurerm_kubernetes_cluster.aks.fqdn
  description = "The FQDN of the Azure Kubernetes Service managed cluster."
}

# Falls Sie eine öffentliche IP benötigen, fügen Sie diese hinzu:
output "public_ip" {
  value = azurerm_public_ip.aks_public_ip.ip_address
  description = "The public IP address of the load balancer"
}