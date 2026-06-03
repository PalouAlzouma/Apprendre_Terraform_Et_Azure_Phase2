# ================================
# CONFIGURATION - ENVIRONNEMENT STAGING
# ================================

# Informations générales
project     = "webapp"
environment = "staging"
location    = "westeurope"

# Configuration VM - Taille moyenne pour staging
vm_size         = "Standard_D4s_v6"  # 4 vCPUs, 16 GB RAM
admin_username  = "azureuser"
os_disk_size_gb = 50

# Clé SSH
ssh_public_key_path = "~/.ssh/id_rsa.azure.pub"

# Configuration réseau - 10.1.x.x pour staging
vnet_address_space    = ["10.1.0.0/16"]
subnet_address_prefix = "10.1.1.0/24"

# Sécurité SSH - À MODIFIER avec votre IP
# Obtenir votre IP : curl -4 ifconfig.me
allowed_ssh_ip = "0.0.0.0/0"  # À remplacer par votre IP (ex: "86.71.250.84/32")

# Storage Account
storage_account_replication = "LRS"

# Tags
tags = {
  Environment = "Staging"
  Project     = "WebApp"
  ManagedBy   = "Terraform"
  Owner       = "Palou"
  CostCenter  = "STAGING"
}