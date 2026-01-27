# ================================
# OUTPUTS - ENVIRONNEMENT STAGING
# ================================

# Resource Group
output "resource_group_name" {
  description = "Nom du Resource Group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_location" {
  description = "Localisation du Resource Group"
  value       = azurerm_resource_group.main.location
}

# Networking
output "vnet_name" {
  description = "Nom du Virtual Network"
  value       = module.networking.vnet_name
}

output "vnet_id" {
  description = "ID du Virtual Network"
  value       = module.networking.vnet_id
}

output "subnet_id" {
  description = "ID du Subnet"
  value       = module.networking.subnet_id
}

output "nsg_id" {
  description = "ID du Network Security Group"
  value       = module.networking.nsg_id
}

# Compute
output "vm_name" {
  description = "Nom de la VM"
  value       = module.compute.vm_name
}

output "vm_id" {
  description = "ID de la VM"
  value       = module.compute.vm_id
}

output "public_ip_address" {
  description = "Adresse IP publique de la VM"
  value       = module.compute.public_ip_address
}

output "private_ip_address" {
  description = "Adresse IP privée de la VM"
  value       = module.compute.private_ip_address
}

# Storage
output "storage_account_name" {
  description = "Nom du Storage Account"
  value       = module.storage.storage_account_name
}

output "storage_account_id" {
  description = "ID du Storage Account"
  value       = module.storage.storage_account_id
}

# Commande SSH
output "ssh_connection_command" {
  description = "Commande pour se connecter à la VM"
  value       = "ssh ${var.admin_username}@${module.compute.public_ip_address}"
}