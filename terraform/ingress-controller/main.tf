terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.20.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.9.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5.1"
    }
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "~> 1.0"
    }
  }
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
        
        # Neue Konfiguration für IngressClass
        ingressClassResource = {
          name = var.ingress_class
          enabled = true
          default = true
          controllerValue = "k8s.io/ingress-nginx"
          parameters = {}
        }
        
        ingressClass = var.ingress_class
        watchIngressWithoutClass = false
        
        service = {
          type = "LoadBalancer"
          externalTrafficPolicy = "Local"
          annotations = {
            "service.beta.kubernetes.io/azure-dns-label-name" = var.dns_prefix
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


resource "kubernetes_namespace" "cert_ns" {
  metadata {
    name = var.cert_ns
  } 
}

resource "helm_release" "cert_manager" {
  name       = "cert-manager"
  repository = "https://charts.jetstack.io"
  chart      = "cert-manager"
  version    = "1.17.0"
  namespace  = var.cert_ns

  values = [
    yamlencode({
      crds = {
        enabled = true
      }
    }),
  ]

  depends_on = [kubernetes_namespace.cert_ns]
}

resource "kubectl_manifest" "cert_issuer" {
  for_each = tomap({
    staging = "https://acme-staging-v02.api.letsencrypt.org/directory"
    prod    = "https://acme-v02.api.letsencrypt.org/directory"
  })

  yaml_body = <<YAML
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata:
  name: ${each.key == "prod" ? var.cert_issuer_prod : var.cert_issuer_staging}
spec:
  acme:
    server: ${each.value}
    privateKeySecretRef:
      name: letsencrypt-${each.key}-issuer-account-key
    solvers:
      - http01:
          ingress:
            ingressClassName: ${var.ingress_class}
  YAML

  depends_on = [helm_release.cert_manager]
}