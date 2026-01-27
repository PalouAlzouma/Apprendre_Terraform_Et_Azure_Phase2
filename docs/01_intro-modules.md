# Introduction aux Modules Terraform

## Qu'est-ce qu'un Module Terraform ?

Un module Terraform est un conteneur réutilisable qui regroupe un ensemble de ressources liées. C'est l'équivalent d'une fonction dans la programmation : vous écrivez le code une fois, puis vous l'appelez autant de fois que nécessaire avec des paramètres différents.

### Analogie Simple

Imaginez que vous construisez des maisons. Sans modules, vous devez redessiner les plans complets pour chaque maison, même si elles sont similaires. Avec les modules, vous créez un plan de base (le module) que vous réutilisez en changeant simplement les paramètres (nombre de chambres, couleur, taille).

### Exemple Concret

**Sans module (Phase 1)** :

```hcl
# main.tf pour DEV - 200 lignes
resource "azurerm_virtual_network" "dev" {
  name          = "vnet-webapp-dev"
  address_space = ["10.0.0.0/16"]
  # ... 50 lignes de configuration
}

resource "azurerm_subnet" "dev" {
  # ... 20 lignes
}

# Si vous voulez créer STAGING, vous devez TOUT recopier
# Et modifier manuellement chaque ligne
```

**Avec module (Phase 2)** :

```hcl
# Module networking/main.tf - Écrit UNE SEULE FOIS
resource "azurerm_virtual_network" "main" {
  name          = "vnet-${var.project}-${var.environment}"
  address_space = var.vnet_address_space
  # ... configuration générique
}

# Utilisation pour DEV
module "networking_dev" {
  source      = "../../modules/networking"
  environment = "dev"
  vnet_cidr   = "10.0.0.0/16"
}

# Utilisation pour STAGING - MÊME CODE, paramètres différents
module "networking_staging" {
  source      = "../../modules/networking"
  environment = "staging"
  vnet_cidr   = "10.1.0.0/16"
}
```

## Pourquoi Utiliser des Modules ?

### 1. Réutilisabilité

Écrivez le code une fois, utilisez-le partout. Dans la Phase 2, nous créons 3 modules qui sont réutilisés par 3 environnements, soit 9 utilisations au total.

### 2. Maintenabilité

Si vous devez ajouter une règle NSG, vous la modifiez dans le module networking, et elle s'applique automatiquement à tous les environnements qui utilisent ce module.

**Sans module** : Modifier 3 fichiers (dev, staging, prod)
**Avec module** : Modifier 1 fichier (le module)

### 3. Cohérence

Tous les environnements utilisent exactement la même structure. Impossible d'avoir des configurations qui dérivent au fil du temps.

### 4. Abstraction

Les modules cachent la complexité. L'utilisateur du module n'a pas besoin de connaître tous les détails de l'implémentation.

### 5. Testabilité

Vous pouvez tester un module de manière isolée avant de l'utiliser dans un environnement réel.

## Structure d'un Module

Un module Terraform typique contient trois fichiers principaux :

```
module-name/
├── main.tf       # Ressources du module
├── variables.tf  # Paramètres d'entrée
└── outputs.tf    # Valeurs de sortie
```

### main.tf

Contient les ressources Azure à créer. C'est le "corps" du module.

```hcl
resource "azurerm_resource_group" "main" {
  name     = "rg-${var.project}-${var.environment}"
  location = var.location
  tags     = var.tags
}
```

### variables.tf

Définit les paramètres que l'utilisateur doit ou peut fournir.

```hcl
variable "project" {
  description = "Nom du projet"
  type        = string
}

variable "environment" {
  description = "Environnement (dev, staging, prod)"
  type        = string
}

variable "location" {
  description = "Région Azure"
  type        = string
  default     = "westeurope"
}
```

### outputs.tf

Exporte des valeurs que d'autres modules ou le code appelant peuvent utiliser.

```hcl
output "resource_group_name" {
  description = "Nom du Resource Group créé"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID du Resource Group"
  value       = azurerm_resource_group.main.id
}
```

## Comment Utiliser un Module ?

### Appel de Module

Dans un fichier Terraform, vous appelez un module avec le bloc `module` :

```hcl
module "networking" {
  source = "../../modules/networking"

  # Variables requises
  project     = "webapp"
  environment = "dev"
  location    = "westeurope"

  # Variables optionnelles
  vnet_cidr = "10.0.0.0/16"
}
```

### Source d'un Module

La directive `source` indique où trouver le module :

- **Chemin local** : `source = "../../modules/networking"`
- **Terraform Registry** : `source = "Azure/network/azurerm"`
- **Git** : `source = "git::https://github.com/user/repo.git"`

Dans la Phase 2, nous utilisons des chemins locaux car nos modules sont dans le même projet.

## Dépendances entre Modules

Les modules peuvent dépendre les uns des autres. Les outputs d'un module deviennent les inputs d'un autre.

### Exemple

```hcl
# Module networking
module "networking" {
  source      = "../../modules/networking"
  environment = "dev"
}

# Module compute dépend de networking
module "compute" {
  source    = "../../modules/compute"

  # Utilise l'output du module networking
  subnet_id = module.networking.subnet_id

  environment = "dev"
}
```

Terraform gère automatiquement l'ordre de création : networking sera créé avant compute.

## Modules dans la Phase 2

Dans ce projet, nous créons 3 modules :

### 1. Module Networking

**Responsabilité** : Créer le réseau virtuel et la sécurité

**Ressources** :

- Virtual Network (VNet)
- Subnet
- Network Security Group (NSG)
- Règles de sécurité (SSH, HTTP, HTTPS)

**Inputs** :

- environment, project, location
- vnet_address_space, subnet_address_prefix
- allowed_ssh_ip

**Outputs** :

- vnet_id, vnet_name
- subnet_id
- nsg_id

### 2. Module Compute

**Responsabilité** : Créer la machine virtuelle et ses composants

**Ressources** :

- Public IP
- Network Interface (NIC)
- Virtual Machine Linux

**Inputs** :

- environment, project, location
- subnet_id (depuis le module networking)
- vm_size, admin_username, ssh_public_key_path

**Outputs** :

- vm_id, vm_name
- public_ip_address, private_ip_address

### 3. Module Storage

**Responsabilité** : Créer le stockage pour les diagnostics

**Ressources** :

- Storage Account
- Random suffix pour unicité

**Inputs** :

- environment, project, location
- account_replication_type

**Outputs** :

- storage_account_name
- primary_blob_endpoint

## Flux de Données entre Modules

```
Module Networking
    ↓ (outputs: subnet_id, nsg_id)
Module Compute
    ↓ (outputs: vm_id)
Module Storage
    ↓ (outputs: storage_endpoint)
Environnement (utilise tous les outputs)
```

## Versioning des Modules

Dans un projet réel, les modules sont souvent versionnés pour garantir la stabilité :

```hcl
module "networking" {
  source  = "git::https://github.com/company/modules.git//networking?ref=v1.2.0"
  # ...
}
```

Dans la Phase 2, nos modules ne sont pas versionnés car ils sont locaux et en développement actif.

## Bonnes Pratiques

### 1. Un Module = Une Responsabilité

Ne créez pas un module qui fait tout. Chaque module doit avoir une responsabilité claire et limitée.

**Bon** : Module networking (réseau), module compute (VM), module storage (stockage)
**Mauvais** : Module infrastructure (tout mélangé)

### 2. Documentation

Chaque module doit avoir un README expliquant :

- Ce qu'il fait
- Quelles ressources il crée
- Quelles variables sont requises
- Quels outputs il fournit

### 3. Validation des Variables

Utilisez des validations pour éviter les erreurs :

```hcl
variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "L'environnement doit être dev, staging ou prod."
  }
}
```

### 4. Valeurs par Défaut Sensées

Fournissez des valeurs par défaut raisonnables pour les variables optionnelles :

```hcl
variable "vm_size" {
  type    = string
  default = "Standard_D2s_v6"  # Valeur raisonnable pour un usage général
}
```

### 5. Outputs Utiles

Exportez toutes les informations qu'un autre module ou l'utilisateur pourrait avoir besoin :

```hcl
output "subnet_id" {
  description = "ID du subnet créé"
  value       = azurerm_subnet.main.id
}
```

## Limites des Modules

### 1. Complexité Initiale

Créer des modules demande plus de temps au début que d'écrire du code direct. C'est un investissement pour le futur.

### 2. Sur-Abstraction

Il est possible de créer des modules trop génériques qui deviennent difficiles à utiliser. Trouvez le bon équilibre.

### 3. Debugging Plus Difficile

Quand une erreur survient dans un module, il faut naviguer entre plusieurs fichiers pour comprendre le problème.

## Quand Utiliser des Modules ?

### Utilisez des Modules Quand

- Vous avez du code répétitif
- Vous gérez plusieurs environnements (dev, staging, prod)
- Vous voulez standardiser votre infrastructure
- Vous travaillez en équipe
- Le projet va durer dans le temps

### N'Utilisez PAS de Modules Quand

- C'est un petit projet ponctuel
- Vous apprenez Terraform pour la première fois (Phase 1)
- Le code ne sera jamais réutilisé
- La complexité ne le justifie pas

## Comparaison Phase 1 vs Phase 2

### Phase 1 : Code Monolithique

```
terraform/
├── main.tf          # 200 lignes, tout mélangé
├── variables.tf     # 15 variables
├── outputs.tf       # 10 outputs
└── terraform.tfvars # 1 configuration
```

**Pour créer staging** : Copier tout le dossier et modifier manuellement

### Phase 2 : Code Modulaire

```
modules/
├── networking/      # 50 lignes, focalisé réseau
├── compute/         # 80 lignes, focalisé VM
└── storage/         # 30 lignes, focalisé stockage

environments/
├── dev/            # Appelle les 3 modules
├── staging/        # Appelle les 3 modules (même code !)
└── prod/           # Appelle les 3 modules (même code !)
```

**Pour créer staging** : Créer un dossier staging qui appelle les modules existants

## Prochaine Étape

Dans le document suivant (02_structure-modules.md), nous verrons en détail comment structurer chaque module et comment les modules communiquent entre eux.

---

**Auteur : Palou**
