#!/bin/bash

# ================================
# DÉPLOIEMENT ENVIRONNEMENT PROD
# ================================

set -e

ENV="prod"
ENV_DIR="../environments/${ENV}"

echo "================================"
echo "ATTENTION: DÉPLOIEMENT ENVIRONNEMENT PROD"
echo "================================"
echo ""
echo "ATTENTION : Vous êtes sur le point de déployer en PRODUCTION"
echo ""

# Double confirmation pour prod
read -p "Êtes-vous sûr de vouloir continuer ? (oui/NON) " -r
echo
if [[ ! $REPLY =~ ^oui$ ]]; then
    echo "Déploiement annulé"
    exit 1
fi

# Vérifier que le dossier existe
if [ ! -d "$ENV_DIR" ]; then
    echo "ERREUR: Le dossier $ENV_DIR n'existe pas"
    exit 1
fi

cd "$ENV_DIR"

echo "Répertoire : $(pwd)"
echo ""

# Initialisation
echo "Étape 1/4 : Initialisation Terraform..."
terraform init
echo ""

# Validation
echo "Étape 2/4 : Validation de la configuration..."
terraform validate
echo ""

# Formatage
echo "Étape 3/4 : Formatage du code..."
terraform fmt -recursive
echo ""

# Plan
echo "Étape 4/4 : Création du plan d'exécution..."
terraform plan -out=tfplan
echo ""

# Demander confirmation finale
read -p "Voulez-vous appliquer ce plan en PRODUCTION ? (oui/NON) " -r
echo
if [[ $REPLY =~ ^oui$ ]]; then
    echo ""
    echo "Application du plan..."
    terraform apply tfplan
    
    echo ""
    echo "================================"
    echo "Déploiement PROD terminé"
    echo "================================"
    echo ""
    
    # Afficher les outputs
    echo "Outputs :"
    terraform output
    echo ""
    
    # Afficher la commande SSH
    echo "Connexion SSH :"
    terraform output -raw ssh_connection_command
    echo ""
    echo ""
else
    echo "Déploiement annulé"
    rm -f tfplan
fi