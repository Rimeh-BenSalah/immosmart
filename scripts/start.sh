#!/bin/bash
set -euo pipefail

# Se placer à la racine du projet
cd "$(dirname "$0")/.."

echo "=== Démarrage d'ImmoSmart ==="

# Vérifier les variables nécessaires
for variable in MYSQL_ROOT_PASSWORD MYSQL_APP_PASSWORD APP_SECRET; do
    if [[ -z "${!variable:-}" ]]; then
        echo "ERREUR : la variable $variable n'est pas définie."
        echo "Configure les variables avant de démarrer le projet."
        exit 1
    fi
done

# Vérifier Docker
if ! command -v docker >/dev/null 2>&1; then
    echo "ERREUR : Docker n'est pas installé ou accessible."
    exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
    echo "ERREUR : Docker Compose v2 est nécessaire."
    exit 1
fi

echo "1. Vérification de la configuration..."
docker compose config --quiet

echo "2. Construction de l'image Backend..."
docker build -t immosmart-backend:1.0.0 ./backend

echo "3. Construction de l'image Frontend..."
docker build -t immosmart-frontend:1.0.0 ./frontend

echo "4. Démarrage des services..."
docker compose up -d

echo "=== ImmoSmart démarré ==="
echo "Frontend : http://localhost:4200"
echo "Backend  : http://localhost:8081"
echo "Santé    : http://localhost:8081/health"
