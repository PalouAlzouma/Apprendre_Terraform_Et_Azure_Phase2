#!/bin/bash

# ================================
# AZURE SETUP - VÉRIFICATION ET CONFIGURATION
# ================================

set -e

echo "================================"
echo "Azure Setup - Vérification"
echo "================================"
echo ""

# Vérifier Azure CLI
echo "Vérification Azure CLI..."
if ! command -v az &> /dev/null; then
    echo "ERREUR: Azure CLI n'est pas installé"
    echo "Installation : https://docs.microsoft.com/cli/azure/install-azure-cli"
    exit 1
fi

echo "OK: Azure CLI installé : $(az version --query \"azure-cli\" -o tsv)"
echo ""

# Vérifier la connexion
echo "Vérification de la connexion Azure..."
if ! az account show &> /dev/null; then
    echo "ERREUR: Non connecté à Azure"
    echo "Connexion en cours..."
    az login
else
    echo "OK: Connecté à Azure"
fi
echo ""

# Afficher les informations du compte
echo "Informations du compte Azure :"
az account show --output table
echo ""

# Afficher les subscriptions disponibles
echo "Subscriptions disponibles :"
az account list --output table
echo ""

# Demander si on veut changer de subscription
read -p "Voulez-vous changer de subscription ? (o/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Oo]$ ]]; then
    read -p "Entrez l'ID de la subscription : " SUB_ID
    az account set --subscription "$SUB_ID"
    echo "OK: Subscription changée"
    az account show --output table
fi

echo ""
echo "================================"
echo "Configuration Azure terminée"
echo "================================"