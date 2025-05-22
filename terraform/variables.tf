variable "node_count" {
  description = "Anzahl der zu erstellenden Nodes"
  type        = number
  default     = 1  # Fallback-Wert, falls keine Variable gesetzt wird
}

variable "resource_group_name" {
  description = "Name der Azure Resource Group"
  type        = string
  default     = "devlake-rg"  # Fallback-Wert
}