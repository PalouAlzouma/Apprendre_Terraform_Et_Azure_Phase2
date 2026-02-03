# Quick Start - Création Rapide de la Structure

## Phase 2 - Ressources de Base Azure

### Commande Unique de Création

Copiez-collez cette commande pour créer toute la structure du projet en une seule fois :

```bash
mkdir -p ~/phase2-ressources-base-azure/{docs,modules/{resource-group,storage,vnet,vm},environments/{dev,staging,prod},scripts} && \
cd ~/phase2-ressources-base-azure && \
for module in resource-group storage vnet vm; do touch modules/$module/{main.tf,variables.tf,outputs.tf}; done && \
for env in dev staging prod; do touch environments/$env/{main.tf,variables.tf,terraform.tfvars,outputs.tf,providers.tf}; done && \
touch docs/{01_azure-provider.md,02_resource-groups.md,03_storage-accounts.md,04_virtual-networks.md,05_virtual-machines.md,06_exercice-pratique.md} && \
touch scripts/{setup.sh,deploy.sh,destroy.sh,validate.sh} && \
touch {.gitignore,README.md} && \
echo "Structure Phase 2 créée"
```

### Vérification

```bash
# Compter les fichiers
find ~/phase2-ressources-base-azure -type f | wc -l
# Résultat attendu : ~40 fichiers

# Visualiser la structure
cd ~/phase2-ressources-base-azure
tree -L 2
```

### Structure Créée

```
phase2-ressources-base-azure/
├── docs/                          (6 fichiers de documentation)
│   ├── 01_azure-provider.md
│   ├── 02_resource-groups.md
│   ├── 03_storage-accounts.md
│   ├── 04_virtual-networks.md
│   ├── 05_virtual-machines.md
│   └── 06_exercice-pratique.md
│
├── modules/                       (4 modules × 3 fichiers = 12)
│   ├── resource-group/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── storage/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── vnet/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── vm/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── environments/                  (3 envs × 5 fichiers = 15)
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── terraform.tfvars
│   │   ├── outputs.tf
│   │   └── providers.tf
│   │
│   ├── staging/
│   │   └── ... (même structure)
│   │
│   └── prod/
│       └── ... (même structure)
│
├── scripts/                       (4 scripts)
│   ├── setup.sh
│   ├── deploy.sh
│   ├── destroy.sh
│   └── validate.sh
│
├── .gitignore
└── README.md
```

### Objectifs de la Phase 2

- Configurer Azure Provider
- Créer Resource Groups
- Déployer Storage Accounts
- Configurer Virtual Networks
- Créer Virtual Machines
- Gérer 3 environnements (dev, staging, prod)

### Ressources Déployées

**Par environnement :**

- 1 Resource Group
- 1 Storage Account
- 1 Virtual Network (avec 1 subnet)
- 1 Network Security Group
- 1 Virtual Machine (Linux Ubuntu)

**Total : ~5 ressources par environnement**

### Prochaines Étapes

1. Créer la structure (commande ci-dessus)
2. Remplir les fichiers avec le contenu fourni
3. Configurer Azure CLI et credentials
4. Créer un Service Principal
5. Déployer l'environnement DEV
6. Tester et valider
7. Passer à la Phase 3

### Durée Estimée

- **Lecture documentation :** 4-5 heures
- **Configuration Azure :** 1-2 heures
- **Déploiement et tests :** 2-3 heures
- **TOTAL :** 1-2 semaines à temps partiel

### Coût Estimé

| Environnement        | Coût Mensuel |
| -------------------- | ------------ |
| **DEV seul**         | ~50-80 EUR   |
| **DEV + STAGING**    | ~100-160 EUR |
| **3 environnements** | ~150-240 EUR |

**Recommandation :** Déployer uniquement DEV et détruire après chaque session.

### Prérequis

- Phase 1 complétée
- Compte Azure avec subscription active
- Azure CLI installé
- Terraform >= 1.5.0 installé

---

Auteur : Palou
