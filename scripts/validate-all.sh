#!/bin/bash

# ================================
# VALIDATION DE TOUS LES ENVIRONNEMENTS
# ================================

set -e

echo "================================"
echo "Validation de Tous les Environnements"
echo "================================"
echo ""

ERRORS=0

# Fonction de validation
validate_env() {
    local ENV=$1
    local ENV_DIR="../environments/${ENV}"
    
    echo "Validation de $ENV..."
    
    if [ ! -d "$ENV_DIR" ]; then
        echo "ERREUR: Le dossier $ENV_DIR n'existe pas"
        ((ERRORS++))
        return
    fi
    
    cd "$ENV_DIR"
    
    # Vérifier les fichiers requis
    REQUIRED_FILES=("main.tf" "variables.tf" "outputs.tf" "providers.tf" "terraform.tfvars")
    for FILE in "${REQUIRED_FILES[@]}"; do
        if [ ! -f "$FILE" ]; then
            echo "ERREUR: Fichier manquant : $FILE"
            ((ERRORS++))
        fi
    done
    
    # Initialiser si nécessaire
    if [ ! -d ".terraform" ]; then
        echo "   Initialisation..."
        terraform init > /dev/null
    fi
    
    # Valider
    if terraform validate > /dev/null 2>&1; then
        echo "OK: $ENV : Validation réussie"
    else
        echo "ERREUR: $ENV : Erreurs de validation"
        terraform validate
        ((ERRORS++))
    fi
    
    cd - > /dev/null
    echo ""
}

# Valider chaque environnement
validate_env "dev"
validate_env "staging"
validate_env "prod"

# Résumé
echo "================================"
if [ $ERRORS -eq 0 ]; then
    echo "OK: Tous les environnements sont valides"
    echo "================================"
    exit 0
else
    echo "ERREUR: $ERRORS erreur(s) détectée(s)"
    echo "================================"
    exit 1
fi