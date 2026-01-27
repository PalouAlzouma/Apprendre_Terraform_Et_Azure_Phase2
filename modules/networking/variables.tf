# ================================
# MODULE NETWORKING - VARIABLES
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
  description = "Nom du Resource Group où créer les ressources réseau"
  type        = string
}

variable "vnet_address_space" {
  description = "Espace d'adressage du Virtual Network (ex: ['10.0.0.0/16'])"
  type        = list(string)
}

variable "subnet_address_prefix" {
  description = "Préfixe d'adresse du subnet (ex: '10.0.1.0/24')"
  type        = string
}

variable "allowed_ssh_ip" {
  description = "Adresse IP ou CIDR autorisé pour SSH (ex: '1.2.3.4/32' ou '0.0.0.0/0')"
  type        = string
}

variable "tags" {
  description = "Tags à appliquer aux ressources réseau"
  type        = map(string)
  default     = {}
}