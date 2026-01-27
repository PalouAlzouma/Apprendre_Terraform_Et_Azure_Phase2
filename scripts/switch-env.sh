#!/bin/bash

# ================================
# BASCULER ENTRE ENVIRONNEMENTS
# ================================

echo "================================"
echo "Basculer entre Environnements"
echo "================================"
echo ""

# Demander quel environnement
echo "Environnements disponibles :"
echo "  1) dev"
echo "  2) staging"
echo "  3) prod"
echo ""
read -p "Vers quel environnement voulez-vous basculer ? (1/2/3) " -n 1 -r
echo ""

case $REPLY in
    1)
        ENV="dev"
        ;;
    2)
        ENV="staging"
        ;;
    3)
        ENV="prod"
        ;;
    *)
        echo "ERREUR: Choix invalide"
        exit 1
        ;;
esac

ENV_DIR="../environments/${ENV}"

# Vérifier que le dossier existe
if [ ! -d "$ENV_DIR" ]; then
    echo "ERREUR: Le dossier $ENV_DIR n'existe pas"
    exit 1
fi

cd "$ENV_DIR"

echo ""
echo "Répertoire : $(pwd)"
echo ""

# Afficher l'état actuel
echo "État de l'environnement $ENV :"
echo ""

if [ ! -d ".terraform" ]; then
    echo "AVERTISSEMENT: Terraform non initialisé"
    read -p "Voulez-vous initialiser ? (o/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Oo]$ ]]; then
        terraform init
    fi
else
    echo "OK: Terraform initialisé"
fi

echo ""

# Afficher les ressources si elles existent
if [ -f "terraform.tfstate" ]; then
    echo "Ressources déployées :"
    terraform state list 2>/dev/null || echo "Aucune ressource"
    echo ""
    
    echo "Outputs :"
    terraform output 2>/dev/null || echo "Aucun output"
    echo ""
else
    echo "AVERTISSEMENT: Aucune infrastructure déployée"
    echo ""
fi

# Ouvrir un shell dans ce répertoire
echo "Vous êtes maintenant dans l'environnement $ENV"
echo "Commandes disponibles :"
echo "  - terraform plan"
echo "  - terraform apply"
echo "  - terraform destroy"
echo "  - terraform output"
echo ""
echo "Tapez 'exit' pour quitter"
echo ""

# Lancer un sous-shell
bash