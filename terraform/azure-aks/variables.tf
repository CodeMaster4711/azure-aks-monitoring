
variable "location" {
  description = "Azure region for resources"
  default     = "westeurope" #TODO: Change to your preferred region
}

variable "cluster_name_prefix" {
  description = "Prefix for AKS cluster names"
  default     = "aks-cluster" 
}

variable "kubernetes_version" {
  description = "Kubernetes version"
  default     = "1.26.6"
}

variable "node_count" {
  description = "Anzahl der zu erstellenden Nodes"
  type        = number
  default     = 1
}

variable "resource_group_name" {
  description = "Name der Azure Resource Group"
  type        = string
  default     = "rg-jung-stillecke"
}

variable "vm_size" {
  description = "VM size for nodes"
  default     = "Standard_B2s"
}

variable "environment" {
  description = "Environment tag"
  default     = "Development"
}