#!/bin/bash

# ================================
# DÉPLOIEMENT ENVIRONNEMENT STAGING
# ================================

set -e

ENV="staging"
ENV_DIR="../environments/${ENV}"

echo "================================"
echo "Déploiement Environnement STAGING"
echo "================================"
echo ""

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

# Demander confirmation
read -p "Voulez-vous appliquer ce plan ? (o/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Oo]$ ]]; then
    echo ""
    echo "Application du plan..."
    terraform apply tfplan
    
    echo ""
    echo "================================"
    echo "Déploiement STAGING terminé"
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