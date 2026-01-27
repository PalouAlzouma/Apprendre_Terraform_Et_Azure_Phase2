# Phase 2 - Modularisation et Environnements Multiples

![Architecture Phase 2](assets/architecture-phase2.png)

## Vue d'Ensemble

Ce projet implémente une architecture Terraform modulaire pour déployer une infrastructure Azure complète sur trois environnements isolés (DEV, STAGING, PROD). Il démontre les meilleures pratiques de réutilisation de code, de séparation des environnements et de gestion d'infrastructure as code.

### Objectifs Pédagogiques

- Comprendre et implémenter les modules Terraform réutilisables
- Gérer plusieurs environnements avec le même code
- Isoler complètement les environnements (state, ressources, réseau)
- Appliquer les conventions de nommage et les bonnes pratiques
- Automatiser les déploiements avec des scripts

### Infrastructure Déployée

Chaque environnement déploie une infrastructure complète comprenant :

- **1 Resource Group** : Conteneur logique pour toutes les ressources
- **1 Virtual Network** : Réseau privé isolé avec espace d'adressage dédié
- **1 Subnet** : Sous-réseau pour les VMs
- **1 Network Security Group** : Pare-feu virtuel avec règles SSH/HTTP/HTTPS
- **1 Public IP** : Adresse IP publique statique (Standard SKU)
- **1 Network Interface** : Carte réseau virtuelle
- **1 Virtual Machine** : Serveur Ubuntu 22.04 LTS
- **1 Storage Account** : Stockage pour diagnostics de boot

### Différences par Environnement

| Aspect        | DEV             | STAGING         | PROD            |
| ------------- | --------------- | --------------- | --------------- |
| **VM Size**   | Standard_D2s_v6 | Standard_D4s_v6 | Standard_D8s_v6 |
| **vCPU**      | 2               | 4               | 8               |
| **RAM**       | 8 GB            | 16 GB           | 32 GB           |
| **Disque OS** | 30 GB           | 50 GB           | 100 GB          |
| **Réseau**    | 10.0.0.0/16     | 10.1.0.0/16     | 10.2.0.0/16     |
| **Storage**   | LRS             | LRS             | GRS             |
| **Coût/mois** | ~60€            | ~120€           | ~240€           |

## Architecture du Projet

### Concept de Modularisation

Au lieu de dupliquer le code pour chaque environnement, nous créons des **modules réutilisables** :

```
Code écrit 1 fois → Utilisé 3 fois (dev, staging, prod)
```

**Avant (Phase 1)** : Code monolithique dupliqué

```
dev/main.tf     (200 lignes)
staging/main.tf (200 lignes - copie)
prod/main.tf    (200 lignes - copie)
= 600 lignes de code dupliqué
```

**Après (Phase 2)** : Modules réutilisables

```
modules/networking/main.tf (50 lignes)
modules/compute/main.tf    (80 lignes)
modules/storage/main.tf    (30 lignes)
= 160 lignes réutilisées 3 fois
```

### Structure du Projet

```
phase2-modularisation/
│
├── assets/
│   └── architecture-phase2.png          # Diagramme d'architecture
│
├── docs/                                  # Documentation pédagogique
│   ├── 01_intro-modules.md              # Introduction aux modules
│   ├── 02_structure-modules.md          # Structure détaillée
│   ├── 03_environnements.md             # Gestion environnements
│   └── 04_exercice-pratique.md          # Guide pratique
│
├── modules/                               # Modules réutilisables
│   ├── networking/                       # Module réseau
│   │   ├── main.tf                      # VNet, Subnet, NSG
│   │   ├── variables.tf                 # Variables d'entrée
│   │   └── outputs.tf                   # Valeurs exportées
│   │
│   ├── compute/                          # Module compute
│   │   ├── main.tf                      # VM, NIC, Public IP
│   │   ├── variables.tf                 # Variables d'entrée
│   │   └── outputs.tf                   # Valeurs exportées
│   │
│   └── storage/                          # Module storage
│       ├── main.tf                      # Storage Account
│       ├── variables.tf                 # Variables d'entrée
│       └── outputs.tf                   # Valeurs exportées
│
├── environments/                          # Configurations par environnement
│   ├── dev/
│   │   ├── main.tf                      # Appel des modules
│   │   ├── variables.tf                 # Variables d'environnement
│   │   ├── terraform.tfvars             # Configuration DEV
│   │   ├── outputs.tf                   # Outputs DEV
│   │   └── providers.tf                 # Providers Azure
│   │
│   ├── staging/
│   │   └── ... (même structure)
│   │
│   └── prod/
│       └── ... (même structure)
│
├── scripts/                               # Scripts d'automatisation
│   ├── env.example                      # Template variables
│   ├── azure-setup.sh                   # Configuration Azure CLI
│   ├── deploy-dev.sh                    # Déployer DEV
│   ├── deploy-staging.sh                # Déployer STAGING
│   ├── deploy-prod.sh                   # Déployer PROD
│   ├── destroy-env.sh                   # Détruire un environnement
│   ├── validate-all.sh                  # Valider tous les envs
│   └── switch-env.sh                    # Basculer entre envs
│
├── .gitignore                            # Fichiers à ignorer
└── README.md                             # Ce fichier
```

## Prérequis

### Outils Requis

1. **Terraform** >= 1.5.0

```bash
   # Vérifier l'installation
   terraform version

   # Installation : https://www.terraform.io/downloads
```

2. **Azure CLI** >= 2.50.0

```bash
   # Vérifier l'installation
   az --version

   # Installation : https://docs.microsoft.com/cli/azure/install-azure-cli
```

3. **Clé SSH**

```bash
   # Vérifier si elle existe
   ls -la ~/.ssh/id_rsa.pub

   # Si elle n'existe pas, la créer
   ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa
```

### Compte Azure

- Compte Azure actif avec crédit disponible
- Les trois environnements coûtent environ **430€/mois** au total
- Compte gratuit Azure : 200€ de crédit pour 30 jours
- Recommandation : Commencer par déployer uniquement DEV

### Connaissances Recommandées

- Bases de Terraform (voir Phase 1)
- Ligne de commande Linux/Bash
- Concepts réseau (VNet, Subnet, NSG)
- SSH et clés publiques/privées

## Installation et Configuration

### Étape 1 : Cloner ou Copier le Projet

```bash
# Si depuis Git
git clone <URL_DU_REPO>
cd phase2-modularisation

# Ou créer la structure manuellement
mkdir -p phase2-modularisation/{modules/{networking,compute,storage},environments/{dev,staging,prod},scripts,docs,assets}
```

### Étape 2 : Configuration Azure

```bash
# Se connecter à Azure
az login

# Vérifier la connexion
az account show

# Lister les subscriptions disponibles
az account list --output table

# Sélectionner une subscription (si plusieurs)
az account set --subscription "VOTRE_SUBSCRIPTION_ID"
```

### Étape 3 : Configurer les Variables d'Environnement (Optionnel)

```bash
cd scripts

# Copier le template
cp env.example .env

# Éditer le fichier .env
nano .env

# Charger les variables
source .env
```

### Étape 4 : Configurer l'IP SSH

**IMPORTANT** : Pour des raisons de sécurité, configurez votre IP publique.

```bash
# Obtenir votre IP publique en utilisant l'une des méthodes
curl -4 ifconfig.me
curl curl checkip.amazonaws.com

# Exemple de résultat : 86.71.250.84
```

Éditez chaque fichier `environments/*/terraform.tfvars` :

```hcl
# Remplacer cette ligne
allowed_ssh_ip = "0.0.0.0/0"  # Dangereux : tout le monde peut se connecter

# Par votre IP
allowed_ssh_ip = "86.71.250.84/32"  # Sécurisé : seule votre IP peut se connecter
```

### Étape 5 : Rendre les Scripts Exécutables

```bash
cd scripts
chmod +x *.sh
```

## Guide de Déploiement

### Déploiement Environnement DEV

#### Méthode 1 : Avec Script Automatisé (Recommandé)

```bash
cd scripts
./deploy-dev.sh
```

Le script va :

1. Initialiser Terraform
2. Valider la configuration
3. Formater le code
4. Créer le plan d'exécution
5. Demander confirmation
6. Appliquer le déploiement
7. Afficher les outputs (IP publique, commande SSH)

#### Méthode 2 : Manuelle

```bash
cd environments/dev

# Initialisation
terraform init

# Validation
terraform validate

# Plan
terraform plan

# Déploiement
terraform apply
# Taper : yes
```

### Connexion à la VM

Après le déploiement, connectez-vous via SSH :

```bash
# La commande SSH est affichée dans les outputs
ssh azureuser@<IP_PUBLIQUE>

# Ou directement depuis Terraform
cd environments/dev
ssh azureuser@$(terraform output -raw public_ip_address)

# Passer en root
sudo -i
```

### Déploiement Environnement STAGING

```bash
cd scripts
./deploy-staging.sh
```

Ou manuellement :

```bash
cd environments/staging
terraform init
terraform validate
terraform plan
terraform apply
```

### Déploiement Environnement PROD

**ATTENTION** : Production nécessite une double confirmation.

```bash
cd scripts
./deploy-prod.sh
```

Le script demandera :

1. Confirmation initiale : `oui`
2. Confirmation finale après le plan : `oui`

## Vérification du Déploiement

### Via Azure CLI

```bash
# Lister les Resource Groups
az group list --output table

# Lister les VMs
az vm list --output table

# Obtenir l'IP publique d'une VM
az vm list-ip-addresses --resource-group rg-webapp-dev --name vm-webapp-dev --output table
```

### Via Azure Portal

1. Connexion : https://portal.azure.com
2. Rechercher "Resource groups"
3. Vous devriez voir :
   - `rg-webapp-dev`
   - `rg-webapp-staging`
   - `rg-webapp-prod`
4. Cliquer sur chaque groupe pour voir les ressources

### Via Terraform

```bash
cd environments/dev

# Voir tous les outputs
terraform output

# Voir un output spécifique
terraform output public_ip_address

# Lister toutes les ressources créées
terraform state list

# Voir le détail d'une ressource
terraform state show module.compute.azurerm_linux_virtual_machine.main
```

## Gestion des Environnements

### Modification d'un Environnement Spécifique

**Exemple** : Augmenter la taille de la VM en PROD uniquement.

```bash
# Éditer la configuration
nano environments/prod/terraform.tfvars

# Modifier la ligne
vm_size = "Standard_D16s_v6"  # Au lieu de D8s_v6

# Appliquer le changement
cd environments/prod
terraform plan
terraform apply
```

DEV et STAGING restent inchangés.

### Modification Globale (Tous les Environnements)

**Exemple** : Ajouter une règle NSG pour MySQL (port 3306).

```bash
# Éditer le module networking
nano modules/networking/main.tf

# Ajouter après la règle HTTPS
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

# Appliquer à tous les environnements
cd environments/dev && terraform apply
cd environments/staging && terraform apply
cd environments/prod && terraform apply
```

Tous les environnements reçoivent la nouvelle règle.

### Destruction d'un Environnement

**ATTENTION** : Cette action est irréversible.

```bash
# Avec script (recommandé)
cd scripts
./destroy-env.sh

# Manuellement
cd environments/dev
terraform destroy
# Taper : yes

# Vérifier la suppression
az group show --name rg-webapp-dev
# Doit retourner une erreur
```

## Commandes Terraform Utiles

### Commandes de Base

```bash
# Initialiser (à faire une seule fois par environnement)
terraform init

# Valider la syntaxe
terraform validate

# Formater le code
terraform fmt -recursive

# Créer un plan d'exécution
terraform plan

# Sauvegarder le plan
terraform plan -out=tfplan

# Appliquer un plan sauvegardé
terraform apply tfplan

# Appliquer directement
terraform apply

# Détruire l'infrastructure
terraform destroy
```

### Commandes State

```bash
# Lister les ressources
terraform state list

# Afficher une ressource
terraform state show <RESOURCE>

# Supprimer une ressource du state (ne la détruit pas dans Azure)
terraform state rm <RESOURCE>

# Importer une ressource existante
terraform import <RESOURCE> <AZURE_ID>

# Rafraîchir le state
terraform refresh
```

### Commandes Output

```bash
# Voir tous les outputs
terraform output

# Voir un output spécifique
terraform output <NOM>

# Format JSON
terraform output -json

# Format brut (sans guillemets)
terraform output -raw <NOM>
```

### Commandes de Debug

```bash
# Activer les logs détaillés
export TF_LOG=DEBUG
export TF_LOG_PATH="./terraform.log"

# Désactiver les logs
unset TF_LOG
unset TF_LOG_PATH

# Voir le plan en détail
terraform plan -out=tfplan
terraform show tfplan

# Voir le state en détail
terraform show
```

## Troubleshooting

### Erreur : Module Not Found

```
Error: Module not found
```

**Cause** : Le chemin relatif vers le module est incorrect.

**Solution** : Vérifier le `source` dans main.tf :

```hcl
# Correct depuis environments/dev/
module "networking" {
  source = "../../modules/networking"  # Remonte de 2 niveaux
}
```

### Erreur : VM Size Not Available

```
SkuNotAvailable: Standard_D8s_v6 not available in location westeurope
```

**Cause** : La taille de VM n'est pas disponible dans votre région ou compte.

**Solution** : Utiliser une taille plus petite ou changer de région :

```hcl
# Dans terraform.tfvars
vm_size = "Standard_D2s_v6"  # Plus petite taille
# Ou
location = "francecentral"    # Autre région
```

### Erreur : Public IP Basic SKU Blocked

```
Cannot create more than 0 IPv4 Basic SKU public IP addresses
```

**Cause** : Les comptes gratuits Azure bloquent les Basic SKU.

**Solution** : Le code utilise déjà Standard SKU (déjà corrigé dans les modules).

### Erreur : State Locked

```
Error: Error acquiring the state lock
```

**Cause** : Un autre apply est en cours ou a planté.

**Solution** :

```bash
# Vérifier qu'aucun apply n'est en cours
ps aux | grep terraform

# Forcer le déverrouillage (DANGER : seulement si certain)
terraform force-unlock <LOCK_ID>
```

### Erreur : Insufficient Quota

```
Error: Insufficient quota
```

**Cause** : Vous avez atteint la limite de votre subscription.

**Solution** :

- Détruire d'autres environnements
- Demander une augmentation de quota Azure
- Utiliser des VM plus petites

### Connexion SSH Refusée

```
ssh: connect to host <IP> port 22: Connection refused
```

**Causes possibles** :

1. La VM n'a pas fini de démarrer (attendre 2-3 minutes)
2. Votre IP n'est pas autorisée dans le NSG
3. Le service SSH n'est pas démarré

**Solutions** :

```bash
# Vérifier que la VM est démarrée
az vm get-instance-view --resource-group rg-webapp-dev --name vm-webapp-dev --query instanceView.statuses

# Vérifier les règles NSG
az network nsg rule list --resource-group rg-webapp-dev --nsg-name nsg-webapp-dev --output table

# Redémarrer la VM
az vm restart --resource-group rg-webapp-dev --name vm-webapp-dev
```

## Bonnes Pratiques

### Sécurité

1. **Ne JAMAIS commiter** :
   - `terraform.tfstate` (contient des secrets)
   - `terraform.tfvars` (contient des configurations sensibles)
   - Clés SSH privées
   - Fichiers `.env`

2. **Toujours utiliser** :
   - Des clés SSH au lieu de mots de passe
   - L'IP restriction pour SSH (`allowed_ssh_ip`)
   - Des noms de Storage Account avec suffixes aléatoires

3. **Protection Production** :

```hcl
   # Dans environments/prod/main.tf
   resource "azurerm_resource_group" "main" {
     # ...
     lifecycle {
       prevent_destroy = true  # Empêche la suppression accidentelle
     }
   }
```

### Organisation

1. **Convention de nommage** :

```
   <type>-<projet>-<environnement>

   Exemples :
   rg-webapp-dev
   vnet-webapp-staging
   vm-webapp-prod
```

2. **Tags obligatoires** :

```hcl
   tags = {
     Environment = "dev"
     Project     = "webapp"
     ManagedBy   = "Terraform"
     Owner       = "VotreNom"
     CostCenter  = "DEV"
   }
```

3. **Documentation** :
   - Commenter le code Terraform
   - Documenter les décisions importantes

### Workflow

1. **Développement** :

```
   Modifier le code → Tester sur DEV → Valider sur STAGING → Déployer sur PROD
```

2. **Avant chaque apply** :

```bash
   terraform fmt -recursive  # Formater
   terraform validate        # Valider
   terraform plan           # Vérifier les changements
```

3. **Sauvegarde du state** :
   - En production réelle, stocker le state dans Azure Storage Backend
   - Ne jamais éditer le state manuellement
   - Faire des sauvegardes régulières

## Coûts et Optimisation

### Estimation des Coûts Mensuels

| Ressource | DEV     | STAGING  | PROD     | Total    |
| --------- | ------- | -------- | -------- | -------- |
| VM        | 60€     | 120€     | 240€     | 420€     |
| Public IP | 3€      | 3€       | 3€       | 9€       |
| Storage   | 1€      | 1€       | 1€       | 3€       |
| **Total** | **64€** | **124€** | **244€** | **432€** |

### Optimisations Possibles

1. **Arrêter les VMs la nuit** :

```bash
   # Arrêter DEV le soir
   az vm deallocate --resource-group rg-webapp-dev --name vm-webapp-dev

   # Redémarrer le matin
   az vm start --resource-group rg-webapp-dev --name vm-webapp-dev
```

Économie : ~50% sur les VMs arrêtées

2. **Détruire les environnements non utilisés** :

```bash
   # Détruire staging quand non utilisé
   cd environments/staging
   terraform destroy

   # Recréer quand nécessaire
   terraform apply
```

3. **Utiliser des VM Spot** (avancé) :
   - Jusqu'à 90% d'économie
   - Peut être interrompu par Azure
   - Recommandé uniquement pour DEV

## Prochaines Étapes

### Phase 3 : Networking Avancé

- VNet Peering entre environnements
- Load Balancer et availability sets
- Azure Bastion pour connexions sécurisées
- Application Gateway

### Phase 4 : Sécurité Avancée

- Azure Key Vault pour secrets
- Managed Identity
- Private Endpoints
- Network Security avancée

### Phase 5 : CI/CD avec GitLab

- Pipeline automatisé
- Déploiement continu
- Tests automatisés
- State remote dans Azure Storage

## Ressources Utiles

### Documentation Officielle

- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure CLI Documentation](https://docs.microsoft.com/cli/azure/)
- [Terraform Modules](https://www.terraform.io/docs/language/modules/develop/index.html)

### Tutoriels

- [Terraform Learn - Azure](https://learn.hashicorp.com/collections/terraform/azure-get-started)
- [Azure Architecture Center](https://docs.microsoft.com/azure/architecture/)

### Communauté

- [Terraform Discord](https://discord.gg/terraform)
- [Azure Community](https://techcommunity.microsoft.com/t5/azure/ct-p/Azure)
- [Stack Overflow - Terraform](https://stackoverflow.com/questions/tagged/terraform)

## Support

Pour toute question ou problème :

1. Consulter la documentation dans `docs/`
2. Vérifier le Troubleshooting ci-dessus
3. Consulter les logs Terraform avec `TF_LOG=DEBUG`
4. Ouvrir une issue sur le repository

## Licence

Ce projet est à but pédagogique.

---

**Auteur : Palou**

**Date de création** : Janvier 2026

**Version** : 1.0.0
