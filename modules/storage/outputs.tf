# ================================
# MODULE STORAGE - OUTPUTS
# ================================

output "storage_account_id" {
  description = "ID du Storage Account créé"
  value       = azurerm_storage_account.main.id
}

output "storage_account_name" {
  description = "Nom du Storage Account créé"
  value       = azurerm_storage_account.main.name
}

output "primary_blob_endpoint" {
  description = "URL du endpoint blob principal (utilisé pour diagnostics VM)"
  value       = azurerm_storage_account.main.primary_blob_endpoint
}

output "primary_access_key" {
  description = "Clé d'accès principale du Storage Account (sensible)"
  value       = azurerm_storage_account.main.primary_access_key
  sensitive   = true
}