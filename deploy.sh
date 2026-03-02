#!/bin/bash
# script minimal pour déployer sur VPS (appel via SSH ou localement)
# usage:
#   ./deploy.sh
# attend que le repo soit à jour (git pull) puis pull images et relancée

set -e

echo "Pulling latest git..."
git pull origin main

echo "Pulling Docker images..."
docker compose pull

echo "Rebuild and restart services..."
docker compose up -d --build

echo "Running migrations (si Laravel)" 
if [ -f backend/artisan ]; then
  docker compose exec app php artisan migrate --force
fi

echo "Deployment complete."
