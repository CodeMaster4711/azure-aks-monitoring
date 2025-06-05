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
  }
}



resource "random_password" "devlake_encryption_key" {
  length  = 128
  special = false
  upper   = true
  lower   = false
  numeric = false
}

# Create namespace for Grafana
resource "kubernetes_namespace" "grafana" {
  metadata {
    name = var.grafana_namespace
  }
}

module "dashboards" {
  for_each = toset([
    "ComponentAndFileLevelMetrics",
    "ContributorExperience",
    "DemoAverageRequirementLeadTimeByAssignee",
    "DemoCommitCountByAuthor",
    "DemoDetailedBugInfo",
    "DemoHomepage",
    "DemoHowFastDoWeRespondToCustomerRequirements",
    "DemoIsThisMonthMoreProductiveThanLast",
    "DemoWasOurQualityImprovedOrNot",
    "DORA",
    "DORAByTeam",
    "DORADebug",
    "DORADetails-ChangeFailureRate",
    "DORADetails-DeploymentFrequency",
    "DORADetails-FailedDeploymentRecoveryTime",
    "DORADetails-LeadTimeforChanges",
    "DORADetails-TimetoRestoreService",
    "EngineeringOverview",
    "EngineeringThroughputAndCycleTime",
    "EngineeringThroughputAndCycleTimeTeamView",
    "GitHub",
    "GithubReleaseQualityAndContributionAnalysis",
    "Homepage",
    "Opsgenie",
    "PagerDuty",
    "Teambition",
    "WeeklyBugRetro",
    "WeeklyCommunityRetro",
    "WorkLogs"
  ])

  source = "./modules/grafana-dashboards"

  name      = each.key
  namespace = kubernetes_namespace.grafana.metadata[0].name

}

locals {
  # Verwende die übergebene Domain oder eine Standard-IP
  domain_name = var.domain_name
  
  prometheus_values = templatefile("${path.module}/prometheus.values.tftpl", {
    domain_name = local.domain_name,
    GRAFANA_ADMIN_USER = var.grafana_admin_user,
    GRAFANA_ADMIN_PASSWORD = var.grafana_admin_password
  })
  
  devlake_values = templatefile("${path.module}/devlake.values.tftpl", {
    domain_name = var.domain_name
    MYSQL_PASSWORD = random_password.devlake_encryption_key.result
  })
}


# Deploy Grafana using Helm
resource "helm_release" "grafana" {
  name       = "prometheus-grafana"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  namespace  = kubernetes_namespace.grafana.metadata[0].name
  values = [local.prometheus_values]
}



resource "helm_release" "devlake" {
  name       = "devlake"
  repository = "https://apache.github.io/incubator-devlake-helm-chart"
  chart      = "devlake"
  namespace  = kubernetes_namespace.grafana.metadata[0].name
  
  # Use set instead of values file for critical configuration
  set {
    name  = "lake.encryptionSecret.secret"
    value = random_password.devlake_encryption_key.result
  }
  
  # Then use values file for non-critical settings
  values     = [templatefile("${path.module}/devlake.values.tftpl", {
    domain_name = var.domain_name
    MYSQL_PASSWORD = random_password.devlake_encryption_key.result
  })]
}


# Ingress-Konfiguration ohne spezifische IP - AKS LoadBalancer übernimmt das
resource "kubernetes_ingress_v1" "grafana_ingress" {
  metadata {
    name      = "grafana-ingress"
    namespace = kubernetes_namespace.grafana.metadata[0].name
    annotations = {
      "kubernetes.io/ingress.class": "nginx",
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
    }
  }
  spec {
    rule {
      # Wenn domain_name eine IP ist, kann host weggelassen werden
      # host = var.domain_name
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
      }
    }
  }
  depends_on = [helm_release.grafana]
}

resource "kubernetes_ingress_v1" "devlake_ingress" {
  metadata {
    name      = "devlake-ingress"
    namespace = kubernetes_namespace.grafana.metadata[0].name
    annotations = {
      "kubernetes.io/ingress.class": "nginx",
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
    }
  }
  spec {
    rule {
      # host = var.domain_name
      http {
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
      }
    }
  }
  depends_on = [helm_release.devlake]
}