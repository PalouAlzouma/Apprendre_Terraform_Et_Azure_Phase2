# ================================
# VARIABLES - ENVIRONNEMENT STAGING
# ================================

variable "project" {
  description = "Nom du projet"
  type        = string
  default     = "webapp"
}

variable "environment" {
  description = "Nom de l'environnement"
  type        = string
  default     = "staging"
}

variable "location" {
  description = "Région Azure"
  type        = string
  default     = "westeurope"
}

variable "vm_size" {
  description = "Taille de la VM"
  type        = string
}

variable "admin_username" {
  description = "Nom d'utilisateur admin"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Chemin vers la clé SSH publique"
  type        = string
  default     = "~/.ssh/id_rsa.azure.pub"
}

variable "vnet_address_space" {
  description = "Espace d'adressage du VNet"
  type        = list(string)
}

variable "subnet_address_prefix" {
  description = "Préfixe d'adresse du subnet"
  type        = string
}

variable "allowed_ssh_ip" {
  description = "Adresse IP autorisée pour SSH"
  type        = string
}

variable "os_disk_size_gb" {
  description = "Taille du disque OS en GB"
  type        = number
}

variable "storage_account_replication" {
  description = "Type de réplication du Storage Account"
  type        = string
  default     = "LRS"
}

variable "tags" {
  description = "Tags à appliquer aux ressources"
  type        = map(string)
  default     = {}
}