# Deployment

## Current Status

This project runs locally for development and portfolio demonstration. No cloud deployment is configured yet.

## Local Docker (Dev)

```bash
# Core infrastructure only
docker compose up -d

# Core + observability (ELK + Prometheus + Grafana + Zipkin)
docker compose -f docker-compose.yml -f docker-compose.monitoring.yml up -d

# Teardown (preserve data)
docker compose down

# Teardown (destroy all data)
docker compose down -v
```

## Building Docker Images for Services

Each Spring Boot service can be packaged as a Docker image:

```bash
cd ~/fomp/backend
mvn clean package -DskipTests

# Per service
docker build -t fomp/user-service:latest ./user-service
```

> No Dockerfile exists yet. Future work.

## Environment Variable Management

- `.env` at workspace root — used by docker compose
- `frontend/.env.development` — used by Vite dev server
- `frontend/.env.production` — used by Vite production build

For production, replace `.env` with secrets manager (AWS Secrets Manager, HashiCorp Vault, etc.).

## Planned Cloud Deployment (Roadmap)

| Component | Target |
|-----------|--------|
| Container orchestration | Kubernetes (EKS or GKE) |
| Backend images | Docker Hub or ECR |
| Frontend | Vercel or S3 + CloudFront |
| Database | AWS RDS (Postgres), Atlas (Mongo) |
| Redis | AWS ElastiCache |
| Kafka | Confluent Cloud |
| CI/CD | GitHub Actions |

## CI/CD (Planned)

```yaml
# .github/workflows/backend.yml
- mvn clean package -DskipTests
- docker build + push
- kubectl rollout restart

# .github/workflows/frontend.yml
- npm ci
- npm run build
- Deploy to Vercel / S3
```
