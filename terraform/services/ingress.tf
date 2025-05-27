# Grafana Ingress Resource mit optimierter URL-Konfiguration
resource "kubernetes_ingress_v1" "grafana_ingress" {
  metadata {
    name      = "grafana-ingress"
    namespace = var.grafana_namespace
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
      "nginx.ingress.kubernetes.io/use-regex" = "true"
    }
  }

  spec {
    ingress_class_name = "nginx"
    
    rule {
      http {
        path {
          path      = "/grafana(/|$)(.*)"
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
  
  # depends_on Block entfernt
}

# DevLake Ingress Resource mit optimierter URL-Konfiguration
resource "kubernetes_ingress_v1" "devlake_ingress" {
  metadata {
    name      = "devlake-ingress"
    namespace = var.devlake_namespace
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
      "nginx.ingress.kubernetes.io/use-regex" = "true"
    }
  }

  spec {
    ingress_class_name = "nginx"
    
    rule {
      http {
        path {
          path      = "/devlake(/|$)(.*)"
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
  
  # depends_on Block entfernt
}