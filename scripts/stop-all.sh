#!/usr/bin/env bash
# Stop Docker infrastructure. Spring Boot processes must be stopped manually (Ctrl+C).
set -e

FOMP_ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> Stopping infrastructure containers..."
docker compose -f "$FOMP_ROOT/docker-compose.yml" down

echo "Done. Data volumes preserved. Use 'docker compose down -v' to destroy data."
