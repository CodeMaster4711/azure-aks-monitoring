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

  set {
    name  = "controller.replicaCount"
    value = var.replica_count
  }

  set {
    name  = "controller.service.externalTrafficPolicy"
    value = "Local"
  }
  
  set {
    name  = "controller.service.loadBalancerIP"
    value = var.static_ip
  }


  values = [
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

