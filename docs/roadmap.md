# Roadmap

## Milestone 1 — Core Platform (Complete)

- [x] Microservices scaffold: service-discovery, config-server, api-gateway, common-security
- [x] user-service: registration, login, JWT auth, OTP password reset, role management
- [x] store-service: product catalog, inventory management
- [x] kitchen-service: meal preparation workflow
- [x] canteen-service: resident food ordering
- [x] notification-service: async email notifications via Kafka
- [x] audit-service: immutable event log via Kafka
- [x] React frontend: Admin Dashboard, authentication, basic CRUD screens
- [x] Docker Compose: full local infrastructure
- [x] Observability: ELK, Prometheus, Grafana, Zipkin

## Milestone 2 — Account Service & Financial Flows (Next)

- [ ] account-service: meal credit system, account balance, transaction history
- [ ] Frontend: account dashboard for residents and admins
- [ ] Kafka events: order-placed → account-service debit
- [ ] Reporting: monthly statement generation

## Milestone 3 — Production Readiness

- [ ] Dockerfiles for all Spring Boot services
- [ ] Docker Compose override for full service deployment
- [ ] GitHub Actions CI: backend (`mvn test`) + frontend (`npm run build`)
- [ ] Health checks on all actuator endpoints
- [ ] Graceful shutdown configuration
- [ ] Integration tests for critical flows (auth, ordering, inventory)

## Milestone 4 — Cloud Deployment

- [ ] Kubernetes manifests (Helm charts)
- [ ] AWS RDS (Postgres) + Atlas (MongoDB) migration
- [ ] Confluent Cloud migration
- [ ] Frontend deploy to Vercel
- [ ] Backend deploy to EKS
- [ ] Secrets via AWS Secrets Manager

## Milestone 5 — Advanced Features

- [ ] Meal scheduling: recurring weekly menu
- [ ] Dietary restrictions and allergen tracking
- [ ] Real-time order status (WebSocket or SSE)
- [ ] Report-service: cross-service analytics (CQRS read model)
- [ ] Mobile app (React Native)
- [ ] Role-specific dashboards with Recharts analytics
