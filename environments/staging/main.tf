# ================================
# MAIN - ENVIRONNEMENT STAGING
# ================================

locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project     = var.project
      ManagedBy   = "Terraform"
    }
  )
}

# ================================
# RESOURCE GROUP
# ================================

resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project}-${var.environment}"
  location = var.location
  tags     = local.common_tags
}

# ================================
# MODULE NETWORKING
# ================================

module "networking" {
  source = "../../modules/networking"

  project               = var.project
  environment           = var.environment
  location              = var.location
  resource_group_name   = azurerm_resource_group.main.name
  vnet_address_space    = var.vnet_address_space
  subnet_address_prefix = var.subnet_address_prefix
  allowed_ssh_ip        = var.allowed_ssh_ip
  tags                  = local.common_tags
}

# ================================
# MODULE STORAGE
# ================================

module "storage" {
  source = "../../modules/storage"

  project                  = var.project
  environment              = var.environment
  location                 = var.location
  resource_group_name      = azurerm_resource_group.main.name
  account_replication_type = var.storage_account_replication
  tags                     = local.common_tags
}

# ================================
# MODULE COMPUTE
# ================================

module "compute" {
  source = "../../modules/compute"

  project              = var.project
  environment          = var.environment
  location             = var.location
  resource_group_name  = azurerm_resource_group.main.name
  subnet_id            = module.networking.subnet_id
  nsg_id               = module.networking.nsg_id
  vm_size              = var.vm_size
  admin_username       = var.admin_username
  ssh_public_key_path  = var.ssh_public_key_path
  os_disk_size_gb      = var.os_disk_size_gb
  storage_account_uri  = module.storage.primary_blob_endpoint
  tags                 = local.common_tags
}