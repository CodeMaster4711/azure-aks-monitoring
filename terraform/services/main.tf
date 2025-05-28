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
  # Den FQDN der ersten IP-Adresse aus dem Modul erhalten
  domain_name = var.domain_name
  # Template-Dateien mit Werten füllen
  prometheus_values = templatefile("${path.module}/prometheus.values.tftpl", {
    domain_name = local.domain_name,
    GRAFANA_ADMIN_USER = var.grafana_admin_user,
    GRAFANA_ADMIN_PASSWORD = var.grafana_admin_password
    # Weitere benötigte Variablen
  })
  
  devlake_values = templatefile("${path.module}/devlake.values.tftpl", {
    domain_name = var.domain_name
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

resource "kubernetes_ingress_v1" "grafana_ingress" {
  metadata {
    name      = "grafana-ingress"
    namespace = kubernetes_namespace.grafana.metadata[0].name
    annotations = {
      "kubernetes.io/ingress.class": "nginx",
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
      # Falls Grafana unter einem Subpfad läuft und absolute Pfade in Antworten verwendet,
      # könnte eine Konfiguration in Grafana selbst (z.B. root_url) oder weitere
      # Nginx-Annotationen nötig sein.
    }
  }
  spec {
    rules {
      host = var.domain_name
      http {
        paths {
          path      = "/grafana(/|$)(.*)"
          path_type = "Prefix"
          backend {
            service {
              name = "prometheus-grafana" # Service-Name von kube-prometheus-stack für Grafana
              port {
                number = 80 # Service-Port von Grafana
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
    namespace = kubernetes_namespace.grafana.metadata[0].name # Annahme: DevLake läuft im selben Namespace
    annotations = {
      "kubernetes.io/ingress.class": "nginx",
      "nginx.ingress.kubernetes.io/rewrite-target" = "/$2"
      # Ähnlich wie bei Grafana könnten hier weitere Annotationen oder
      # eine Konfiguration in DevLake (falls es einen 'base path' oder 'root_url' unterstützt)
      # notwendig sein, wenn es nicht für den Betrieb unter einem Subpfad ausgelegt ist.
    }
  }
  spec {
    rules {
      host = var.domain_name
      http {
        paths {
          path      = "/devlake(/|$)(.*)"
          path_type = "Prefix"
          backend {
            service {
              name = "devlake-ui" # ANNAHME: Service-Name für DevLake UI. Bitte prüfen!
                                # Mögliche Namen: devlake, devlake-devlake, devlake-app etc.
              port {
                number = 80 # ANNAHME: Service-Port für DevLake UI. Bitte prüfen!
                            # Übliche Ports sind 80, 3000, 4000, 8080.
              }
            }
          }
        }
      }
    }
  }
  depends_on = [helm_release.devlake]
}