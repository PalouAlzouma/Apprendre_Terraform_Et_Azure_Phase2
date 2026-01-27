# Exercice Pratique - Déploiement Phase 2

## Objectif

Dans cet exercice, vous allez déployer les trois environnements (DEV, STAGING, PROD) en utilisant l'architecture modulaire de la Phase 2.

## Prérequis

Avant de commencer, vérifiez que vous avez :

### Outils Installés

```bash
# Vérifier Terraform
terraform version
# Doit afficher : >= 1.5.0

# Vérifier Azure CLI
az --version
# Doit afficher : >= 2.50.0

# Vérifier la connexion Azure
az account show
```

### Clé SSH

```bash
# Vérifier si la clé existe
ls -la ~/.ssh/id_rsa.pub

# Si elle n'existe pas, la créer
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa
```

### Crédit Azure

Assurez-vous d'avoir suffisamment de crédit Azure. Les trois environnements coûtent environ 430€/mois au total.

## Étape 1 : Préparation des Fichiers

### 1.1 Copier les Modules

Copiez tous les fichiers du dossier `modules/` dans votre projet local :

```
phase2-modularisation/
└── modules/
    ├── networking/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── compute/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── storage/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

### 1.2 Copier les Environnements

Copiez tous les fichiers du dossier `environments/` :

```
phase2-modularisation/
└── environments/
    ├── dev/
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── terraform.tfvars
    │   ├── outputs.tf
    │   └── providers.tf
    ├── staging/
    │   └── ... (même structure)
    └── prod/
        └── ... (même structure)
```

### 1.3 Configurer l'IP SSH

Dans chaque fichier `terraform.tfvars`, remplacez `allowed_ssh_ip` :

```bash
# Obtenir votre IP publique
curl -4 ifconfig.me

# Exemple de résultat : 86.71.250.84
```

Modifier dans `terraform.tfvars` :

```hcl
allowed_ssh_ip = "86.71.250.84/32"  # Votre IP
```

Si vous êtes en mobilité ou que votre IP change souvent, utilisez :

```hcl
allowed_ssh_ip = "0.0.0.0/0"  # Tous (moins sécurisé, pour apprentissage)
```

## Étape 2 : Déployer l'Environnement DEV

### 2.1 Initialiser Terraform

```bash
cd ~/phase2-modularisation/environments/dev

# Initialiser
terraform init
```

**Sortie attendue** :

```
Initializing modules...
- networking in ../../modules/networking
- compute in ../../modules/compute
- storage in ../../modules/storage

Initializing provider plugins...
- Installing hashicorp/azurerm v3.x.x
- Installing hashicorp/random v3.x.x

Terraform has been successfully initialized!
```

### 2.2 Valider la Configuration

```bash
# Valider la syntaxe
terraform validate
```

**Sortie attendue** :

```
Success! The configuration is valid.
```

### 2.3 Formater le Code

```bash
# Formater automatiquement
terraform fmt -recursive
```

### 2.4 Voir le Plan

```bash
# Créer le plan
terraform plan
```

**Sortie attendue** :

```
Plan: 10 to add, 0 to change, 0 to destroy.
```

Vérifiez que le plan prévoit de créer :

- 1 Resource Group
- 1 Virtual Network
- 1 Subnet
- 1 Network Security Group
- 1 Public IP
- 1 Network Interface
- 1 VM Linux
- 1 Storage Account
- 1 Random String
- 1 NSG Association

### 2.5 Déployer

```bash
# Appliquer
terraform apply
```

Terraform demandera confirmation. Tapez `yes`.

**Durée** : Environ 3-5 minutes.

**Sortie finale** :

```
Apply complete! Resources: 10 added, 0 changed, 0 destroyed.

Outputs:

public_ip_address = "20.76.123.45"
resource_group_name = "rg-webapp-dev"
ssh_connection_command = "ssh azureuser@20.76.123.45"
vm_name = "vm-webapp-dev"
...
```

### 2.6 Tester la Connexion SSH

```bash
# Obtenir l'IP publique
terraform output -raw public_ip_address

# Se connecter
ssh azureuser@<IP_PUBLIQUE>

# Une fois connecté
hostname
# Doit afficher : vm-webapp-dev

# Passer root
sudo -i

# Vérifier les ressources
df -h
free -h

# Quitter
exit
exit
```

### 2.7 Vérifier dans Azure Portal

Connectez-vous à https://portal.azure.com

1. Rechercher "Resource groups"
2. Cliquer sur `rg-webapp-dev`
3. Vous devez voir toutes les ressources créées

## Étape 3 : Déployer l'Environnement STAGING

### 3.1 Initialiser et Déployer

```bash
cd ~/phase2-modularisation/environments/staging

# Initialiser
terraform init

# Valider
terraform validate

# Planifier
terraform plan

# Vérifier : Plan: 10 to add
# Les MÊMES modules sont utilisés, mais avec des valeurs différentes

# Déployer
terraform apply
# Taper : yes
```

### 3.2 Vérifier

```bash
# Voir les outputs
terraform output

# Noter la différence avec DEV
# - Nom : rg-webapp-staging (au lieu de dev)
# - Réseau : 10.1.0.0/16 (au lieu de 10.0.0.0/16)
# - VM : Standard_D4s_v6 (au lieu de D2s_v6)
```

### 3.3 Connexion SSH

```bash
# Se connecter
ssh azureuser@$(terraform output -raw public_ip_address)

# Vérifier
hostname
# Doit afficher : vm-webapp-staging

# Vérifier la taille
nproc  # Doit afficher : 4 (4 vCPUs)
free -h  # Doit afficher : ~16 GB RAM
```

## Étape 4 : Déployer l'Environnement PROD

### 4.1 Initialiser et Déployer

```bash
cd ~/phase2-modularisation/environments/prod

terraform init
terraform validate
terraform plan
terraform apply
# Taper : yes
```

### 4.2 Vérifier

```bash
terraform output

# Noter :
# - Nom : rg-webapp-prod
# - Réseau : 10.2.0.0/16
# - VM : Standard_D8s_v6
# - Disque : 100 GB
# - Storage : GRS (au lieu de LRS)
```

### 4.3 Connexion SSH

```bash
ssh azureuser@$(terraform output -raw public_ip_address)

hostname
# Doit afficher : vm-webapp-prod

nproc  # Doit afficher : 8 (8 vCPUs)
free -h  # Doit afficher : ~32 GB RAM
df -h  # Disque : 100 GB
```

## Étape 5 : Vue d'Ensemble dans Azure

### 5.1 Lister les Resource Groups

```bash
az group list --output table
```

**Vous devez voir** :

```
Name              Location    Status
rg-webapp-dev     westeurope  Succeeded
rg-webapp-staging westeurope  Succeeded
rg-webapp-prod    westeurope  Succeeded
```

### 5.2 Lister les VMs

```bash
az vm list --output table
```

**Vous devez voir** :

```
Name              ResourceGroup      Location    ProvisioningState
vm-webapp-dev     rg-webapp-dev      westeurope  Succeeded
vm-webapp-staging rg-webapp-staging  westeurope  Succeeded
vm-webapp-prod    rg-webapp-prod     westeurope  Succeeded
```

### 5.3 Vérifier les Coûts

```bash
# Voir les coûts par Resource Group
az consumption usage list --output table
```

Ou aller dans Azure Portal → Cost Management + Billing.

## Étape 6 : Modifications et Tests

### 6.1 Ajouter une Règle NSG dans un Module

Modifiez `modules/networking/main.tf` :

```hcl
# Ajouter cette nouvelle règle après AllowHTTPS
security_rule {
  name                       = "AllowMySQL"
  priority                   = 400
  direction                  = "Inbound"
  access                     = "Allow"
  protocol                   = "Tcp"
  source_port_range          = "*"
  destination_port_range     = "3306"
  source_address_prefix      = "*"
  destination_address_prefix = "*"
}
```

### 6.2 Appliquer aux Trois Environnements

```bash
# DEV
cd ~/phase2-modularisation/environments/dev
terraform plan
# Doit afficher : 1 to change (NSG)
terraform apply

# STAGING
cd ~/phase2-modularisation/environments/staging
terraform apply

# PROD
cd ~/phase2-modularisation/environments/prod
terraform apply
```

Tous les environnements reçoivent la nouvelle règle automatiquement.

### 6.3 Modifier Uniquement PROD

Modifiez `environments/prod/terraform.tfvars` :

```hcl
# Augmenter la taille de la VM
vm_size = "Standard_D16s_v6"  # 16 vCPUs, 64 GB RAM
```

```bash
cd ~/phase2-modularisation/environments/prod
terraform plan
# Doit afficher : 1 to change (VM sera recréée)

# ATTENTION : Cela va détruire et recréer la VM
terraform apply
```

DEV et STAGING restent inchangés.

## Étape 7 : Explorer le State

### 7.1 Lister les Ressources

```bash
cd ~/phase2-modularisation/environments/dev
terraform state list
```

**Sortie** :

```
azurerm_resource_group.main
module.compute.azurerm_linux_virtual_machine.main
module.compute.azurerm_network_interface.main
module.compute.azurerm_network_interface_security_group_association.main
module.compute.azurerm_public_ip.main
module.networking.azurerm_network_security_group.main
module.networking.azurerm_subnet.internal
module.networking.azurerm_virtual_network.main
module.storage.azurerm_storage_account.main
module.storage.random_string.storage_suffix
```

Remarquez les préfixes `module.networking`, `module.compute`, `module.storage`.

### 7.2 Afficher une Ressource

```bash
terraform state show module.compute.azurerm_linux_virtual_machine.main
```

### 7.3 Voir les Outputs

```bash
terraform output
terraform output -json
terraform output -raw public_ip_address
```

## Étape 8 : Installation d'un Serveur Web (Optionnel)

### 8.1 Installer Nginx sur DEV

```bash
# Se connecter à la VM DEV
cd ~/phase2-modularisation/environments/dev
ssh azureuser@$(terraform output -raw public_ip_address)

# Installer Nginx
sudo apt update
sudo apt install -y nginx

# Vérifier
sudo systemctl status nginx

# Créer une page d'accueil
echo "<h1>Environnement DEV</h1>" | sudo tee /var/www/html/index.html

# Quitter
exit
```

### 8.2 Tester depuis votre Machine

```bash
# Obtenir l'IP
cd ~/phase2-modularisation/environments/dev
IP=$(terraform output -raw public_ip_address)

# Tester
curl http://$IP
# Doit afficher : <h1>Environnement DEV</h1>

# Ou ouvrir dans le navigateur
open http://$IP  # macOS
xdg-open http://$IP  # Linux
```

### 8.3 Répéter pour STAGING et PROD

Même chose pour staging et prod, en changeant le message.

## Étape 9 : Nettoyage

### 9.1 Détruire DEV

```bash
cd ~/phase2-modularisation/environments/dev
terraform destroy
# Taper : yes

# Vérifier
az group show --name rg-webapp-dev
# Doit retourner une erreur
```

### 9.2 Détruire STAGING

```bash
cd ~/phase2-modularisation/environments/staging
terraform destroy
```

### 9.3 Détruire PROD

```bash
cd ~/phase2-modularisation/environments/prod
terraform destroy
```

### 9.4 Vérification Finale

```bash
# Lister les Resource Groups
az group list --output table
# Ne doit plus afficher rg-webapp-*

# Vérifier les coûts
# Aller dans Azure Portal → Cost Management
```

## Exercices Bonus

### Exercice 1 : Ajouter un Environnement PREPROD

1. Copier le dossier staging
2. Modifier les valeurs :
   - environment = "preprod"
   - vnet_address_space = ["10.3.0.0/16"]
   - vm_size = "Standard_D4s_v6"
3. Déployer

### Exercice 2 : Créer un Module Database

Créer un nouveau module `modules/database` qui déploie :

- Azure Database for MySQL
- Firewall rules

Puis l'utiliser dans les environnements.

### Exercice 3 : Ajouter des Data Disks

Modifier le module `compute` pour ajouter un data disk de 50 GB à la VM.

### Exercice 4 : Variables par Environnement

Créer un fichier `locals.tf` dans chaque environnement qui définit des valeurs calculées selon l'environnement :

```hcl
locals {
  backup_retention_days = var.environment == "prod" ? 30 : 7
  enable_monitoring     = var.environment == "prod" ? true : false
}
```

### Exercice 5 : Output Formaté

Modifier `outputs.tf` pour afficher un résumé formaté :

```hcl
output "deployment_summary" {
  value = <<-EOT
    ============================================
    Déploiement ${var.environment} terminé !
    ============================================
    Resource Group : ${azurerm_resource_group.main.name}
    VM Name        : ${module.compute.vm_name}
    Public IP      : ${module.compute.public_ip_address}
    SSH Command    : ssh ${var.admin_username}@${module.compute.public_ip_address}
    ============================================
  EOT
}
```

## Troubleshooting

### Erreur : Module Not Found

```
Error: Module not found
```

**Solution** : Vérifier le chemin relatif dans `source` :

```hcl
module "networking" {
  source = "../../modules/networking"  # Correct pour environments/dev/
}
```

### Erreur : VM Size Not Available

```
SkuNotAvailable: Standard_D8s_v6 not available
```

**Solution** : Utiliser une taille plus petite ou changer de région (voir Phase 1).

### Erreur : State Locked

```
Error: Error acquiring the state lock
```

**Solution** :

```bash
# Si vous êtes sûr qu'aucun apply n'est en cours
terraform force-unlock <LOCK_ID>
```

### Erreur : Insufficient Quota

```
Error: Insufficient quota
```

**Solution** : Détruire d'autres environnements ou demander une augmentation de quota.

## Validation de l'Exercice

Vous avez réussi si :

- Les 3 environnements se déploient sans erreur
- Chaque VM a la bonne taille (dev=2, staging=4, prod=8 vCPUs)
- Les réseaux sont différents (10.0.x, 10.1.x, 10.2.x)
- Vous pouvez vous connecter en SSH aux 3 VMs
- Une modification dans un module s'applique aux 3 environnements
- Une modification dans un environnement n'affecte pas les autres
- La destruction fonctionne proprement

## Commandes Utiles

```bash
# Initialiser
terraform init

# Valider
terraform validate

# Formater
terraform fmt -recursive

# Planifier
terraform plan

# Appliquer
terraform apply

# Détruire
terraform destroy

# Voir les outputs
terraform output

# Lister les ressources
terraform state list

# Afficher une ressource
terraform state show <RESOURCE>

# Rafraîchir le state
terraform refresh

# Importer une ressource existante
terraform import <RESOURCE> <AZURE_ID>
```

## Prochaine Étape

Dans la Phase 3, nous verrons :

- Le networking avancé (VNet peering, Load Balancer)
- La sécurité renforcée (Key Vault, Managed Identity)
- Les bases de données Azure

---

**Auteur : Palou**
