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

# Die Ingress-IP wird nach dem Deployment des Ingress Controllers verfügbar
# Dies ist ein Platzhalter - die tatsächliche IP wird über kubectl abgerufen
output "ingress_ip_address" {
  value = "INGRESS_IP_PLACEHOLDER"
  description = "Diese IP wird nach dem Ingress Controller Deployment verfügbar sein"
}

output "cluster_names" {
  value = azurerm_kubernetes_cluster.aks[*].name
}

output "resource_group_name" {
  value = data.azurerm_resource_group.aks_rg.name
}