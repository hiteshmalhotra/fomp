# API Standards

## Base URL

All requests go through the API Gateway.

```
http://localhost:8080/api/{resource}
```

## Response Envelope

Every endpoint returns `ApiResponse<T>` from `common-security`:

```json
{
  "success": true,
  "data": { ... },
  "message": "Operation completed",
  "timestamp": "2026-07-23T10:30:00Z"
}
```

Error responses:
```json
{
  "success": false,
  "data": null,
  "message": "Validation failed: email must not be blank",
  "timestamp": "2026-07-23T10:30:00Z"
}
```

## Authentication

All protected endpoints require:
```
Authorization: Bearer <jwt-token>
```

JWT is issued by `POST /api/auth/login`. Tokens expire after a configured TTL and are blacklisted on logout.

## Pagination

All list endpoints are paginated. Query params:

| Param    | Default | Description        |
|----------|---------|--------------------|
| `page`   | 0       | Zero-indexed page  |
| `size`   | 10      | Items per page     |
| `sort`   | varies  | e.g. `createdAt,desc` |

Paginated response wraps Spring's `Page<T>`:
```json
{
  "success": true,
  "data": {
    "content": [...],
    "totalElements": 42,
    "totalPages": 5,
    "number": 0,
    "size": 10
  }
}
```

## Endpoint Map

### user-service (:8081)

| Method | Path | Auth | Purpose |
|--------|------|------|---------|
| POST | /api/auth/register | Public | Register (ROLE_USER) |
| POST | /api/auth/login | Public | Returns JWT |
| POST | /api/auth/logout | JWT | Blacklist token |
| POST | /api/auth/forgot-password | Public | Send OTP via email |
| POST | /api/auth/reset-password | Public | Validate OTP + reset |
| GET | /api/user/profile | All roles | Own profile |
| PATCH | /api/user/profile | All roles | Update own name |
| GET | /api/admin/users | ADMIN | Paginated user list |
| GET | /api/admin/users/count | ADMIN | Total / active / inactive |
| GET | /api/admin/users/{id} | ADMIN | Single user |
| POST | /api/admin/users/create | ADMIN | Create user with role |
| PATCH | /api/admin/users/{id}/role | ADMIN | Change role |
| PATCH | /api/admin/users/{id}/status | ADMIN | Toggle enabled |
| DELETE | /api/admin/users/{id} | ADMIN | Soft delete |
| GET | /api/admin/services/health | ADMIN | Aggregated health |

### store-service (:8082)

- `/api/store/**` — inventory, stock items, categories.

### kitchen-service (:8084)

- `/api/kitchen/**` — meal preparation, kitchen orders.

### canteen-service (:8085)

- `/api/canteen/**` — canteen orders, resident ordering.

### account-service (:8087)

- `/api/accounts/**` — meal credits, balances (not yet built).

## Swagger / OpenAPI

Each service exposes Swagger UI at:
```
http://localhost:{port}/swagger-ui.html
```

## Error Codes

| HTTP | Meaning |
|------|---------|
| 400 | Validation error / bad input |
| 401 | Missing or invalid JWT |
| 403 | Insufficient role |
| 404 | Resource not found |
| 409 | Conflict (duplicate, integrity) |
| 429 | Rate limit exceeded |
| 500 | Internal server error |

## Correlation IDs

Every request carries `X-Correlation-ID` (injected by `CorrelationIdFilter`). Log this in all service boundaries.

## Rate Limiting

Redis Lua-script rate limiter in `common-security`. 429 response includes `Retry-After` header.
