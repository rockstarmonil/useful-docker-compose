#!/usr/bin/env bash
set -euo pipefail

APP_DIR=/var/www/html
LARAVEL_VERSION="^11.0"

cd "$APP_DIR"

if [ ! -f "$APP_DIR/artisan" ]; then
  echo "[bootstrap] No Laravel app detected. Creating a new Laravel app..."
  # If directory is non-empty (e.g. bind-mounted), install into tmp then copy
  TMP_DIR=$(mktemp -d)
  composer create-project --prefer-dist laravel/laravel:"$LARAVEL_VERSION" "$TMP_DIR"
  shopt -s dotglob
  cp -r "$TMP_DIR"/* "$APP_DIR"/
  rm -rf "$TMP_DIR"
fi

# Ensure vendor deps are installed (handles both new and existing projects)
if [ -f composer.json ]; then
  echo "[bootstrap] Installing Composer dependencies..."
  composer install --no-interaction --prefer-dist --optimize-autoloader
fi

# Generate app key if missing
if grep -q "^APP_KEY=$" .env 2>/dev/null || [ ! -f .env ]; then
  echo "[bootstrap] Generating .env and APP_KEY..."
  if [ ! -f .env ]; then
    cp .env.example .env || true
  fi
  php artisan key:generate || true
fi

# Run pending migrations if database is configured and accessible (best-effort)
if [ -f artisan ]; then
  echo "[bootstrap] Running migrations (best-effort)..."
  php artisan migrate --force || echo "[bootstrap] Migrations skipped or failed (non-fatal)."
fi

# Start Laravel's development server
exec php artisan serve --host=0.0.0.0 --port=8000
