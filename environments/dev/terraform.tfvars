# ================================
# CONFIGURATION - ENVIRONNEMENT DEV
# ================================

# Informations générales
project     = "webapp"
environment = "dev"
location    = "westeurope"

# Configuration VM - Petite taille pour dev
vm_size         = "Standard_D2s_v6" # 2 vCPUs, 8 GB RAM
admin_username  = "azureuser"
os_disk_size_gb = 30

# Clé SSH
ssh_public_key_path = "~/.ssh/id_rsa_azure.pub"

# Configuration réseau - 10.0.x.x pour dev
vnet_address_space    = ["10.0.0.0/16"]
subnet_address_prefix = "10.0.1.0/24"

# Sécurité SSH - À MODIFIER avec votre IP
# Obtenir votre IP : curl -4 ifconfig.me
allowed_ssh_ip = "0.0.0.0/0" # À remplacer par votre IP (ex: "86.71.250.84/32")

# Storage Account
storage_account_replication = "LRS"

# Tags
tags = {
  Environment = "Development"
  Project     = "WebApp"
  ManagedBy   = "Terraform"
  Owner       = "Palou"
  CostCenter  = "DEV"
}