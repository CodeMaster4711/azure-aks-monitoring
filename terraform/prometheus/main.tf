terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}



resource "docker_image" "prometheus" {
  name         = "prom/prometheus:latest"
  keep_locally = true
}

# Prometheus Container erstellen
resource "docker_container" "prometheus" {
  name  = "prometheus"
  image = docker_image.prometheus.image_id
  
  # Port-Mapping: Prometheus läuft standardmäßig auf Port 9090
  ports {
    internal = 9090
    external = 9090
  }
  
  # Volume für persistente Datenspeicherung
  volumes {
    container_path = "/prometheus"
    host_path      = "${path.cwd}/prometheus-data"
    read_only      = false
  }
  
  # Volume für die Konfigurationsdatei
  volumes {
    container_path = "/etc/prometheus/prometheus.yml"
    host_path      = "${path.cwd}/prometheus.yml"
    read_only      = true
  }
  
  # Neustart-Richtlinie
  restart = "always"
}

# Ausgabe der Prometheus-URL
output "prometheus_url" {
  value = "http://localhost:9090"
}