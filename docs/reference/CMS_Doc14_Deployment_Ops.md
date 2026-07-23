**CANTEEN MANAGEMENT SYSTEM (CMS)**

**DEPLOYMENT & OPERATIONS GUIDE**

Document No: CMS-DOG-014

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026     CMS DevOps Team    Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. ENVIRONMENT OVERVIEW**

**1.1 Environment Strategy**

CMS uses a three-tier environment strategy: Development (local), Staging
(shared test), and Production. Each environment is fully containerized.
All environments use identical Docker images --- only configuration
differs (injected via Spring Cloud Config profiles).

  ----------------- ------------------ --------------- -----------------------------
   **Environment**     **Purpose**        **Infra**              **Notes**

   **Development**   Local developer   Docker Compose    Each developer runs full
                     machine. Feature      (local)      stack locally. MailHog for
                     development and                   email. Hot reload via Spring
                     unit/integration                            DevTools.
                         testing.                      

     **Staging**    Shared environment Docker Compose   Deployed on every merge to
                       for QA, API        on shared       main branch. Test data
                         testing,        server (or    seeded. Accessible to QA team
                       performance       Kubernetes         and business users.
                      testing, UAT.      namespace)    

   **Production**    Live system for     Kubernetes       2 replicas per service.
                         business       (recommended)  Managed DB services. ELK for
                       operations.     or Docker Swarm    logging. PagerDuty for
                                                       alerting. mTLS future phase.
  ----------------- ------------------ --------------- -----------------------------

**1.2 Port Allocation Reference**

  -------------------------- ----------- -----------------------------------
         **Service**          **Port**                **Notes**

      **React Frontend**        3000     Dev only. Nginx serves static files
                                            in production (port 80/443).

   **Spring Cloud Gateway**     8080       Single entry point for all API
                                          traffic. Exposed externally only.

      **Eureka Server**         8761      Service registry. Internal only.
                                         /eureka web UI for dev visibility.

      **Config Server**         8888      Serves config to all services at
                                               startup. Internal only.

       **user-service**         8081     Internal only. Accessible only via
                                                      gateway.

      **store-service**         8082               Internal only.

   **notification-service**     8083        Internal only. No public API
                                                   (event-driven).

     **kitchen-service**        8084               Internal only.

     **canteen-service**        8085               Internal only.

      **audit-service**         8086               Internal only.

     **account-service**        8087         PLANNED. Not yet deployed.

   **PostgreSQL (userdb)**      5432      Internal only. Port varies per DB
                                           in Docker Compose (5432-5435).

   **PostgreSQL (storedb)**     5433               Internal only.

  **PostgreSQL (kitchendb)**    5434               Internal only.

  **PostgreSQL (canteendb)**    5435               Internal only.

         **MongoDB**            27017              Internal only.

          **Redis**             6379               Internal only.

          **Kafka**             9092      Internal only (broker). 9093 for
                                             external in dev if needed.

        **Zookeeper**           2181               Internal only.

     **MailHog (dev SMTP     8025 (SMTP)    Dev only. View sent emails at
           mock)**           / 8026 (UI)       http://localhost:8026.
  -------------------------- ----------- -----------------------------------

**2. LOCAL DEVELOPMENT SETUP**

**2.1 Prerequisites**

  ---------------- ---------------- --------------------------------
      **Tool**       **Version**               **Notes**

      **Docker          24.x+         Required for Docker Compose.
     Desktop**                            Allocate ≥ 8GB RAM.

    **Java JDK**       17 (LTS)     Eclipse Temurin or OpenJDK. Set
                                               JAVA_HOME.

     **Maven**          3.9.x        For building service JARs. Or
                                    use IntelliJ\'s embedded Maven.

    **Node.js**        18.x LTS     For React frontend. Use nvm for
                                          version management.

      **Git**           Latest             For cloning repos.

  **IntelliJ IDEA       Latest          IDE. Spring Boot plugin
    / VS Code**                        recommended for IntelliJ.
  ---------------- ---------------- --------------------------------

**2.2 Step-by-Step Local Setup**

+-----------------------------------------------------------------+
| \# Step 1: Clone all repositories                               |
|                                                                 |
| git clone https://github.com/cms-org/cms-parent.git             |
|                                                                 |
| git clone https://github.com/cms-org/cms-frontend.git           |
|                                                                 |
| git clone https://github.com/cms-org/cms-config.git \# Config   |
| repo (private)                                                  |
|                                                                 |
| \# Step 2: Start infrastructure services first                  |
|                                                                 |
| cd cms-parent                                                   |
|                                                                 |
| docker-compose up -d postgres-userdb postgres-storedb           |
| postgres-kitchendb \\                                           |
|                                                                 |
| postgres-canteendb mongodb redis kafka zookeeper mailhog        |
|                                                                 |
| \# Wait \~30 seconds for infrastructure to be healthy           |
|                                                                 |
| docker-compose ps \# Verify all containers are \'healthy\'      |
|                                                                 |
| \# Step 3: Start Spring Cloud infrastructure                    |
|                                                                 |
| docker-compose up -d eureka-server                              |
|                                                                 |
| \# Wait for Eureka to be healthy (check http://localhost:8761)  |
|                                                                 |
| docker-compose up -d config-server                              |
|                                                                 |
| \# Wait for Config Server:                                      |
| http://localhost:8888/actuator/health                           |
|                                                                 |
| \# Step 4: Build all services                                   |
|                                                                 |
| mvn clean package -DskipTests                                   |
|                                                                 |
| \# Step 5: Start all application services                       |
|                                                                 |
| docker-compose up -d user-service store-service                 |
| notification-service \\                                         |
|                                                                 |
| kitchen-service canteen-service audit-service gateway           |
|                                                                 |
| \# Step 6: Verify all services registered in Eureka             |
|                                                                 |
| \# Open: http://localhost:8761                                  |
|                                                                 |
| \# Expected: USER-SERVICE, STORE-SERVICE, KITCHEN-SERVICE,      |
|                                                                 |
| \# CANTEEN-SERVICE, NOTIFICATION-SERVICE, AUDIT-SERVICE,        |
| GATEWAY                                                         |
|                                                                 |
| \# Step 7: Start React frontend                                 |
|                                                                 |
| cd cms-frontend                                                 |
|                                                                 |
| npm install                                                     |
|                                                                 |
| npm run dev \# Starts on http://localhost:3000                  |
|                                                                 |
| \# Step 8: Verify health                                        |
|                                                                 |
| curl http://localhost:8080/actuator/health                      |
|                                                                 |
| \# Expected: {\"status\": \"UP\"}                               |
|                                                                 |
| \# Default admin credentials (seeded by V1 migration):          |
|                                                                 |
| \# Email: admin@cms.org \| Password: Admin@123                  |
|                                                                 |
| \# OTP delivered to MailHog: http://localhost:8026              |
+-----------------------------------------------------------------+

**2.3 Docker Compose File Structure**

+-----------------------------------------------------------------+
| cms-parent/                                                     |
|                                                                 |
| ├── docker-compose.yml ← Main compose file (all services)       |
|                                                                 |
| ├── docker-compose.override.yml ← Dev overrides (volume mounts, |
| debug ports)                                                    |
|                                                                 |
| ├── .env.example ← Template for .env file (git-ignored)         |
|                                                                 |
| ├── .env ← Actual secrets (NOT committed to git)                |
|                                                                 |
| │ Contains: POSTGRES_PASSWORD, REDIS_PASSWORD,                  |
|                                                                 |
| │ JWT_SECRET (for local dev only --- unencrypted)               |
|                                                                 |
| └── services/                                                   |
|                                                                 |
| ├── user-service/Dockerfile                                     |
|                                                                 |
| ├── store-service/Dockerfile                                    |
|                                                                 |
| └── \... (one Dockerfile per service)                           |
|                                                                 |
| \# Sample Dockerfile (multi-stage build):                       |
|                                                                 |
| FROM maven:3.9-eclipse-temurin-17 AS build                      |
|                                                                 |
| WORKDIR /app                                                    |
|                                                                 |
| COPY pom.xml .                                                  |
|                                                                 |
| RUN mvn dependency:go-offline                                   |
|                                                                 |
| COPY src/ src/                                                  |
|                                                                 |
| RUN mvn package -DskipTests                                     |
|                                                                 |
| FROM eclipse-temurin:17-jre-alpine AS runtime                   |
|                                                                 |
| RUN addgroup -S cms && adduser -S cms -G cms                    |
|                                                                 |
| USER cms \# Non-root user                                       |
|                                                                 |
| WORKDIR /app                                                    |
|                                                                 |
| COPY \--from=build /app/target/\*.jar app.jar                   |
|                                                                 |
| EXPOSE 8081                                                     |
|                                                                 |
| ENTRYPOINT \[\"java\",\"-jar\",\"app.jar\"\]                    |
+-----------------------------------------------------------------+

**3. CI/CD PIPELINE**

**3.1 Pipeline Overview**

CMS uses a GitHub Actions-based CI/CD pipeline. Each microservice has
its own workflow file. The pipeline enforces code quality gates before
any artifact is built or deployed.

+---------------------------------------------------------------------+
| Developer Push / PR                                                 |
|                                                                     |
| │                                                                   |
|                                                                     |
| ▼                                                                   |
|                                                                     |
| ┌─────────────────────────────────────────────────────────────────┐ |
|                                                                     |
| │ CI PIPELINE (GitHub Actions) │                                    |
|                                                                     |
| │ │                                                                 |
|                                                                     |
| │ 1. Checkout code │                                                |
|                                                                     |
| │ 2. Set up JDK 17 │                                                |
|                                                                     |
| │ 3. Maven: compile + unit tests (mvn test) │                       |
|                                                                     |
| │ └─ JaCoCo coverage report: FAIL if \< 80% line coverage │         |
|                                                                     |
| │ 4. Maven: integration tests (mvn verify -P integration) │         |
|                                                                     |
| │ └─ Testcontainers: spins up real PG + Redis + Kafka │             |
|                                                                     |
| │ 5. OWASP Dependency Check (mvn dependency-check:check) │          |
|                                                                     |
| │ └─ FAIL if any HIGH/CRITICAL CVE found │                          |
|                                                                     |
| │ 6. Build Docker image (docker build) │                            |
|                                                                     |
| │ 7. Push image to container registry (ghcr.io/cms-org/\...) │      |
|                                                                     |
| │ 8. Deploy to STAGING (docker-compose pull + up -d) │              |
|                                                                     |
| │ 9. Run smoke tests (curl health endpoints) │                      |
|                                                                     |
| │ 10. Run API test suite (REST Assured / MockMvc) │                 |
|                                                                     |
| │ 11. Slack/email notification: PASS or FAIL │                      |
|                                                                     |
| └─────────────────────────────────────────────────────────────────┘ |
|                                                                     |
| │ (on tag: v\*.\*.\* --- production release)                        |
|                                                                     |
| ▼                                                                   |
|                                                                     |
| ┌─────────────────────────────────────────────────────────────────┐ |
|                                                                     |
| │ CD PIPELINE (Production Deploy) │                                 |
|                                                                     |
| │ │                                                                 |
|                                                                     |
| │ 1. Require manual approval (GitHub Environments protection) │     |
|                                                                     |
| │ 2. Pull approved image tag from registry │                        |
|                                                                     |
| │ 3. Rolling update (Kubernetes: kubectl rollout or │               |
|                                                                     |
| │ Docker Swarm: docker service update) │                            |
|                                                                     |
| │ 4. Health check: wait for new pods to be Running + Ready │        |
|                                                                     |
| │ 5. Smoke test: curl /actuator/health on all services │            |
|                                                                     |
| │ 6. Tag deployment in monitoring (Grafana annotation) │            |
|                                                                     |
| └─────────────────────────────────────────────────────────────────┘ |
+---------------------------------------------------------------------+

**3.2 GitHub Actions Workflow (user-service)**

+-----------------------------------------------------------------+
| \# .github/workflows/user-service.yml                           |
|                                                                 |
| name: user-service CI/CD                                        |
|                                                                 |
| on:                                                             |
|                                                                 |
| push:                                                           |
|                                                                 |
| paths: \[\'user-service/\*\*\', \'common-security/\*\*\'\]      |
|                                                                 |
| branches: \[main, develop\]                                     |
|                                                                 |
| pull_request:                                                   |
|                                                                 |
| paths: \[\'user-service/\*\*\'\]                                |
|                                                                 |
| jobs:                                                           |
|                                                                 |
| build-and-test:                                                 |
|                                                                 |
| runs-on: ubuntu-latest                                          |
|                                                                 |
| steps:                                                          |
|                                                                 |
| \- uses: actions/checkout@v4                                    |
|                                                                 |
| \- uses: actions/setup-java@v4                                  |
|                                                                 |
| with: { java-version: \'17\', distribution: \'temurin\' }       |
|                                                                 |
| \- name: Unit Tests                                             |
|                                                                 |
| run: mvn test -pl user-service,common-security                  |
|                                                                 |
| \- name: Integration Tests                                      |
|                                                                 |
| run: mvn verify -P integration -pl user-service                 |
|                                                                 |
| \- name: Coverage Check                                         |
|                                                                 |
| run: mvn jacoco:check -pl user-service                          |
|                                                                 |
| \- name: OWASP Dependency Check                                 |
|                                                                 |
| run: mvn dependency-check:check                                 |
|                                                                 |
| \- name: Build Docker Image                                     |
|                                                                 |
| run: \|                                                         |
|                                                                 |
| docker build -t ghcr.io/cms-org/user-service:\${{ github.sha }} |
| \\                                                              |
|                                                                 |
| -f user-service/Dockerfile .                                    |
|                                                                 |
| docker push ghcr.io/cms-org/user-service:\${{ github.sha }}     |
|                                                                 |
| deploy-staging:                                                 |
|                                                                 |
| needs: build-and-test                                           |
|                                                                 |
| if: github.ref == \'refs/heads/main\'                           |
|                                                                 |
| runs-on: ubuntu-latest                                          |
|                                                                 |
| environment: staging                                            |
|                                                                 |
| steps:                                                          |
|                                                                 |
| \- name: Deploy to Staging                                      |
|                                                                 |
| run: \|                                                         |
|                                                                 |
| ssh \${{ secrets.STAGING_HOST }} \\                             |
|                                                                 |
| \'docker-compose pull user-service && docker-compose up -d      |
| user-service\'                                                  |
|                                                                 |
| \- name: Smoke Test                                             |
|                                                                 |
| run: \|                                                         |
|                                                                 |
| sleep 30                                                        |
|                                                                 |
| curl -f http://\${{ secrets.STAGING_HOST                        |
| }}:8080/actuator/health                                         |
+-----------------------------------------------------------------+

**4. MONITORING & ALERTING**

**4.1 Health Check Endpoints**

  ---------------------- ---------------- ----------------------------------------------------------------------------------------------------
       **Endpoint**        **Service**                                           **Expected Response**

   GET /actuator/health    All services                                                 HTTP 200
                                           {\"status\":\"UP\",\"components\":{\"db\":{\"status\":\"UP\"},\"redis\":{\"status\":\"UP\"},\...}}

    GET /actuator/info     All services                   HTTP 200 {\"app\":{\"name\":\"user-service\",\"version\":\"1.0.0\"}}

  GET /actuator/metrics    All services                    HTTP 200. Exposes JVM memory, HikariCP pool, HTTP request metrics.
                            (internal)    

           GET             All services                  HTTP 200. Prometheus scrape endpoint (if micrometer-prometheus added).
   /actuator/prometheus     (internal)    
  ---------------------- ---------------- ----------------------------------------------------------------------------------------------------

**4.2 Logging Architecture**

All services output structured JSON logs using Logback with Logstash
encoder. Logs are collected by Filebeat, sent to Logstash, indexed in
Elasticsearch, and visualized in Kibana (ELK Stack).

+--------------------------------------------------------------------------------------------------------+
| \# logback-spring.xml (all services)                                                                   |
|                                                                                                        |
| \<configuration\>                                                                                      |
|                                                                                                        |
| \<appender name=\"JSON_CONSOLE\" class=\"ch.qos.logback.core.ConsoleAppender\"\>                       |
|                                                                                                        |
| \<encoder class=\"net.logstash.logback.encoder.LogstashEncoder\"\>                                     |
|                                                                                                        |
| \<customFields\>{\"service\":\"user-service\",\"env\":\"\${spring.profiles.active}\"}\</customFields\> |
|                                                                                                        |
| \</encoder\>                                                                                           |
|                                                                                                        |
| \</appender\>                                                                                          |
|                                                                                                        |
| \<root level=\"INFO\"\>                                                                                |
|                                                                                                        |
| \<appender-ref ref=\"JSON_CONSOLE\" /\>                                                                |
|                                                                                                        |
| \</root\>                                                                                              |
|                                                                                                        |
| \</configuration\>                                                                                     |
|                                                                                                        |
| \# Sample log output (JSON):                                                                           |
|                                                                                                        |
| {                                                                                                      |
|                                                                                                        |
| \"timestamp\": \"2026-06-15T10:30:00.123Z\",                                                           |
|                                                                                                        |
| \"level\": \"INFO\",                                                                                   |
|                                                                                                        |
| \"logger\": \"com.cms.user.service.AuthService\",                                                      |
|                                                                                                        |
| \"message\": \"OTP generated for user\",                                                               |
|                                                                                                        |
| \"service\": \"user-service\",                                                                         |
|                                                                                                        |
| \"env\": \"production\",                                                                               |
|                                                                                                        |
| \"correlationId\": \"550e8400-e29b-41d4-a716-446655440000\",                                           |
|                                                                                                        |
| \"userId\": \"660e8400-e29b-41d4-a716-446655440001\"                                                   |
|                                                                                                        |
| }                                                                                                      |
|                                                                                                        |
| \# Kibana dashboards:                                                                                  |
|                                                                                                        |
| \# 1. Request rate per service (last 1h, 24h)                                                          |
|                                                                                                        |
| \# 2. Error rate (HTTP 4xx, 5xx) per service                                                           |
|                                                                                                        |
| \# 3. Slow requests (duration \> 1s)                                                                   |
|                                                                                                        |
| \# 4. Authentication failures by IP                                                                    |
|                                                                                                        |
| \# 5. Kafka consumer lag per topic                                                                     |
+--------------------------------------------------------------------------------------------------------+

**4.3 Key Metrics to Monitor**

  ---------------- -------------------------- --------------------------------
     **Metric**            **Source**               **Alert Threshold**

    **HTTP Error    Spring Actuator / Nginx      Alert if \> 1% of requests
    Rate (5xx)**                                 return 5xx over 5 minutes

   **API Response     Spring Actuator / k6       Alert if P95 \> 1000ms (2×
     Time P95**                                        normal target)

     **HikariCP     Spring Actuator metrics   Alert if pool usage \> 80% (8/10
  Connection Pool                                    connections busy)
      Usage**                                 

     **JVM Heap         Spring Actuator       Alert if heap \> 80% of max heap
      Usage**       /metrics/jvm.memory.used               (-Xmx)

  **Kafka Consumer Kafka metrics / Confluent   Alert if consumer lag \> 1000
       Lag**             Control Center            messages on any topic

   **Redis Memory      Redis INFO memory       Alert if used_memory \> 80% of
      Usage**                                            maxmemory

    **PostgreSQL        pg_stat_activity       Alert if active connections \>
       Active                                      80% of max_connections
   Connections**                              

   **Disk Usage**    Node Exporter / Docker    Alert if disk \> 80% on any DB
                             stats                         volume

  **Service Health      Actuator /health        Alert if any service returns
      Check**                                    non-200 for \> 30 seconds
  ---------------- -------------------------- --------------------------------

**5. BACKUP & DISASTER RECOVERY**

**5.1 Backup Schedule**

  ------------------ ------------- --------------- -----------------------------
    **Component**     **Method**    **Frequency**     **Retention & Storage**

  **PostgreSQL (all     pg_dump     Full: every 4       30 days. Stored on
       4 DBs)**      (full) + WAL    hours. WAL:   S3-compatible object storage
                       streaming     continuous.       (encrypted at rest).

      **MongoDB       mongodump +   Full: every 6   30 days. S3 object storage.
   (notificationdb,  oplog backup   hours. Oplog:  
      auditdb)**                     continuous.   

      **Redis**           RDB       RDB: every 15      7 days. Redis data is
                      snapshot +    minutes. AOF:     semi-ephemeral. RPO = 1
                          AOF       every second.        second with AOF.

  **Docker Volumes**    Volume     Daily snapshot. 7 days. For quick recovery of
                       snapshot                           non-DB volumes.
                        (cloud                     
                       provider)                   

       **Config       Git remote     Continuous      Indefinite. GitHub is the
  Repository (Git)**   (GitHub)    (every commit).  source of truth for config.

    **Application      Container   Every CI build  Last 30 image tags retained.
   Docker Images**     registry     pushes a new   
                       (ghcr.io)       image.      
  ------------------ ------------- --------------- -----------------------------

**5.2 Recovery Objectives**

  ---------------- ------------------------ ------------------------
    **Scenario**   **RPO (Max Data Loss)**    **RTO (Max Recovery
                                                    Time)**

      **Single         0 --- stateless,     \< 2 minutes (container
    microservice    restarts automatically     restart / rolling
     failure**                                      update)

  **PostgreSQL DB      \< 4 hours (last     \< 2 hours (restore from
  failure (single  pg_dump) with WAL replay   backup + WAL replay)
       DB)**                                

      **Redis      \< 1 second (AOF) or 15  \< 15 minutes (start new
     failure**          minutes (RDB)         Redis instance, load
                                                      RDB)

   **Kafka broker  0 (replicated topics, 3    \< 5 minutes (Kafka
     failure**         brokers in prod)        elects new leader
                                                 automatically)

       **Full        \< 4 hours (last DB    \< 4 hours (restore all
    environment            backup)           services from backup)
   failure (DR)**                           
  ---------------- ------------------------ ------------------------

**5.3 Database Restore Runbook**

+-----------------------------------------------------------------+
| \# PostgreSQL point-in-time restore (userdb example):           |
|                                                                 |
| \# Step 1: Stop user-service to prevent writes during restore   |
|                                                                 |
| docker-compose stop user-service                                |
|                                                                 |
| \# Step 2: Create new PostgreSQL container from backup          |
|                                                                 |
| docker run -d \--name postgres-userdb-restore \\                |
|                                                                 |
| -e POSTGRES_PASSWORD=\$PG_PASSWORD \\                           |
|                                                                 |
| -v /backup/userdb_20260615_0400.dump:/backup.dump \\            |
|                                                                 |
| postgres:16                                                     |
|                                                                 |
| \# Step 3: Restore the dump                                     |
|                                                                 |
| docker exec postgres-userdb-restore \\                          |
|                                                                 |
| pg_restore -U cms_user -d userdb /backup.dump                   |
|                                                                 |
| \# Step 4: Apply WAL files to reach desired point-in-time       |
|                                                                 |
| \# (See PostgreSQL PITR documentation for WAL replay            |
| configuration)                                                  |
|                                                                 |
| \# Step 5: Rename restored container to replace original        |
|                                                                 |
| docker stop postgres-userdb                                     |
|                                                                 |
| docker rename postgres-userdb-restore postgres-userdb           |
|                                                                 |
| \# Step 6: Restart user-service                                 |
|                                                                 |
| docker-compose start user-service                               |
|                                                                 |
| \# Step 7: Verify data integrity                                |
|                                                                 |
| curl http://localhost:8080/actuator/health                      |
|                                                                 |
| docker exec postgres-userdb psql -U cms_user -d userdb -c       |
| \'SELECT COUNT(\*) FROM users;\'                                |
+-----------------------------------------------------------------+

**6. OPERATIONS RUNBOOKS**

**6.1 Service Restart Procedure**

+-----------------------------------------------------------------+
| \# Restart a single service (zero-downtime rolling restart in   |
| production):                                                    |
|                                                                 |
| \# Kubernetes:                                                  |
|                                                                 |
| kubectl rollout restart deployment/user-service -n cms-prod     |
|                                                                 |
| kubectl rollout status deployment/user-service -n cms-prod      |
|                                                                 |
| \# Docker Compose (staging/dev):                                |
|                                                                 |
| docker-compose restart user-service                             |
|                                                                 |
| docker-compose logs -f user-service \# Monitor startup          |
|                                                                 |
| \# Verify service is healthy and registered in Eureka:          |
|                                                                 |
| curl http://localhost:8761/eureka/apps/USER-SERVICE             |
|                                                                 |
| curl http://localhost:8080/actuator/health                      |
+-----------------------------------------------------------------+

**6.2 Force-Logout a User (Security Incident Response)**

+-----------------------------------------------------------------+
| \# Option 1: Via Admin API (preferred --- requires ROLE_ADMIN   |
| JWT)                                                            |
|                                                                 |
| PATCH /api/v1/users/{userId}/force-logout                       |
|                                                                 |
| Authorization: Bearer \<admin_access_token\>                    |
|                                                                 |
| \# This sets Redis key: blacklist:user:{userId} with TTL = 7    |
| days                                                            |
|                                                                 |
| \# All existing access tokens for this user will be rejected by |
| gateway.                                                        |
|                                                                 |
| \# Option 2: Direct Redis intervention (emergency --- requires  |
| Redis access)                                                   |
|                                                                 |
| redis-cli -h redis -p 6379                                      |
|                                                                 |
| SET blacklist:user:{userId} force-logout EX 604800              |
|                                                                 |
| \# Verify:                                                      |
|                                                                 |
| EXISTS blacklist:user:{userId} \# Should return 1               |
+-----------------------------------------------------------------+

**6.3 Viewing Audit Logs for an Incident**

+-----------------------------------------------------------------+
| \# Via Admin API --- find all events for a specific Purchase    |
| Order:                                                          |
|                                                                 |
| GET /api/v1/audit/logs/entity/PURCHASE_ORDER/{poId}             |
|                                                                 |
| Authorization: Bearer \<admin_token\>                           |
|                                                                 |
| \# Find all actions by a specific user (last 7 days):           |
|                                                                 |
| GET                                                             |
| /api/v1/audit/logs/user/{userId}?from=2026-06-08&to=2026-06-15  |
|                                                                 |
| \# Via MongoDB direct query (emergency --- read-only access):   |
|                                                                 |
| mongo auditdb                                                   |
|                                                                 |
| db.audit_logs.find({                                            |
|                                                                 |
| entityId: \'{poId}\',                                           |
|                                                                 |
| entityType: \'PURCHASE_ORDER\'                                  |
|                                                                 |
| }).sort({createdAt: -1}).pretty()                               |
|                                                                 |
| \# Full trace by correlationId:                                 |
|                                                                 |
| db.audit_logs.find({correlationId:                              |
| \'550e8400-e29b-41d4-a716-446655440000\'})                      |
+-----------------------------------------------------------------+

**6.4 Clearing Rate Limit (User Locked Out After Testing)**

+-----------------------------------------------------------------+
| \# If a tester or admin is accidentally rate-limited:           |
|                                                                 |
| redis-cli -h redis -p 6379                                      |
|                                                                 |
| \# Clear login rate limit for an IP:                            |
|                                                                 |
| DEL rate:login:192.168.1.100                                    |
|                                                                 |
| \# Clear OTP rate limit for an email:                           |
|                                                                 |
| DEL rate:otp:admin@cms.org                                      |
|                                                                 |
| \# Clear general API rate limit for a user:                     |
|                                                                 |
| DEL rate:api:550e8400-e29b-41d4-a716-446655440000               |
|                                                                 |
| \# Note: Keys auto-expire (60s or 300s), so this is only needed |
|                                                                 |
| \# during active testing to avoid waiting for window to reset.  |
+-----------------------------------------------------------------+

**6.5 Database Migration (Flyway)**

+-----------------------------------------------------------------+
| \# New migration files go in: src/main/resources/db/migration/  |
|                                                                 |
| \# Naming: V{n+1}\_\_{description}.sql (e.g.                    |
| V3\_\_add_supplier_rating.sql)                                  |
|                                                                 |
| \# Check migration status before deployment:                    |
|                                                                 |
| mvn flyway:info -pl user-service                                |
|                                                                 |
| \# Shows: Applied, Pending, Failed migrations per environment   |
|                                                                 |
| \# Apply pending migrations manually (if not auto-applied on    |
| startup):                                                       |
|                                                                 |
| mvn flyway:migrate -pl user-service                             |
|                                                                 |
| \# If a migration fails in production:                          |
|                                                                 |
| \# 1. Check flyway_schema_history table for FAILED state        |
|                                                                 |
| \# 2. Fix the SQL in the migration file (or write a repair      |
| script)                                                         |
|                                                                 |
| \# 3. Run: mvn flyway:repair (clears failed marker)             |
|                                                                 |
| \# 4. Re-run: mvn flyway:migrate                                |
|                                                                 |
| \# IMPORTANT: Never modify a migration file that has already    |
| been applied.                                                   |
|                                                                 |
| \# Write a new V{n+1} migration to reverse or change the        |
| previous one.                                                   |
+-----------------------------------------------------------------+

**7. PERFORMANCE TUNING & SCALING**

**7.1 JVM Tuning**

+-----------------------------------------------------------------+
| \# Recommended JVM flags for production (add to Dockerfile      |
| ENTRYPOINT):                                                    |
|                                                                 |
| ENTRYPOINT \[\"java\",                                          |
|                                                                 |
| \"-Xms256m\", \# Initial heap: 256MB                            |
|                                                                 |
| \"-Xmx512m\", \# Max heap: 512MB (tune per service load)        |
|                                                                 |
| \"-XX:+UseG1GC\", \# G1 GC for low-latency pauses               |
|                                                                 |
| \"-XX:MaxGCPauseMillis=100\",                                   |
|                                                                 |
| \"-XX:+HeapDumpOnOutOfMemoryError\",                            |
|                                                                 |
| \"-XX:HeapDumpPath=/tmp/heapdump.hprof\",                       |
|                                                                 |
| \"-Djava.security.egd=file:/dev/./urandom\", \# Faster          |
| SecureRandom                                                    |
|                                                                 |
| \"-jar\", \"app.jar\"\]                                         |
|                                                                 |
| \# For store-service (higher DB transaction volume):            |
|                                                                 |
| \# -Xms512m -Xmx1g                                              |
|                                                                 |
| \# For notification-service (mostly Kafka + email I/O):         |
|                                                                 |
| \# -Xms128m -Xmx256m                                            |
+-----------------------------------------------------------------+

**7.2 HikariCP Connection Pool Tuning**

+-----------------------------------------------------------------+
| \# application.yml (per service --- tune based on load testing  |
| results)                                                        |
|                                                                 |
| spring:                                                         |
|                                                                 |
| datasource:                                                     |
|                                                                 |
| hikari:                                                         |
|                                                                 |
| maximum-pool-size: 10 \# 10 connections per service instance    |
|                                                                 |
| minimum-idle: 2 \# Keep 2 warm                                  |
|                                                                 |
| connection-timeout: 30000 \# 30s wait for a connection          |
|                                                                 |
| idle-timeout: 600000 \# Release idle connections after 10 min   |
|                                                                 |
| max-lifetime: 1800000 \# Recycle connections every 30 min       |
|                                                                 |
| leak-detection-threshold: 60000 \# Log connections held \> 60s  |
|                                                                 |
| \# Production: Add PgBouncer between services and PostgreSQL.   |
|                                                                 |
| \# PgBouncer pools at transaction level --- allows 10 service   |
| connections                                                     |
|                                                                 |
| \# to share a smaller pool of actual PostgreSQL connections.    |
|                                                                 |
| \# PostgreSQL max_connections = 100 (shared across all          |
| services + PgBouncer)                                           |
+-----------------------------------------------------------------+

**7.3 Horizontal Scaling Guide**

  -------------------------- -------------- -----------------------------------
         **Service**            **Scale              **Scaling Notes**
                               Trigger**    

         **gateway**         CPU \> 70% or  Add replicas. Gateway is stateless
                              P95 \> 300ms   (JWT validation via Redis). Nginx
                                              load-balances across replicas.

       **user-service**      Login request    Stateless. Scale freely. Redis
                             rate \> 50/sec shared across instances for OTP and
                                                        blacklist.

      **store-service**      PO/GRN volume    Scale with PgBouncer in front.
                               high or DB      Ensure storedb PostgreSQL has
                                  pool              adequate resources.
                               saturation   

   **notification-service**  Kafka consumer Add instances. Kafka automatically
                              lag \> 1000      distributes partitions across
                                                consumers in same group-id.

      **audit-service**      Kafka consumer Same as notification-service. Each
                              lag \> 1000     consumer group gets independent
                                                          offset.

     **kitchen-service /      API response       Scale as needed. Both are
      canteen-service**      time \> 500ms              stateless.
  -------------------------- -------------- -----------------------------------

**7.4 Known Issues & Workarounds**

  --------------------- --------------------------------------------
     **Known Issue**          **Workaround / Resolution Plan**

  **account-service not  All account-related endpoints return 503.
      implemented**       Phase 2 deliverable. Budget tracking is
                                      manual for now.

     **Kafka events:     Consumers may process duplicate events on
      at-least-once     retry. notification-service deduplicates by
       delivery**        checking notification record for matching
                           referenceId + eventType before sending
                                           email.

   **Cross-DB user ID    Application-level validation (JWT ensures
     references not           user exists). Mitigate: periodic
      FK-enforced**        reconciliation job (Phase 2) to detect
                                    orphaned references.

       **Frontend       On page refresh, user is logged out (access
  localStorage not used     token lost from memory). Mitigation:
  (Zustand in-memory)**   auto-refresh via httpOnly cookie on page
                              load. Tracked as UX improvement.

    **No distributed       Correlation ID propagated manually in
         tracing              headers. Full distributed trace
  (Zipkin/Jaeger) yet**    visualization planned for Phase 2 with
                                Micrometer Tracing + Zipkin.
  --------------------- --------------------------------------------

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

  CMS DevOps Team      Solution     Project Sponsor     June 2026
                      Architect                      
  ---------------- ---------------- ---------------- ----------------
