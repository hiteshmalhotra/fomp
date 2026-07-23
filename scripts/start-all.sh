#!/usr/bin/env bash
# Start full FOMP stack: infrastructure → services (manual order)
set -e

FOMP_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BACKEND="$FOMP_ROOT/backend"

echo "==> Starting infrastructure (Docker)..."
docker compose -f "$FOMP_ROOT/docker-compose.yml" up -d

echo "==> Waiting 20s for Postgres / Kafka to be ready..."
sleep 20

echo ""
echo "Stack is up. Start Spring Boot services in this order:"
echo "  1. cd $BACKEND/service-discovery && mvn spring-boot:run"
echo "  2. cd $BACKEND/config-server     && mvn spring-boot:run"
echo "  3. cd $BACKEND/api-gateway       && mvn spring-boot:run"
echo "  4. cd $BACKEND/user-service      && mvn spring-boot:run"
echo "  5. Remaining services (store, kitchen, canteen, account, notification, audit)"
echo ""
echo "Frontend:"
echo "  cd $FOMP_ROOT/frontend && npm run dev"
