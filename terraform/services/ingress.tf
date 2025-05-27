resource "kubernetes_ingress_v1" "grafana_devlake_ingress" {
  metadata {
    name      = "grafana-devlake-ingress"
    namespace = kubernetes_namespace.grafana.metadata[0].name
    annotations = {
      "kubernetes.io/ingress.class"                 = "nginx"
      "nginx.ingress.kubernetes.io/rewrite-target"  = "/$2"
      "nginx.ingress.kubernetes.io/use-regex"       = "true"
      "nginx.ingress.kubernetes.io/ssl-redirect"    = "false"
    }
  }

  spec {
    rule {
      http {
        path {
          path      = "/grafana(/|$)(.*)"
          path_type = "Prefix"
          backend {
            service {
              name = "prometheus-grafana"
              port {
                number = 80
              }
            }
          }
        }
        
        path {
          path      = "/devlake(/|$)(.*)"
          path_type = "Prefix"
          backend {
            service {
              name = "devlake-ui"
              port {
                number = 80
              }
            }
          }
        }

        # Default path for root
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "prometheus-grafana"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  depends_on = [
    helm_release.grafana,
    helm_release.devlake
  ]
}