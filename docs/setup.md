# Local Setup

## Prerequisites

| Tool | Version | Purpose |
|------|---------|---------|
| Java | 17 | Backend services |
| Maven | 3.9+ | Backend build |
| Node.js | 20+ | Frontend |
| npm | 10+ | Frontend packages |
| Docker Desktop | Latest | Infrastructure containers |
| IntelliJ IDEA | 2024+ | Backend IDE |
| VS Code | Latest | Workspace IDE |

## 1. Clone the Repositories

```bash
mkdir -p ~/fomp
cd ~/fomp

git clone https://github.com/hiteshmalhotra/fomp-backend.git backend
git clone https://github.com/hiteshmalhotra/fomp-frontend.git frontend
```

Or if you already have them locally, move them:
```bash
mv ~/IdeaProjects/fomp-backend  ~/fomp/backend
mv ~/VsProjects/fomp-frontend   ~/fomp/frontend
```

## 2. Configure Environment

```bash
cd ~/fomp
cp .env.example .env
# Edit .env — update MAIL_USERNAME / MAIL_PASSWORD with real credentials
```

## 3. Start Infrastructure

```bash
cd ~/fomp
docker compose up -d
```

Verify containers are running:
```bash
docker ps
./scripts/health-check.sh
```

## 4. Start Backend Services

Start in this order (wait ~10s between each group):

```bash
# Terminal 1 — Eureka
cd ~/fomp/backend/service-discovery
mvn spring-boot:run

# Terminal 2 — Config Server
cd ~/fomp/backend/config-server
mvn spring-boot:run

# Terminal 3 — API Gateway
cd ~/fomp/backend/api-gateway
mvn spring-boot:run

# Terminal 4 — User Service
cd ~/fomp/backend/user-service
mvn spring-boot:run

# Terminal 5+ — Remaining services
cd ~/fomp/backend/store-service && mvn spring-boot:run
cd ~/fomp/backend/kitchen-service && mvn spring-boot:run
cd ~/fomp/backend/canteen-service && mvn spring-boot:run
cd ~/fomp/backend/notification-service && mvn spring-boot:run
cd ~/fomp/backend/audit-service && mvn spring-boot:run
```

## 5. Start Frontend

```bash
cd ~/fomp/frontend
npm install
npm run dev
```

Open http://localhost:3000

## 6. Verify

Run health check:
```bash
~/fomp/scripts/health-check.sh
```

Default admin credentials (seeded by Flyway `V1__init_user_service.sql`):
- Email: value set in `.env` → `ADMIN_EMAIL`
- Password: check V1 migration for seed password

## Opening in IDEs

**VS Code** (workspace):
```bash
code ~/fomp/fomp.code-workspace
```

**IntelliJ IDEA** (backend only):
- Open → `~/fomp/backend/pom.xml` → Open as Project
