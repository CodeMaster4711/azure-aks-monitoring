variable "static_ip" {
  description = "Statische IP-Adresse für den Ingress Controller"
  type        = string
  default     = "" # Wird über main.tf übergeben
}

resource "helm_release" "nginx_ingress" {
  name       = "nginx-ingress"
  repository = "https://kubernetes.github.io/ingress-nginx"
  chart      = "ingress-nginx"
  version    = var.ingress_nginx_helm_version
  namespace  = var.namespace

  values = [
    yamlencode({
      controller = {
        replicaCount = var.replica_count
        service = {
          type = "LoadBalancer"
          loadBalancerIP = var.static_ip
          externalTrafficPolicy = "Local"
          annotations = {
            "service.beta.kubernetes.io/azure-load-balancer-resource-group" = "rg-jung-stillecke"
            "service.beta.kubernetes.io/azure-pip-name" = "devlake-aks-ip" 
            "service.beta.kubernetes.io/azure-dns-label-name" = "devlake-aks" 
          }
        }
      }
    }),
    var.additional_values
  ]

  depends_on = [
    kubernetes_namespace.ingress_namespace
  ]
}

resource "kubernetes_namespace" "ingress_namespace" {
  metadata {
    name = var.namespace
  }
}

