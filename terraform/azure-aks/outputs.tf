output "aks_ids" {
  value = azurerm_kubernetes_cluster.aks[*].id
}

output "aks_kube_configs" {
  value     = [for k in azurerm_kubernetes_cluster.aks : k.kube_config_raw]
  sensitive = true
}

output "public_ip_fqdns" {
  value = [for ip in azurerm_public_ip.public_ip : "${ip.domain_name_label}.${data.azurerm_resource_group.aks_rg.location}.cloudapp.azure.com"]
}