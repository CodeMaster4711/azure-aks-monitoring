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
    name  = "controller.service.annotations.service\\.beta\\.kubernetes\\.io/azure-load-balancer-health-probe-request-path"
    value = "/healthz"
  }

  set {
    name  = "controller.service.externalTrafficPolicy"
    value = "Local"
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

# Grafana Ingress Resource
resource "kubernetes_ingress_v1" "grafana_ingress" {
  metadata {
    name      = "grafana-ingress"
    namespace = var.grafana_namespace
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/"
    }
  }

  spec {
    ingress_class_name = "nginx"
    
    rule {
      http {
        path {
          path      = "/grafana"
          path_type = "Prefix"
          
          backend {
            service {
              name = var.grafana_service_name
              port {
                number = var.grafana_service_port
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.nginx_ingress
  ]
}

# DevLake Ingress Resource
resource "kubernetes_ingress_v1" "devlake_ingress" {
  metadata {
    name      = "devlake-ingress"
    namespace = var.devlake_namespace
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/"
    }
  }

  spec {
    ingress_class_name = "nginx"
    
    rule {
      http {
        path {
          path      = "/devlake"
          path_type = "Prefix"
          
          backend {
            service {
              name = var.devlake_service_name
              port {
                number = var.devlake_service_port
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.nginx_ingress
  ]
}