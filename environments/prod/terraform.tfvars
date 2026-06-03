# ================================
# CONFIGURATION - ENVIRONNEMENT PROD
# ================================

# Informations générales
project     = "webapp"
environment = "prod"
location    = "westeurope"

# Configuration VM - Grande taille pour prod
vm_size         = "Standard_D8s_v6"  # 8 vCPUs, 32 GB RAM
admin_username  = "azureuser"
os_disk_size_gb = 100

# Clé SSH
ssh_public_key_path = "~/.ssh/id_rsa.azure.pub"

# Configuration réseau - 10.2.x.x pour prod
vnet_address_space    = ["10.2.0.0/16"]
subnet_address_prefix = "10.2.1.0/24"

# Sécurité SSH - À MODIFIER avec votre IP
# Obtenir votre IP : curl -4 ifconfig.me
allowed_ssh_ip = "0.0.0.0/0"  # À remplacer par votre IP (ex: "86.71.250.84/32")

# Storage Account - GRS pour redondance en production
storage_account_replication = "GRS"

# Tags
tags = {
  Environment = "Production"
  Project     = "WebApp"
  ManagedBy   = "Terraform"
  Owner       = "Palou"
  CostCenter  = "PROD"
}