# ================================
# MODULE NETWORKING - OUTPUTS
# ================================

output "vnet_id" {
  description = "ID du Virtual Network créé"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Nom du Virtual Network créé"
  value       = azurerm_virtual_network.main.name
}

output "subnet_id" {
  description = "ID du Subnet créé (utilisé par le module compute)"
  value       = azurerm_subnet.internal.id
}

output "subnet_name" {
  description = "Nom du Subnet créé"
  value       = azurerm_subnet.internal.name
}

output "nsg_id" {
  description = "ID du Network Security Group (utilisé par le module compute)"
  value       = azurerm_network_security_group.main.id
}

output "nsg_name" {
  description = "Nom du Network Security Group"
  value       = azurerm_network_security_group.main.name
}