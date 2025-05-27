data "kubernetes_service" "ingress_nginx" {
  metadata {
    name      = "nginx-ingress-ingress-nginx-controller"
    namespace = kubernetes_namespace.ingress_namespace.metadata[0].name
  }

  depends_on = [
    helm_release.nginx_ingress
  ]
}

output "ingress_namespace" {
  description = "Der Namespace, in dem der Ingress Controller bereitgestellt wird"
  value       = kubernetes_namespace.ingress_namespace.metadata[0].name
}

output "ingress_class_name" {
  description = "Der Name der Ingress-Klasse"
  value       = "nginx"
}

output "load_balancer_ip" {
  description = "Die externe IP-Adresse des Load Balancers (wenn zugewiesen)"
  value       = length(data.kubernetes_service.ingress_nginx.status.0.load_balancer.0.ingress) > 0 ? data.kubernetes_service.ingress_nginx.status.0.load_balancer.0.ingress.0.ip : ""
}