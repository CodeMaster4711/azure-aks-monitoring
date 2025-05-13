# Terraform Azure AKS Cluster

Dieses Repository enthält die Terraform-Konfiguration zur automatischen Erstellung von drei Azure Kubernetes Service (AKS) Clustern. Es ist für Entwicklungs-, Test- und Demozwecke konzipiert und kann schnell mehrere Kubernetes-Umgebungen bereitstellen.

## 🚀 Funktionen

- Automatisches Deployment von 3 AKS-Clustern
- Konfigurierbare Parameter für jeden Cluster
- Moderne Infrastruktur-as-Code-Implementierung mit Terraform
- Systemzugewiesene verwaltete Identitäten für verbesserte Sicherheit

## 📋 Voraussetzungen

Bevor du beginnst, stelle sicher, dass folgende Komponenten installiert sind:

- [Terraform](https://www.terraform.io/downloads.html) (v1.0.0 oder höher)
- [Azure CLI](https://docs.microsoft.com/de-de/cli/azure/install-azure-cli) (aktuelle Version)
- Ein aktives Azure-Abonnement

## 🔧 Installation

1. Klone dieses Repository:
   ```bash
   git clone https://github.com/username/terraform-azure-aks.git
   cd terraform-azure-aks
   ```

2. Initialisiere Terraform:
   ```bash
   terraform init
   ```

3. Passe die Variablen nach Bedarf an:
   ```bash
   # Erstelle eine terraform.tfvars Datei oder übergebe Variablen über die Kommandozeile
   cp example.tfvars terraform.tfvars
   # Bearbeite terraform.tfvars nach Bedarf
   ```

## 🏁 Verwendung

### Azure-Anmeldung

Melde dich bei deinem Azure-Konto an:

```bash
az login
# Optional: Wähle ein spezifisches Abonnement
az account set --subscription "Dein-Abonnement-Name-oder-ID"
```

### Terraform-Plan erstellen

Erstelle einen Ausführungsplan:

```bash
terraform plan -out=tfplan
```

### Infrastruktur bereitstellen

Führe den Plan aus, um die AKS-Cluster zu erstellen:

```bash
terraform apply tfplan
```

### Verbindung zu den Clustern herstellen

Nach der Bereitstellung kannst du die Anmeldeinformationen für die Kubernetes-Cluster abrufen:

```bash
# Für Cluster 1
az aks get-credentials --resource-group <resource-group-name> --name <cluster-name-prefix>-1

# Für Cluster 2
az aks get-credentials --resource-group <resource-group-name> --name <cluster-name-prefix>-2

# Für Cluster 3
az aks get-credentials --resource-group <resource-group-name> --name <cluster-name-prefix>-3
```

### Bereinigen

Um die erstellte Infrastruktur zu entfernen:

```bash
terraform destroy
```

## 📝 Konfigurationsvariablen

| Variable | Beschreibung | Standardwert |
|----------|--------------|--------------|
| `resource_group_name` | Name der Azure-Ressourcengruppe | `"aks-resource-group"` |
| `location` | Azure-Region für die Ressourcen | `"westeurope"` |
| `cluster_name_prefix` | Präfix für die Namen der AKS-Cluster | `"aks-cluster"` |
| `kubernetes_version` | Kubernetes-Version | `"1.26.6"` |
| `node_count` | Anzahl der Knoten pro Cluster | `1` |
| `vm_size` | VM-Größe für die Knoten | `"Standard_D2s_v3"` |
| `environment` | Umgebungstag | `"Development"` |

## 🔍 Lokales Testen

Für lokale Tests ohne Azure-Kosten kannst du Kind oder k3d verwenden. Siehe die mitgelieferten Skripte im `local`-Verzeichnis:

```bash
# Mit Kind
./local/create-kind-clusters.sh

# Mit k3d
./local/create-k3d-clusters.sh
```

## 📚 Zusätzliche Ressourcen

- [Terraform-Dokumentation für Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure Kubernetes Service (AKS) Dokumentation](https://docs.microsoft.com/de-de/azure/aks/)
- [Kubectl-Befehle Spickzettel](https://kubernetes.io/de/docs/reference/kubectl/cheatsheet/)

## 📄 Lizenz

Dieses Projekt ist unter der MIT-Lizenz lizenziert - siehe die LICENSE Datei für Details.

## 🙋‍♂️ Unterstützung

Bei Fragen oder Problemen eröffne bitte ein Issue im GitHub-Repository.

---

⭐️ Entwickelt mit ❤️ für DevOps und Kubernetes-Enthusiasten