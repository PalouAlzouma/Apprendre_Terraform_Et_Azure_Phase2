# Structure et Organisation des Modules

## Architecture Globale

Dans la Phase 2, notre projet est organisé en deux grandes parties :

1. **modules/** : Le code réutilisable (les "fonctions")
2. **environments/** : Les configurations spécifiques (les "appels de fonctions")

Cette séparation permet de garder le code DRY (Don't Repeat Yourself) : le code métier est dans les modules, les configurations sont dans les environnements.

## Structure Complète du Projet

```
phase2-modularisation/
│
├── modules/                      # Code réutilisable
│   ├── networking/
│   │   ├── main.tf              # Ressources réseau
│   │   ├── variables.tf         # Paramètres du module
│   │   └── outputs.tf           # Valeurs exportées
│   │
│   ├── compute/
│   │   ├── main.tf              # Ressources VM
│   │   ├── variables.tf         # Paramètres du module
│   │   └── outputs.tf           # Valeurs exportées
│   │
│   └── storage/
│       ├── main.tf              # Ressources storage
│       ├── variables.tf         # Paramètres du module
│       └── outputs.tf           # Valeurs exportées
│
└── environments/                 # Configurations par environnement
    ├── dev/
    │   ├── main.tf              # Appelle les modules
    │   ├── variables.tf         # Variables d'env
    │   ├── terraform.tfvars     # Valeurs spécifiques à dev
    │   ├── outputs.tf           # Outputs consolidés
    │   └── providers.tf         # Config provider Azure
    │
    ├── staging/
    │   └── ... (même structure)
    │
    └── prod/
        └── ... (même structure)
```

## Détail du Module Networking

Le module networking est responsable de toute la partie réseau de l'infrastructure.

### Fichier main.tf

```hcl
# modules/networking/main.tf

# Virtual Network
resource "azurerm_virtual_network" "main" {
  name                = "vnet-${var.project}-${var.environment}"
  address_space       = var.vnet_address_space
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# Subnet
resource "azurerm_subnet" "internal" {
  name                 = "subnet-${var.project}-${var.environment}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [var.subnet_address_prefix]
}

# Network Security Group
resource "azurerm_network_security_group" "main" {
  name                = "nsg-${var.project}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "AllowSSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.allowed_ssh_ip
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTP"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowHTTPS"
    priority                   = 300
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
```

### Fichier variables.tf

```hcl
# modules/networking/variables.tf

variable "project" {
  description = "Nom du projet"
  type        = string
}

variable "environment" {
  description = "Nom de l'environnement"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "resource_group_name" {
  description = "Nom du Resource Group"
  type        = string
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

variable "tags" {
  description = "Tags à appliquer aux ressources"
  type        = map(string)
  default     = {}
}
```

### Fichier outputs.tf

```hcl
# modules/networking/outputs.tf

output "vnet_id" {
  description = "ID du Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "Nom du Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "subnet_id" {
  description = "ID du Subnet"
  value       = azurerm_subnet.internal.id
}

output "nsg_id" {
  description = "ID du Network Security Group"
  value       = azurerm_network_security_group.main.id
}
```

## Détail du Module Compute

Le module compute crée la machine virtuelle et tous ses composants associés.

### Fichier main.tf

```hcl
# modules/compute/main.tf

# Public IP
resource "azurerm_public_ip" "main" {
  name                = "pip-${var.project}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# Network Interface
resource "azurerm_network_interface" "main" {
  name                = "nic-${var.project}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.main.id
  }
}

# Association NSG avec NIC
resource "azurerm_network_interface_security_group_association" "main" {
  network_interface_id      = azurerm_network_interface.main.id
  network_security_group_id = var.nsg_id
}

# Virtual Machine
resource "azurerm_linux_virtual_machine" "main" {
  name                            = "vm-${var.project}-${var.environment}"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  tags                            = var.tags

  network_interface_ids = [
    azurerm_network_interface.main.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = file(var.ssh_public_key_path)
  }

  os_disk {
    name                 = "osdisk-${var.project}-${var.environment}"
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  boot_diagnostics {
    storage_account_uri = var.storage_account_uri
  }
}
```

### Fichier variables.tf

```hcl
# modules/compute/variables.tf

variable "project" {
  description = "Nom du projet"
  type        = string
}

variable "environment" {
  description = "Nom de l'environnement"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "resource_group_name" {
  description = "Nom du Resource Group"
  type        = string
}

variable "subnet_id" {
  description = "ID du subnet où connecter la VM"
  type        = string
}

variable "nsg_id" {
  description = "ID du Network Security Group"
  type        = string
}

variable "vm_size" {
  description = "Taille de la VM"
  type        = string
}

variable "admin_username" {
  description = "Nom d'utilisateur admin"
  type        = string
}

variable "ssh_public_key_path" {
  description = "Chemin vers la clé SSH publique"
  type        = string
}

variable "os_disk_size_gb" {
  description = "Taille du disque OS en GB"
  type        = number
}

variable "storage_account_uri" {
  description = "URI du Storage Account pour diagnostics"
  type        = string
}

variable "tags" {
  description = "Tags à appliquer aux ressources"
  type        = map(string)
  default     = {}
}
```

### Fichier outputs.tf

```hcl
# modules/compute/outputs.tf

output "vm_id" {
  description = "ID de la VM"
  value       = azurerm_linux_virtual_machine.main.id
}

output "vm_name" {
  description = "Nom de la VM"
  value       = azurerm_linux_virtual_machine.main.name
}

output "public_ip_address" {
  description = "Adresse IP publique"
  value       = azurerm_public_ip.main.ip_address
}

output "private_ip_address" {
  description = "Adresse IP privée"
  value       = azurerm_network_interface.main.private_ip_address
}
```

## Détail du Module Storage

Le module storage gère le Storage Account utilisé pour les diagnostics.

### Fichier main.tf

```hcl
# modules/storage/main.tf

# Génération d'un suffixe aléatoire pour unicité
resource "random_string" "storage_suffix" {
  length  = 6
  special = false
  upper   = false
}

# Storage Account
resource "azurerm_storage_account" "main" {
  name                     = "st${var.project}${var.environment}${random_string.storage_suffix.result}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = var.account_replication_type
  tags                     = var.tags

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
}
```

### Fichier variables.tf

```hcl
# modules/storage/variables.tf

variable "project" {
  description = "Nom du projet"
  type        = string
}

variable "environment" {
  description = "Nom de l'environnement"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
}

variable "resource_group_name" {
  description = "Nom du Resource Group"
  type        = string
}

variable "account_replication_type" {
  description = "Type de réplication du Storage Account"
  type        = string
  default     = "LRS"
}

variable "tags" {
  description = "Tags à appliquer aux ressources"
  type        = map(string)
  default     = {}
}
```

### Fichier outputs.tf

```hcl
# modules/storage/outputs.tf

output "storage_account_id" {
  description = "ID du Storage Account"
  value       = azurerm_storage_account.main.id
}

output "storage_account_name" {
  description = "Nom du Storage Account"
  value       = azurerm_storage_account.main.name
}

output "primary_blob_endpoint" {
  description = "URL du endpoint blob principal"
  value       = azurerm_storage_account.main.primary_blob_endpoint
}
```

## Structure d'un Environnement

Chaque environnement (dev, staging, prod) a la même structure mais avec des valeurs différentes.

### Fichier main.tf

```hcl
# environments/dev/main.tf

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project}-${var.environment}"
  location = var.location
  tags     = local.common_tags
}

# Module Networking
module "networking" {
  source = "../../modules/networking"

  project              = var.project
  environment          = var.environment
  location             = var.location
  resource_group_name  = azurerm_resource_group.main.name
  vnet_address_space   = var.vnet_address_space
  subnet_address_prefix = var.subnet_address_prefix
  allowed_ssh_ip       = var.allowed_ssh_ip
  tags                 = local.common_tags
}

# Module Storage
module "storage" {
  source = "../../modules/storage"

  project                  = var.project
  environment              = var.environment
  location                 = var.location
  resource_group_name      = azurerm_resource_group.main.name
  account_replication_type = var.storage_account_replication
  tags                     = local.common_tags
}

# Module Compute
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
```

## Flux de Dépendances

Les dépendances entre modules sont gérées automatiquement par Terraform grâce aux références.

```
1. Resource Group
   ↓
2. Module Networking (utilise RG)
   ↓
3. Module Storage (utilise RG)
   ↓
4. Module Compute (utilise RG + Networking + Storage)
```

Terraform détecte que :

- Compute a besoin de `module.networking.subnet_id`
- Compute a besoin de `module.storage.primary_blob_endpoint`

Donc il crée automatiquement networking et storage AVANT compute.

## Convention de Nommage

Toutes les ressources suivent une convention cohérente :

```
<type>-<projet>-<environnement>

Exemples :
- rg-webapp-dev
- vnet-webapp-staging
- vm-webapp-prod
- pip-webapp-dev
```

Cette convention permet de :

- Identifier facilement les ressources dans Azure Portal
- Filtrer par environnement
- Éviter les conflits de noms

## Tags Communs

Tous les environnements utilisent des tags pour l'organisation :

```hcl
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
```

## Isolation des Environnements

Chaque environnement est complètement isolé :

1. **State séparé** : `dev/.terraform/terraform.tfstate` vs `prod/.terraform/terraform.tfstate`
2. **Resource Group séparé** : `rg-webapp-dev` vs `rg-webapp-prod`
3. **Réseau séparé** : `10.0.0.0/16` vs `10.2.0.0/16`

Aucun risque qu'une modification dans dev affecte prod.

## Avantages de cette Structure

### 1. Séparation des Responsabilités

- Les modules contiennent la logique métier
- Les environnements contiennent la configuration

### 2. Réutilisation Maximale

Un module écrit une fois est utilisé 3 fois (ou plus si on ajoute d'autres environnements).

### 3. Évolution Facilitée

Pour ajouter une règle NSG : modifier le module networking. Tous les environnements en bénéficient.

### 4. Test Isolé

Vous pouvez tester un changement dans dev avant de le déployer en staging puis prod.

### 5. Gestion Simplifiée

Pour créer un nouvel environnement (ex: preprod), il suffit de copier le dossier dev et changer les valeurs.

---

**Auteur : Palou**
