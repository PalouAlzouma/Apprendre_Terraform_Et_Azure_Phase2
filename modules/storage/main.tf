# ================================
# MODULE STORAGE - MAIN
# ================================
# Ce module crée le Storage Account utilisé pour :
# - Diagnostics de boot de la VM
# - Stockage de fichiers (optionnel)

# ================================
# GÉNÉRATION SUFFIXE ALÉATOIRE
# ================================
# Les noms de Storage Account doivent être globalement uniques dans Azure
# Le suffixe aléatoire garantit l'unicité

resource "random_string" "storage_suffix" {
  length  = 6
  special = false
  upper   = false
}

# ================================
# STORAGE ACCOUNT
# ================================

resource "azurerm_storage_account" "main" {
  name                     = "st${var.project}${var.environment}${random_string.storage_suffix.result}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = var.account_replication_type
  tags                     = var.tags

  # Sécurité
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
}