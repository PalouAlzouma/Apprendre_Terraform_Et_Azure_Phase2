# Gestion des Environnements Multiples

## Qu'est-ce qu'un Environnement ?

Un environnement est une instance complète et isolée de votre infrastructure. Dans la plupart des projets, on retrouve au minimum trois environnements :

- **DEV (Développement)** : Pour les tests et le développement actif
- **STAGING (Pré-production)** : Pour valider avant la production
- **PROD (Production)** : Pour les utilisateurs finaux

## Pourquoi Plusieurs Environnements ?

### 1. Isolation des Risques

Les tests et expérimentations dans DEV n'affectent pas la production. Si vous cassez quelque chose, seul l'environnement de développement est impacté.

### 2. Validation Progressive

Le déploiement suit un pipeline :

```
Code → DEV (test) → STAGING (validation) → PROD (utilisateurs)
```

### 3. Conformité aux Bonnes Pratiques

Séparer les environnements est une pratique standard dans l'industrie pour la sécurité, la traçabilité et la qualité.

## Différences entre Environnements

Bien que les environnements utilisent le même code (les modules), ils diffèrent par :

### 1. La Configuration

| Aspect        | DEV             | STAGING         | PROD            |
| ------------- | --------------- | --------------- | --------------- |
| **VM Size**   | Standard_D2s_v6 | Standard_D4s_v6 | Standard_D8s_v6 |
| **vCPU**      | 2               | 4               | 8               |
| **RAM**       | 8 GB            | 16 GB           | 32 GB           |
| **Disque**    | 30 GB           | 50 GB           | 100 GB          |
| **Réseau**    | 10.0.0.0/16     | 10.1.0.0/16     | 10.2.0.0/16     |
| **Coût/mois** | 60€             | 120€            | 240€            |

### 2. Le State Terraform

Chaque environnement a son propre fichier state :

```
environments/
├── dev/
│   └── .terraform/terraform.tfstate       # State DEV
├── staging/
│   └── .terraform/terraform.tfstate       # State STAGING
└── prod/
    └── .terraform/terraform.tfstate       # State PROD
```

Les states sont complètement indépendants. Modifier dev ne touche pas staging ou prod.

### 3. Les Resource Groups Azure

Chaque environnement crée son propre Resource Group :

- `rg-webapp-dev`
- `rg-webapp-staging`
- `rg-webapp-prod`

Dans Azure Portal, vous verrez clairement les trois environnements séparés.

## Structure d'un Environnement

Prenons l'exemple de DEV :

```
environments/dev/
├── main.tf              # Appel des modules
├── variables.tf         # Déclaration des variables
├── terraform.tfvars     # Valeurs des variables
├── outputs.tf           # Outputs consolidés
└── providers.tf         # Configuration Azure provider
```

### providers.tf

Configure la connexion à Azure.

```hcl
# environments/dev/providers.tf

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    virtual_machine {
      delete_os_disk_on_deletion = true
      graceful_shutdown          = false
    }
  }
}
```

### variables.tf

Déclare toutes les variables nécessaires.

```hcl
# environments/dev/variables.tf

variable "project" {
  description = "Nom du projet"
  type        = string
  default     = "webapp"
}

variable "environment" {
  description = "Nom de l'environnement"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Région Azure"
  type        = string
  default     = "westeurope"
}

variable "vm_size" {
  description = "Taille de la VM"
  type        = string
}

variable "admin_username" {
  description = "Nom d'utilisateur admin"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Chemin vers la clé SSH publique"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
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

variable "os_disk_size_gb" {
  description = "Taille du disque OS en GB"
  type        = number
}

variable "storage_account_replication" {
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

### terraform.tfvars (DEV)

Contient les valeurs spécifiques à DEV.

```hcl
# environments/dev/terraform.tfvars

project     = "webapp"
environment = "dev"
location    = "westeurope"

# Configuration VM - Petit pour dev
vm_size         = "Standard_D2s_v6"
admin_username  = "azureuser"
os_disk_size_gb = 30

# Configuration réseau - 10.0.x.x pour dev
vnet_address_space    = ["10.0.0.0/16"]
subnet_address_prefix = "10.0.1.0/24"
allowed_ssh_ip        = "0.0.0.0/0"  # À remplacer par votre IP

# Storage
storage_account_replication = "LRS"

# Tags
tags = {
  Environment = "Development"
  Project     = "WebApp"
  ManagedBy   = "Terraform"
  Owner       = "VotreNom"
  CostCenter  = "DEV"
}
```

### terraform.tfvars (STAGING)

Contient les valeurs spécifiques à STAGING.

```hcl
# environments/staging/terraform.tfvars

project     = "webapp"
environment = "staging"
location    = "westeurope"

# Configuration VM - Moyen pour staging
vm_size         = "Standard_D4s_v6"
admin_username  = "azureuser"
os_disk_size_gb = 50

# Configuration réseau - 10.1.x.x pour staging
vnet_address_space    = ["10.1.0.0/16"]
subnet_address_prefix = "10.1.1.0/24"
allowed_ssh_ip        = "0.0.0.0/0"  # À remplacer par votre IP

# Storage
storage_account_replication = "LRS"

# Tags
tags = {
  Environment = "Staging"
  Project     = "WebApp"
  ManagedBy   = "Terraform"
  Owner       = "VotreNom"
  CostCenter  = "STAGING"
}
```

### terraform.tfvars (PROD)

Contient les valeurs spécifiques à PROD.

```hcl
# environments/prod/terraform.tfvars

project     = "webapp"
environment = "prod"
location    = "westeurope"

# Configuration VM - Gros pour prod
vm_size         = "Standard_D8s_v6"
admin_username  = "azureuser"
os_disk_size_gb = 100

# Configuration réseau - 10.2.x.x pour prod
vnet_address_space    = ["10.2.0.0/16"]
subnet_address_prefix = "10.2.1.0/24"
allowed_ssh_ip        = "0.0.0.0/0"  # À remplacer par votre IP

# Storage - GRS pour redondance en prod
storage_account_replication = "GRS"

# Tags
tags = {
  Environment = "Production"
  Project     = "WebApp"
  ManagedBy   = "Terraform"
  Owner       = "VotreNom"
  CostCenter  = "PROD"
}
```

### main.tf

Orchestration de tous les modules.

```hcl
# environments/dev/main.tf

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

# Resource Group
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project}-${var.environment}"
  location = var.location
  tags     = local.common_tags
}

# Module Networking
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

### outputs.tf

Exporte les informations importantes.

```hcl
# environments/dev/outputs.tf

# Resource Group
output "resource_group_name" {
  description = "Nom du Resource Group"
  value       = azurerm_resource_group.main.name
}

# Networking
output "vnet_name" {
  description = "Nom du Virtual Network"
  value       = module.networking.vnet_name
}

output "subnet_id" {
  description = "ID du Subnet"
  value       = module.networking.subnet_id
}

# Compute
output "vm_name" {
  description = "Nom de la VM"
  value       = module.compute.vm_name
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

# Commande SSH
output "ssh_connection_command" {
  description = "Commande pour se connecter à la VM"
  value       = "ssh ${var.admin_username}@${module.compute.public_ip_address}"
}
```

## Workflow de Déploiement

### Déployer DEV

```bash
cd environments/dev
terraform init
terraform plan
terraform apply
```

### Déployer STAGING

```bash
cd environments/staging
terraform init
terraform plan
terraform apply
```

### Déployer PROD

```bash
cd environments/prod
terraform init
terraform plan
terraform apply
```

Chaque environnement se déploie **indépendamment**.

## Stratégies de Déploiement

### 1. Déploiement Manuel (Phase 2)

Dans cette phase, vous déployez manuellement chaque environnement. C'est simple mais demande de la discipline.

### 2. Déploiement Automatisé (Phase 5)

Dans les phases futures, nous automatiserons avec GitLab CI/CD :

```
Push code → CI/CD → Deploy DEV → Tests → Deploy STAGING → Tests → Deploy PROD
```

## Gestion des Différences

### Quand Modifier la Configuration

**Scénario 1** : Augmenter la taille de la VM en PROD

```bash
# Modifier environments/prod/terraform.tfvars
vm_size = "Standard_D16s_v6"  # Au lieu de D8s_v6

# Appliquer
cd environments/prod
terraform plan
terraform apply
```

DEV et STAGING restent inchangés.

**Scénario 2** : Ajouter une règle NSG pour tous les environnements

```bash
# Modifier modules/networking/main.tf
# Ajouter la nouvelle règle

# Appliquer à chaque environnement
cd environments/dev && terraform apply
cd environments/staging && terraform apply
cd environments/prod && terraform apply
```

Tous les environnements reçoivent la nouvelle règle.

## Éviter les Dérivations

### Problème : Drift de Configuration

Sans discipline, les environnements peuvent diverger :

- DEV a 3 règles NSG
- STAGING en a 4
- PROD en a 5

C'est un cauchemar pour le débogage.

### Solution : Code Commun

Avec les modules, le code est identique. Seules les variables changent. Les dérivations sont impossibles.

## Isolation Réseau

Les environnements utilisent des plages IP différentes :

```
DEV:     10.0.0.0/16
STAGING: 10.1.0.0/16
PROD:    10.2.0.0/16
```

Avantages :

- Aucun risque de collision d'IP
- Possibilité de VNet peering entre environnements
- Facilite le troubleshooting

## Coût et Optimisation

### Coûts Mensuels Estimés

| Environnement | VM   | Storage | Public IP | Total         |
| ------------- | ---- | ------- | --------- | ------------- |
| DEV           | 60€  | 1€      | 3€        | 64€           |
| STAGING       | 120€ | 1€      | 3€        | 124€          |
| PROD          | 240€ | 1€      | 3€        | 244€          |
| **TOTAL**     |      |         |           | **432€/mois** |

### Optimisations Possibles

**1. Arrêter DEV la nuit**

```bash
# Arrêter la VM dev le soir
az vm deallocate --resource-group rg-webapp-dev --name vm-webapp-dev

# Redémarrer le matin
az vm start --resource-group rg-webapp-dev --name vm-webapp-dev
```

Économie : environ 50% sur DEV.

**2. Détruire les environnements non utilisés**

```bash
cd environments/staging
terraform destroy
```

Recréer quand nécessaire.

**3. Utiliser des VM B-series pour DEV**

Mais attention : les B-series sont souvent bloquées sur comptes gratuits (voir Phase 1).

## Ajout d'un Nouvel Environnement

Pour ajouter un environnement "preprod" :

```bash
# 1. Copier un environnement existant
cp -r environments/staging environments/preprod

# 2. Modifier terraform.tfvars
cd environments/preprod
nano terraform.tfvars

# Changer :
# environment = "preprod"
# vnet_address_space = ["10.3.0.0/16"]
# subnet_address_prefix = "10.3.1.0/24"

# 3. Initialiser et déployer
terraform init
terraform plan
terraform apply
```

C'est tout ! Les modules existants sont réutilisés automatiquement.

## Suppression d'un Environnement

Pour supprimer complètement un environnement :

```bash
cd environments/dev
terraform destroy

# Vérifier dans Azure
az group show --name rg-webapp-dev
# Doit retourner une erreur
```

Toutes les ressources sont supprimées.

## Bonnes Pratiques

### 1. Nommage Cohérent

Utilisez toujours le même pattern :

```
<type>-<projet>-<environnement>
```

### 2. Tags Obligatoires

Tous les environnements doivent avoir au minimum :

- Environment (dev/staging/prod)
- Project
- ManagedBy (Terraform)
- Owner
- CostCenter

### 3. Documentation

Documentez les différences entre environnements dans un tableau (comme dans ce document).

### 4. Sauvegarde du State

Le fichier state est critique. Dans les phases futures, nous le stockerons dans Azure Storage pour sécurité et collaboration.

### 5. Protection de PROD

En production réelle, activez des protections :

```hcl
# environments/prod/main.tf
resource "azurerm_resource_group" "main" {
  # ...

  lifecycle {
    prevent_destroy = true  # Empêche la suppression accidentelle
  }
}
```

## Résumé

| Aspect                         | Avantage                         |
| ------------------------------ | -------------------------------- |
| **Code identique**             | Pas de drift, maintenance facile |
| **States séparés**             | Isolation complète               |
| **Configurations différentes** | Adaptation aux besoins           |
| **Déploiement indépendant**    | Pas de risque entre envs         |
| **Ajout facile**               | Copier un dossier                |

---

**Auteur : Palou**
