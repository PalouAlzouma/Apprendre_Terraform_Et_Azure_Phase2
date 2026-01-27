# ================================
# MODULE STORAGE - VARIABLES
# ================================

variable "project" {
  description = "Nom du projet"
  type        = string
}

variable "environment" {
  description = "Nom de l'environnement (dev, staging, prod)"
  type        = string
}

variable "location" {
  description = "Région Azure où déployer le Storage Account"
  type        = string
}

variable "resource_group_name" {
  description = "Nom du Resource Group où créer le Storage Account"
  type        = string
}

variable "account_replication_type" {
  description = "Type de réplication du Storage Account (LRS, GRS, RAGRS, ZRS)"
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS"], var.account_replication_type)
    error_message = "Le type de réplication doit être LRS, GRS, RAGRS ou ZRS."
  }
}

variable "tags" {
  description = "Tags à appliquer au Storage Account"
  type        = map(string)
  default     = {}
}