# ai-service — NLP Chatbot — Build Spec for Claude Code

## 1. Goal

New microservice `ai-service` (port 8088). Read-only NL chatbot.
User asks in plain English -> service queries store-service -> LLM
formats answer.

Fits existing FOMP microservices pattern (Eureka, Gateway, JWT, common-security).

---

## 2. Architecture

```
React Frontend (3000)
  -> Spring Cloud Gateway (8080) -> /api/v1/ai/**
      -> ai-service (8088)
          -> store-service (8082)  [internal REST call, JWT passthrough]
          -> LLM API (Claude API)  [external call]
```

Flow per query:
1. Frontend sends `{message: "how much rice left?"}` to `/api/v1/ai/chat`.
2. Gateway validates JWT -> injects X-User-Id, X-User-Role, X-Correlation-ID.
3. ai-service sends message + tool schema to Claude API.
4. Claude decides intent -> returns structured intent (e.g. `get_stock_level`, item=rice).
5. ai-service calls store-service internal API for real data.
6. ai-service sends data back to Claude -> gets natural language answer.
7. Return answer to frontend.

Two-pass LLM call (intent parse, then answer format). Keeps LLM from hallucinating numbers.

---

## 3. Package Structure (Java / Spring Boot 3.3.6)

```
ai-service/
├── src/main/java/com/fomp/ai/
│   ├── AiServiceApplication.java
│   ├── config/
│   │   ├── SecurityConfig.java          (reuse common-security JAR)
│   │   ├── RestClientConfig.java        (WebClient bean for store-service + Claude API)
│   │   └── ClaudeApiProperties.java     (@ConfigurationProperties: apiKey, model, baseUrl)
│   ├── controller/
│   │   └── ChatController.java          (POST /api/v1/ai/chat)
│   ├── dto/
│   │   ├── ChatRequest.java             (message: String)
│   │   ├── ChatResponse.java            (reply: String, intent: String)
│   │   ├── IntentResult.java            (intent, params Map<String,String>)
│   │   └── ApiResponse.java             (shared envelope, match existing services)
│   ├── service/
│   │   ├── ChatOrchestratorService.java (main flow: parse -> fetch -> format)
│   │   ├── IntentParserService.java     (calls Claude, extracts intent)
│   │   ├── StoreDataClient.java         (WebClient calls to store-service)
│   │   └── ClaudeClient.java            (raw Claude API wrapper)
│   ├── exception/
│   │   └── GlobalExceptionHandler.java  (match existing error format)
│   └── intent/
│       └── SupportedIntents.java        (enum: GET_STOCK_LEVEL, GET_LOW_STOCK_ITEMS,
│                                          GET_PENDING_PO, GET_RECENT_LEDGER)
├── src/main/resources/
│   └── application.yml
├── src/test/java/com/fomp/ai/...
├── pom.xml
└── Dockerfile
```

---

## 4. API Endpoint

### POST /api/v1/ai/chat

**Request:**
```json
{ "message": "how much rice do we have left?" }
```

**Response (200):**
```json
{
  "success": true,
  "data": {
    "reply": "You currently have 42 kg of rice in stock.",
    "intent": "GET_STOCK_LEVEL"
  },
  "message": "OK",
  "timestamp": "2026-07-25T10:00:00Z"
}
```

**Error (400/502):** use existing standard error envelope
(`timestamp, status, error, message, path, correlationId`).

Auth: JWT required, same as all other services. Role: any authenticated role (read-only, filtered by role via existing store-service RBAC — pass through JWT/X-User-Role, don't bypass).

---

## 5. Gateway Change

Add route in api-gateway config:
```
/api/v1/ai/** -> ai-service (Eureka: AI-SERVICE)
```
Register `ai-service` in Eureka same as other services (application.yml eureka client block, copy from kitchen-service).

---

## 6. Supported Intents (v1 scope — keep small)

| Intent | Maps to store-service endpoint | Example question |
|---|---|---|
| GET_STOCK_LEVEL | GET /api/v1/store/items/{id}/stock | "how much rice left?" |
| GET_LOW_STOCK_ITEMS | GET /api/v1/store/items?lowStock=true | "what's running low?" |
| GET_PENDING_PO | GET /api/v1/store/purchase-orders?status=PENDING | "any pending purchase orders?" |
| GET_RECENT_LEDGER | GET /api/v1/store/ledger?limit=10 | "show recent stock movements" |

Unsupported intent -> reply: "I can't help with that yet. I can answer questions about stock levels, low stock, pending POs, and recent ledger entries." Do NOT let LLM free-answer outside these — prevents hallucination.

---

## 7. Claude API Call Pattern (Java)

Use `java.net.http.HttpClient` or WebClient, POST to `https://api.anthropic.com/v1/messages`.
Two calls:

**Call 1 — Intent extraction** (system prompt constrains to enum + JSON-only output):
```
System: You are an intent classifier for a canteen inventory chatbot.
Valid intents: GET_STOCK_LEVEL, GET_LOW_STOCK_ITEMS, GET_PENDING_PO, GET_RECENT_LEDGER, UNKNOWN.
Extract intent + params (e.g. item name) from user message.
Respond ONLY with JSON: {"intent": "...", "params": {...}}
```

**Call 2 — Answer formatting** (after real data fetched):
```
System: You are a helpful canteen assistant. Given this JSON data, answer
the user's original question in one short, friendly sentence. Do not
invent numbers not present in the data.
```

Store API key in Spring Cloud Config (externalized secret), never hardcoded. Model: claude-sonnet-4-6 (per project's Anthropic API pattern), max_tokens: 300.

---

## 8. Frontend Changes (React + TypeScript + Ant Design 5.x + Zustand)

```
frontend/src/
├── api/
│   └── aiApi.ts               (axios call to /api/v1/ai/chat, reuse existing axios instance)
├── components/
│   └── ChatWidget/
│       ├── ChatWidget.tsx     (floating button + drawer, Ant Design Drawer + List)
│       ├── ChatMessage.tsx
│       └── ChatWidget.module.css
├── store/
│   └── useChatStore.ts        (Zustand: messages[], sendMessage(), loading)
```

Mount `<ChatWidget />` in main layout (visible on all authenticated pages).
Reuse existing Axios instance with JWT interceptor — no new auth logic needed.

UI: floating chat icon bottom-right -> Ant Design `Drawer` -> message list + input box. Simple, no streaming needed for v1.

---

## 9. Claude Code Build Prompt

Use this prompt verbatim in Claude Code, in repo root:

```
Build ai-service: a new Spring Boot 3.3.6 microservice for the FOMP project,
following the exact patterns of kitchen-service (package structure, JWT
validation via common-security JAR, Eureka registration, Spring Cloud
Config, standard ApiResponse envelope, GlobalExceptionHandler format).

Requirements:
1. New module `ai-service` on port 8088, registered in Eureka.
2. POST /api/v1/ai/chat endpoint per spec in ai-service-chatbot-spec.md.
3. Two-step Claude API integration: intent classification, then answer
   formatting. Use java.net.http.HttpClient, no SDK dependency.
4. WebClient-based internal calls to store-service for read-only data
   (stock levels, low stock items, pending POs, recent ledger) —
   forward the incoming JWT/X-User-* headers on the downstream call.
5. Support exactly 4 intents (see spec table). Unknown intent returns a
   fixed fallback message — never let the LLM answer outside scope.
6. Add gateway route /api/v1/ai/** -> ai-service in api-gateway config.
7. Add frontend ChatWidget (React + TS + Ant Design + Zustand) per spec
   section 8, mounted globally in the authenticated layout.
8. Write unit tests for IntentParserService and ChatOrchestratorService
   with mocked Claude/store-service responses.
9. Add Dockerfile matching other services' Dockerfile pattern.

Read existing kitchen-service and store-service code first to match
conventions exactly before writing new code.
```

---

## 10. Order of Implementation

1. Scaffold ai-service module (pom.xml, application.yml, Eureka client) — copy kitchen-service skeleton.
2. Build ClaudeClient (raw HTTP call, no business logic).
3. Build IntentParserService (call 1) + unit test with mocked HTTP response.
4. Build StoreDataClient (WebClient calls to store-service, JWT passthrough).
5. Build ChatOrchestratorService wiring parse -> fetch -> format.
6. Build ChatController + GlobalExceptionHandler.
7. Add gateway route + Eureka registration, test end-to-end via Postman.
8. Build frontend ChatWidget, wire to /api/v1/ai/chat.
9. Manual QA: ask all 4 supported intents + 1 unsupported question.
10. Resume bullet: "Designed and built an AI-powered chatbot microservice (Spring Boot, Claude API, WebClient) integrated into a 7-service Spring Cloud microservices platform, enabling natural-language inventory queries with zero hallucinated data via a constrained two-pass LLM pipeline."
