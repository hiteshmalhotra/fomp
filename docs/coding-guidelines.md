# Coding Guidelines

## General

- Write for readability first, performance second.
- No comments explaining WHAT — name things well. Comments only for non-obvious WHY.
- No half-finished implementations. No TODO stubs.
- Don't add error handling for scenarios that cannot happen.

---

## Backend (Java / Spring Boot)

### Naming

| Element | Convention | Example |
|---------|-----------|---------|
| Classes | PascalCase | `OrderService`, `UserController` |
| Methods | camelCase | `findByEmail`, `createOrder` |
| Constants | UPPER_SNAKE_CASE | `MAX_RETRY_COUNT` |
| DB columns | snake_case | `created_at`, `first_name` |
| Kafka topics | kebab-case | `order-placed`, `otp-generated` |
| Packages | lowercase | `org.ctn.user.service` |

### Controller Rules

```java
@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
public class OrderController {

    private final OrderService orderService;

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'CANTEEN_MANAGER')")
    @Transactional(readOnly = true)
    public ResponseEntity<ApiResponse<Page<OrderResponse>>> getOrders(Pageable pageable) {
        return ResponseEntity.ok(ApiResponse.success(orderService.getOrders(pageable)));
    }
}
```

- Thin layer. No business logic.
- Return `ResponseEntity<ApiResponse<T>>` always.
- `@PreAuthorize` on every method — no implicit access.

### Service Rules

```java
@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;

    @Transactional(readOnly = true)
    public Page<OrderResponse> getOrders(Pageable pageable) {
        return orderRepository.findAll(pageable).map(OrderMapper::toResponse);
    }

    @Transactional
    public OrderResponse createOrder(CreateOrderRequest request) {
        // business logic here
    }
}
```

- `@Transactional(readOnly = true)` on all reads.
- `@Transactional` on all writes.
- Never return entities — always DTOs.

### Entity Rules

```java
@Entity
@Table(name = "orders")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Order {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // Store foreign IDs and denormalised names — no @ManyToOne to other services
    private Long userId;
    private String userName;

    @Enumerated(EnumType.STRING)
    private OrderStatus status;
}
```

### Validation

- Use `@Valid` on request DTOs.
- Validation annotations on DTO fields: `@NotBlank`, `@Size`, `@Email`, `@Min`, `@NotNull`.
- `GlobalExceptionHandler` (common-security) handles `MethodArgumentNotValidException` — do not add local handlers for this.

### Migrations

- File naming: `V{n}__{description}.sql` (e.g., `V3__add_order_notes.sql`).
- Location: `src/main/resources/db/migration/`.
- Never modify existing migration files.
- Schema changes always via Flyway — never `ddl-auto: update`.

### Kafka

```java
// Producer
@Component
@RequiredArgsConstructor
public class OrderEventProducer {
    private final KafkaTemplate<String, OrderPlacedEvent> kafkaTemplate;

    public void publishOrderPlaced(OrderPlacedEvent event) {
        kafkaTemplate.send("order-placed", event);
    }
}

// Consumer — DLT + error handler mandatory
@KafkaListener(topics = "order-placed", groupId = "kitchen-group")
public void handleOrderPlaced(OrderPlacedEvent event) {
    kitchenService.processOrder(event);
}
```

Every `KafkaListenerContainerFactory` must have:
- `DefaultErrorHandler` with 3 retries, 2s backoff
- Dead Letter Topic (DLT)

---

## Frontend (TypeScript / React)

### Naming

| Element | Convention | Example |
|---------|-----------|---------|
| Components | PascalCase | `OrderCard`, `UserTable` |
| Hooks | camelCase + `use` prefix | `useOrders`, `useAuthStore` |
| API files | camelCase + `.api.ts` suffix | `order.api.ts` |
| Types | PascalCase | `OrderResponse`, `CreateOrderRequest` |
| Stores | camelCase + `.store.ts` | `auth.store.ts` |
| Util files | camelCase + `.ts` | `jwt.ts`, `date.ts` |

### API Layer

```typescript
// frontend/src/api/order.api.ts
import { apiClient } from './client'
import type { Page, OrderResponse, CreateOrderRequest } from '@/types'

export const orderApi = {
  getOrders: (params: { page: number; size: number }) =>
    apiClient.get<Page<OrderResponse>>('/api/orders', { params }),

  createOrder: (data: CreateOrderRequest) =>
    apiClient.post<OrderResponse>('/api/orders', data),
}
```

### React Query Hooks

```typescript
// frontend/src/hooks/useOrders.ts
import { useQuery } from '@tanstack/react-query'
import { orderApi } from '@/api/order.api'

export const useOrders = (page: number) =>
  useQuery({
    queryKey: ['orders', page],
    queryFn: () => orderApi.getOrders({ page, size: 10 }),
  })
```

### Form Validation

```typescript
// Zod schema mirrors backend DTO validation
const createOrderSchema = z.object({
  itemId: z.number().positive(),
  quantity: z.number().min(1).max(99),
  notes: z.string().max(500).optional(),
})
```

### TypeScript

- No `any`. Use proper types.
- All API response types in `frontend/src/types/`.
- Types should mirror backend DTOs.

---

## Git

```
<type>(<scope>): <subject>

Types: feat, fix, refactor, chore, docs, test, style
Scope: user-service, frontend, canteen-service, docker, etc.

Examples:
  feat(canteen-service): add order cancellation endpoint
  fix(frontend): correct JWT expiry redirect
  chore(docker): update postgres healthcheck timeout
```

- Max 72 chars on first line.
- Body explains WHY, not WHAT.
- One logical change per commit.
