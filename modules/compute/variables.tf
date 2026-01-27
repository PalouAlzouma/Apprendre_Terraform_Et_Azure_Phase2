# ================================
# MODULE COMPUTE - VARIABLES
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
  description = "Région Azure où déployer les ressources"
  type        = string
}

variable "resource_group_name" {
  description = "Nom du Resource Group où créer les ressources compute"
  type        = string
}

variable "subnet_id" {
  description = "ID du subnet où connecter la VM (provient du module networking)"
  type        = string
}

variable "nsg_id" {
  description = "ID du Network Security Group à associer (provient du module networking)"
  type        = string
}

variable "vm_size" {
  description = "Taille de la VM Azure (ex: Standard_D2s_v6, Standard_D4s_v6, Standard_D8s_v6)"
  type        = string
}

variable "admin_username" {
  description = "Nom d'utilisateur administrateur pour la VM"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Chemin vers la clé SSH publique (ex: ~/.ssh/id_rsa.pub)"
  type        = string
}

variable "os_disk_size_gb" {
  description = "Taille du disque OS en GB"
  type        = number
}

variable "storage_account_uri" {
  description = "URI du Storage Account pour les diagnostics de boot (provient du module storage)"
  type        = string
}

variable "tags" {
  description = "Tags à appliquer aux ressources compute"
  type        = map(string)
  default     = {}
}