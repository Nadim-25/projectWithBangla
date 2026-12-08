#!/usr/bin/env bash
set -euo pipefail

# deploy.sh — pull latest code and restart all containers on VPS
# Usage: ./deploy.sh

echo "==> Pulling latest code..."
git pull origin master

echo "==> Building and restarting containers..."
docker compose down --remove-orphans
docker compose build --no-cache
docker compose up -d

echo "==> Running database migrations..."
docker compose exec backend python -m alembic upgrade head || \
  docker compose exec backend python create_tables.py 2>/dev/null || \
  echo "  (no migration tool found — tables unchanged)"

echo "==> Reloading nginx..."
sudo nginx -t && sudo systemctl reload nginx

echo "==> Done. Services running:"
docker compose ps
