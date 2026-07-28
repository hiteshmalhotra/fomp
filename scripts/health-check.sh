#!/usr/bin/env bash
# Quick health check for all FOMP services
set -e

check() {
  local name=$1 url=$2
  if curl -sf "$url" > /dev/null 2>&1; then
    echo "  [OK]   $name"
  else
    echo "  [DOWN] $name  ($url)"
  fi
}

echo "=== FOMP Health Check ==="
echo ""
echo "Infrastructure:"
docker exec fomp-postgres pg_isready -U postgres > /dev/null 2>&1 && echo "  [OK]   PostgreSQL" || echo "  [DOWN] PostgreSQL"
docker exec fomp-mongodb mongosh --eval "db.adminCommand('ping')" --quiet > /dev/null 2>&1 && echo "  [OK]   MongoDB" || echo "  [DOWN] MongoDB"
docker exec fomp-redis redis-cli ping > /dev/null 2>&1 && echo "  [OK]   Redis" || echo "  [DOWN] Redis"
docker exec fomp-kafka kafka-broker-api-versions --bootstrap-server localhost:9092 > /dev/null 2>&1 && echo "  [OK]   Kafka" || echo "  [DOWN] Kafka"

echo ""
echo "Spring Boot Services:"
check "service-discovery" "http://localhost:8761/actuator/health"
check "config-server"     "http://localhost:8888/actuator/health"
check "api-gateway"       "http://localhost:8080/actuator/health"
check "user-service"      "http://localhost:8081/actuator/health"
check "store-service"     "http://localhost:8082/actuator/health"
check "notification-svc"  "http://localhost:8083/actuator/health"
check "kitchen-service"   "http://localhost:8084/actuator/health"
check "canteen-service"   "http://localhost:8085/actuator/health"
check "audit-service"     "http://localhost:8086/actuator/health"
check "account-service"   "http://localhost:8087/actuator/health"

echo ""
echo "Frontend:"
check "React dev server"  "http://localhost:3000"

echo ""
echo "Observability:"
check "Grafana"     "http://localhost:3001"
check "Prometheus"  "http://localhost:9090"
check "Zipkin"      "http://localhost:9411"
check "Kibana"      "http://localhost:5601"
