#!/bin/bash

# ================================
# DESTRUCTION D'UN ENVIRONNEMENT
# ================================

set -e

echo "================================"
echo "ATTENTION: DESTRUCTION ENVIRONNEMENT"
echo "================================"
echo ""

# Demander quel environnement
echo "Environnements disponibles :"
echo "  1) dev"
echo "  2) staging"
echo "  3) prod"
echo ""
read -p "Quel environnement voulez-vous détruire ? (1/2/3) " -n 1 -r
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
        echo ""
        echo "ATTENTION : VOUS ALLEZ DÉTRUIRE LA PRODUCTION"
        echo ""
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
echo "Vous allez détruire l'environnement : $ENV"
echo "Répertoire : $(pwd)"
echo ""

# Confirmation de sécurité
read -p "Pour confirmer, tapez le nom de l'environnement '$ENV' : " CONFIRM
if [ "$CONFIRM" != "$ENV" ]; then
    echo "ERREUR: Confirmation incorrecte. Destruction annulée."
    exit 1
fi

echo ""
echo "Destruction en cours..."
echo ""

# Destruction
terraform destroy

echo ""
echo "================================"
echo "Environnement $ENV détruit"
echo "================================"
echo ""

# Vérification dans Azure
echo "Vérification dans Azure..."
RG_NAME="rg-webapp-${ENV}"
if az group show --name "$RG_NAME" &> /dev/null; then
    echo "AVERTISSEMENT: Le Resource Group existe encore dans Azure"
    echo "Suppression manuelle..."
    az group delete --name "$RG_NAME" --yes --no-wait
else
    echo "OK: Resource Group $RG_NAME est supprimé avec succès dans Azure"
fi
