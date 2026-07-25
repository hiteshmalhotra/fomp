**CANTEEN MANAGEMENT SYSTEM (CMS)**

**LOW LEVEL DESIGN DOCUMENT**

Document No: CMS-LLD-011

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026     CMS Engineering    Initial Draft
                                          Team       
  ---------------- ---------------- ---------------- -----------------

**1. INTRODUCTION**

**1.1 Purpose**

This Low Level Design (LLD) Document provides a deep-dive engineering
specification for the Canteen Management System (CMS). Where the HLD
defines what components exist and how they communicate, this LLD defines
how each component is internally structured: package hierarchy, class
design, method signatures, design patterns, sequence diagrams for key
operations, state machines, and configuration specifics. This document
is the primary reference for developers implementing or maintaining the
system.

**1.2 Scope**

- Package structure for all 8 Spring Boot services + 1 shared library
  (common-security)

- Class design: key classes, their responsibilities, fields, and methods

- Design patterns applied per service with rationale

- Sequence diagrams: internal method-level flow for 6 critical
  operations

- State machine definitions: Purchase Order, Transfer Challan,
  Production Order, Daily Report

- Frontend architecture: Zustand store slices, Axios interceptor,
  routing design

- Configuration: Spring profiles, Flyway, JWT, Kafka consumer/producer
  bean setup

**1.3 Technology Reference**

  ---------------------- ----------------------------------------------
      **Component**                 **Technology / Version**

   **Backend Language**   Java 17 (LTS). Records, sealed classes, text
                                 blocks used where appropriate.

      **Framework**        Spring Boot 3.3.6. Spring MVC (services),
                                   Spring WebFlux (gateway).

     **Spring Cloud**    Spring Cloud 2023.0.3. Gateway, Eureka Client,
                                  Config Client, LoadBalancer.

     **Persistence**       Spring Data JPA 3.3.x (PostgreSQL). Spring
                            Data MongoDB 4.x (audit, notification).

       **Security**           Spring Security 6.x. \@PreAuthorize,
                          SecurityFilterChain, JwtAuthenticationFilter
                                           (custom).

      **Messaging**           Spring Kafka 3.1.x. \@KafkaListener,
                                         KafkaTemplate.

  **Caching / Session**      Spring Data Redis 3.x. RedisTemplate,
                                      StringRedisTemplate.

      **Migration**       Flyway 9.x. Java/SQL migrations per service.

      **Build Tool**        Maven 3.9.x. Multi-module Maven project.
                             Parent POM with dependency management.

       **Frontend**        React 18, TypeScript 5.x, Ant Design 5.x,
                            Zustand 4.x, Axios 1.x, React Router v6.

   **Containerization**       Docker + Docker Compose. Multi-stage
                           Dockerfile (build: Maven, runtime: JRE 17
                                             slim).
  ---------------------- ----------------------------------------------

**2. PACKAGE STRUCTURE**

**2.1 Maven Multi-Module Project Structure**

+-----------------------------------------------------------------+
| cms-parent/                                                     |
|                                                                 |
| ├── pom.xml ← Parent POM: Spring Boot 3.3.6, Spring Cloud       |
| 2023.0.3                                                        |
|                                                                 |
| │ Java 17, shared dependency management                         |
|                                                                 |
| ├── common-security/ ← Shared JAR library (NOT a deployable     |
| service)                                                        |
|                                                                 |
| │ └── src/main/java/com/cms/common/security/                    |
|                                                                 |
| │ ├── filter/                                                   |
|                                                                 |
| │ │ ├── JwtAuthenticationFilter.java                            |
|                                                                 |
| │ │ └── CorrelationIdFilter.java                                |
|                                                                 |
| │ ├── service/                                                  |
|                                                                 |
| │ │ ├── JwtService.java                                         |
|                                                                 |
| │ │ ├── OtpService.java                                         |
|                                                                 |
| │ │ ├── RateLimiterService.java                                 |
|                                                                 |
| │ │ └── TokenBlacklistService.java                              |
|                                                                 |
| │ └── exception/                                                |
|                                                                 |
| │ └── GlobalExceptionHandler.java                               |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── eureka-server/                                              |
|                                                                 |
| ├── config-server/                                              |
|                                                                 |
| ├── gateway/                                                    |
|                                                                 |
| ├── user-service/                                               |
|                                                                 |
| ├── store-service/                                              |
|                                                                 |
| ├── notification-service/                                       |
|                                                                 |
| ├── kitchen-service/                                            |
|                                                                 |
| ├── canteen-service/                                            |
|                                                                 |
| └── audit-service/                                              |
+-----------------------------------------------------------------+

**2.2 Standard Service Package Structure (Illustrated: user-service)**

+-----------------------------------------------------------------+
| user-service/src/main/java/com/cms/user/                        |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── UserServiceApplication.java ← \@SpringBootApplication entry |
| point                                                           |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── config/                                                     |
|                                                                 |
| │ ├── SecurityConfig.java ← SecurityFilterChain bean, whitelist |
| paths                                                           |
|                                                                 |
| │ ├── RedisConfig.java ← RedisTemplate, StringRedisTemplate     |
| beans                                                           |
|                                                                 |
| │ └── SwaggerConfig.java ← SpringDoc OpenAPI config             |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── controller/                                                 |
|                                                                 |
| │ ├── AuthController.java ← /api/v1/auth/\*\* endpoints         |
|                                                                 |
| │ └── UserController.java ← /api/v1/users/\*\* endpoints        |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── service/                                                    |
|                                                                 |
| │ ├── AuthService.java ← login(), verifyOtp(), refreshToken(),  |
| logout()                                                        |
|                                                                 |
| │ └── UserService.java ← createUser(), updateUser(),            |
| toggleStatus(), etc.                                            |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── repository/                                                 |
|                                                                 |
| │ └── UserRepository.java ← JpaRepository\<User, UUID\>         |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── entity/                                                     |
|                                                                 |
| │ └── User.java ← \@Entity, implements UserDetails              |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── dto/                                                        |
|                                                                 |
| │ ├── request/                                                  |
|                                                                 |
| │ │ ├── LoginRequest.java                                       |
|                                                                 |
| │ │ ├── VerifyOtpRequest.java                                   |
|                                                                 |
| │ │ ├── CreateUserRequest.java                                  |
|                                                                 |
| │ │ └── ChangePasswordRequest.java                              |
|                                                                 |
| │ └── response/                                                 |
|                                                                 |
| │ ├── LoginResponse.java                                        |
|                                                                 |
| │ ├── TokenResponse.java                                        |
|                                                                 |
| │ └── UserResponse.java                                         |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── mapper/                                                     |
|                                                                 |
| │ └── UserMapper.java ← Entity ↔ DTO conversions (MapStruct)    |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── exception/                                                  |
|                                                                 |
| │ ├── UserNotFoundException.java                                |
|                                                                 |
| │ ├── DuplicateEmailException.java                              |
|                                                                 |
| │ └── InvalidOtpException.java                                  |
|                                                                 |
| │                                                               |
|                                                                 |
| └── kafka/                                                      |
|                                                                 |
| └── producer/                                                   |
|                                                                 |
| └── OtpEventProducer.java ← publishes otp-generated topic       |
|                                                                 |
| src/main/resources/                                             |
|                                                                 |
| ├── application.yml ← spring.config.import=configserver:\...    |
|                                                                 |
| └── db/migration/                                               |
|                                                                 |
| ├── V1\_\_init_user_service.sql                                 |
|                                                                 |
| └── V2\_\_add_last_login_at.sql                                 |
+-----------------------------------------------------------------+

**2.3 store-service Package Structure (Abbreviated)**

  -----------------------------------------------------------------
  store-service/src/main/java/com/cms/store/\
  ├── controller/\
  │ ├── CategoryController.java\
  │ ├── LocationController.java\
  │ ├── ItemController.java\
  │ ├── SupplierController.java\
  │ ├── StockController.java\
  │ ├── PurchaseOrderController.java\
  │ └── ChallanController.java\
  ├── service/\
  │ ├── CategoryService.java\
  │ ├── ItemService.java\
  │ ├── SupplierService.java\
  │ ├── StockService.java ← stock deduction/crediting + ledger
  writes\
  │ ├── PurchaseOrderService.java ← PO state machine + GRN
  processing\
  │ └── ChallanService.java ← Challan state machine + stock
  movement\
  ├── entity/ ← 12 JPA entities\
  ├── repository/ ← 12 JpaRepository interfaces\
  ├── dto/request/ + dto/response/\
  ├── kafka/producer/\
  │ └── StoreEventProducer.java ← publishes stock-low, po-sent,
  po-received,\
  │ challan-dispatched, challan-received\
  └── kafka/event/\
  ├── StockLowEvent.java\
  ├── PoSentEvent.java\
  └── ChallanDispatchedEvent.java\
  ├── production/ ← NEW (Store Production module, separate from
  kitchen-service)\
  │ ├── controller/\
  │ │ └── StoreProductionController.java ← BOM CRUD + production
  order endpoints\
  │ ├── service/\
  │ │ └── StoreProductionService.java ← BOM mgmt, order completion
  (raw stock\
  │ │ deduction + semi-finished creation)\
  │ ├── entity/\
  │ │ ├── StoreProductionBom.java\
  │ │ ├── StoreProductionBomIngredient.java\
  │ │ └── StoreProductionOrder.java\
  │ └── repository/ ← 3 JpaRepository interfaces\
  ├── DayBookService.java (in service/) ← item-wise Day Book
  aggregation query\
  └── StockService.java ← UPDATED: adds avg_daily_consumption
  recalculation (scheduled\
  job, 7-day rolling avg) and consolidated stock calculation\
  (raw + locked qty in untransferred semi-finished stock)

  -----------------------------------------------------------------

**3. KEY CLASS DESIGNS**

**3.0 store-service: StoreProductionService (NEW)**

  -----------------------------------------------------------------
  \@Service\
  \@Transactional\
  public class StoreProductionService {\
  private final StoreProductionBomRepository bomRepo;\
  private final StoreProductionOrderRepository orderRepo;\
  private final StockRepository stockRepo;\
  private final LedgerRepository ledgerRepo;\
  private final StoreEventProducer eventProducer;\
  \
  /\*\*\
  \* Completes a production order: deducts raw item stock per BOM
  ratio\
  \* (scaled to target_output_quantity / output_quantity_base),
  creates or\
  \* increments semi-finished stock flagged is_transferred=false,
  writes\
  \* Production Consumption (raw) and Production Receipt
  (semi-finished)\
  \* ledger entries consumed by the Day Book view, and publishes\
  \* store-production-completed to Kafka.\
  \*/\
  public void completeProductionOrder(UUID orderId) {\
  StoreProductionOrder order = orderRepo.findById(orderId)\
  .orElseThrow(() -\> new IllegalArgumentException(\"Order not
  found\"));\
  StoreProductionBom bom = order.getBom();\
  BigDecimal scale = order.getTargetOutputQuantity()\
  .divide(bom.getOutputQuantityBase());\
  \
  for (StoreProductionBomIngredient ing : bom.getIngredients()) {\
  BigDecimal consumeQty = ing.getRatioQuantity().multiply(scale);\
  stockRepo.deduct(ing.getRawItemId(), order.getLocationId(),
  consumeQty);\
  ledgerRepo.writeProductionConsumption(ing.getRawItemId(),
  order.getLocationId(), consumeQty, orderId);\
  }\
  \
  stockRepo.creditSemiFinished(bom.getOutputItemId(),
  order.getLocationId(),\
  order.getTargetOutputQuantity(), /\* isTransferred= \*/ false);\
  ledgerRepo.writeProductionReceipt(bom.getOutputItemId(),
  order.getLocationId(),\
  order.getTargetOutputQuantity(), orderId);\
  \
  order.setStatus(ProductionOrderStatus.COMPLETED);\
  order.setCompletedAt(Instant.now());\
  orderRepo.save(order);\
  eventProducer.publishProductionCompleted(order);\
  }\
  \
  /\*\*\
  \* Called when a Transfer Challan carrying a semi-finished item
  reaches\
  \* DISPATCHED. Flips is_transferred=true on the originating
  production\
  \* order(s) and publishes store-production-transferred.\
  \*/\
  public void markTransferred(UUID orderId, UUID challanId) {\
  StoreProductionOrder order = orderRepo.findById(orderId)\
  .orElseThrow(() -\> new IllegalArgumentException(\"Order not
  found\"));\
  order.setIsTransferred(true);\
  orderRepo.save(order);\
  eventProducer.publishProductionTransferred(order, challanId);\
  }\
  }

  -----------------------------------------------------------------

**3.1 common-security: JwtService**

+-----------------------------------------------------------------+
| \@Service                                                       |
|                                                                 |
| public class JwtService {                                       |
|                                                                 |
| private final String secretKey; // from Config Server           |
| (encrypted)                                                     |
|                                                                 |
| private final long accessTokenExpiry; // 900000ms = 15 min      |
|                                                                 |
| private final long refreshTokenExpiry; // 604800000ms = 7 days  |
|                                                                 |
| private final TokenBlacklistService blacklistService;           |
|                                                                 |
| // Generate access token with claims: sub, userId, role, jti    |
|                                                                 |
| public String generateAccessToken(User user) { \... }           |
|                                                                 |
| // Generate refresh token: sub=email, jti, no role claim        |
|                                                                 |
| public String generateRefreshToken(User user) { \... }          |
|                                                                 |
| // Validate: verify signature, expiry, and Redis blacklist      |
|                                                                 |
| public boolean validateToken(String token) { \... }             |
|                                                                 |
| // Extract specific claim by name                               |
|                                                                 |
| public \<T\> T extractClaim(String token, Function\<Claims, T\> |
| resolver) { \... }                                              |
|                                                                 |
| // Extract all claims (userId, role, jti, sub)                  |
|                                                                 |
| public Claims extractAllClaims(String token) { \... }           |
|                                                                 |
| // Get remaining TTL in seconds (for blacklist TTL alignment)   |
|                                                                 |
| public long getRemainingTtlSeconds(String token) { \... }       |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**3.2 common-security: JwtAuthenticationFilter**

+-----------------------------------------------------------------+
| \@Component                                                     |
|                                                                 |
| public class JwtAuthenticationFilter extends                    |
| OncePerRequestFilter {                                          |
|                                                                 |
| private final JwtService jwtService;                            |
|                                                                 |
| private final UserDetailsService userDetailsService;            |
|                                                                 |
| private final List\<String\> PUBLIC_PATHS = List.of(            |
|                                                                 |
| \"/api/v1/auth/login\", \"/api/v1/auth/verify-otp\",            |
|                                                                 |
| \"/api/v1/auth/request-otp\", \"/api/v1/auth/refresh\"          |
|                                                                 |
| );                                                              |
|                                                                 |
| \@Override                                                      |
|                                                                 |
| protected void doFilterInternal(                                |
|                                                                 |
| HttpServletRequest request,                                     |
|                                                                 |
| HttpServletResponse response,                                   |
|                                                                 |
| FilterChain filterChain) throws ServletException, IOException { |
|                                                                 |
| String path = request.getServletPath();                         |
|                                                                 |
| if (PUBLIC_PATHS.stream().anyMatch(path::startsWith)) {         |
|                                                                 |
| filterChain.doFilter(request, response);                        |
|                                                                 |
| return;                                                         |
|                                                                 |
| }                                                               |
|                                                                 |
| String authHeader = request.getHeader(\"Authorization\");       |
|                                                                 |
| if (authHeader == null \|\| !authHeader.startsWith(\"Bearer     |
| \")) {                                                          |
|                                                                 |
| response.sendError(401, \"Authorization header missing or       |
| malformed\");                                                   |
|                                                                 |
| return;                                                         |
|                                                                 |
| }                                                               |
|                                                                 |
| String token = authHeader.substring(7);                         |
|                                                                 |
| if (!jwtService.validateToken(token)) { // checks sig +         |
| expiry + blacklist                                              |
|                                                                 |
| response.sendError(401, \"Token is invalid or has been          |
| revoked\");                                                     |
|                                                                 |
| return;                                                         |
|                                                                 |
| }                                                               |
|                                                                 |
| // Set SecurityContext for \@PreAuthorize to work               |
|                                                                 |
| String email = jwtService.extractClaim(token,                   |
| Claims::getSubject);                                            |
|                                                                 |
| UserDetails userDetails =                                       |
| userDetailsService.loadUserByUsername(email);                   |
|                                                                 |
| UsernamePasswordAuthenticationToken auth =                      |
|                                                                 |
| new UsernamePasswordAuthenticationToken(userDetails, null,      |
|                                                                 |
| userDetails.getAuthorities());                                  |
|                                                                 |
| SecurityContextHolder.getContext().setAuthentication(auth);     |
|                                                                 |
| filterChain.doFilter(request, response);                        |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**3.3 common-security: RateLimiterService (Redis Lua Script)**

+-----------------------------------------------------------------+
| \@Service                                                       |
|                                                                 |
| public class RateLimiterService {                               |
|                                                                 |
| private final StringRedisTemplate redisTemplate;                |
|                                                                 |
| // Atomic increment + TTL via Lua script (prevents race         |
| conditions)                                                     |
|                                                                 |
| private static final String RATE_LIMIT_SCRIPT =                 |
|                                                                 |
| \"local current = redis.call(\'INCR\', KEYS\[1\])\\n\" +        |
|                                                                 |
| \"if current == 1 then\\n\" +                                   |
|                                                                 |
| \" redis.call(\'EXPIRE\', KEYS\[1\], ARGV\[1\])\\n\" +          |
|                                                                 |
| \"end\\n\" +                                                    |
|                                                                 |
| \"return current\";                                             |
|                                                                 |
| /\*\*                                                           |
|                                                                 |
| \* \@param key Redis key (e.g. rate:login:{ip})                 |
|                                                                 |
| \* \@param limit Max requests allowed in window                 |
|                                                                 |
| \* \@param windowSeconds Sliding window duration                |
|                                                                 |
| \* \@return true if allowed, false if rate limit exceeded       |
|                                                                 |
| \*/                                                             |
|                                                                 |
| public boolean isAllowed(String key, int limit, int             |
| windowSeconds) {                                                |
|                                                                 |
| Long count = redisTemplate.execute(                             |
|                                                                 |
| new DefaultRedisScript\<\>(RATE_LIMIT_SCRIPT, Long.class),      |
|                                                                 |
| List.of(key),                                                   |
|                                                                 |
| String.valueOf(windowSeconds)                                   |
|                                                                 |
| );                                                              |
|                                                                 |
| return count != null && count \<= limit;                        |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**3.4 store-service: StockService (Core Inventory Logic)**

+-----------------------------------------------------------------+
| \@Service                                                       |
|                                                                 |
| \@Transactional                                                 |
|                                                                 |
| public class StockService {                                     |
|                                                                 |
| private final StockRepository stockRepo;                        |
|                                                                 |
| private final LedgerRepository ledgerRepo;                      |
|                                                                 |
| private final ItemRepository itemRepo;                          |
|                                                                 |
| private final StoreEventProducer eventProducer;                 |
|                                                                 |
| /\*\*                                                           |
|                                                                 |
| \* Called when a GRN (goods receipt) is recorded for a PO line. |
|                                                                 |
| \* Updates stock quantity, recalculates weighted average price, |
|                                                                 |
| \* writes ledger entry, checks reorder level.                   |
|                                                                 |
| \*/                                                             |
|                                                                 |
| public void recordGoodsReceipt(UUID itemId, UUID locationId,    |
|                                                                 |
| BigDecimal qty, BigDecimal unitPrice) {                         |
|                                                                 |
| Stock stock = stockRepo.findByItemIdAndLocationId(itemId,       |
| locationId)                                                     |
|                                                                 |
| .orElseGet(() -\> new Stock(itemId, locationId));               |
|                                                                 |
| // Weighted Average Price calculation:                          |
|                                                                 |
| // newWAP = (oldQty \* oldWAP + qty \* unitPrice) / (oldQty +   |
| qty)                                                            |
|                                                                 |
| BigDecimal oldQty = stock.getQuantity();                        |
|                                                                 |
| BigDecimal oldWAP = stock.getWeightedAvgPrice();                |
|                                                                 |
| BigDecimal newQty = oldQty.add(qty);                            |
|                                                                 |
| BigDecimal newWAP = oldQty.multiply(oldWAP)                     |
|                                                                 |
| .add(qty.multiply(unitPrice))                                   |
|                                                                 |
| .divide(newQty, 4, RoundingMode.HALF_UP);                       |
|                                                                 |
| stock.setQuantity(newQty);                                      |
|                                                                 |
| stock.setWeightedAvgPrice(newWAP);                              |
|                                                                 |
| stock.setLastUpdated(Instant.now());                            |
|                                                                 |
| stockRepo.save(stock);                                          |
|                                                                 |
| // Write immutable ledger entry                                 |
|                                                                 |
| writeLedgerEntry(itemId, locationId, \"IN\", qty, newQty,       |
| newWAP);                                                        |
|                                                                 |
| // Update item-level weighted avg price                         |
|                                                                 |
| itemRepo.updateWeightedAvgPrice(itemId, newWAP);                |
|                                                                 |
| // Check reorder level --- publish Kafka event if breached      |
|                                                                 |
| Item item = itemRepo.findById(itemId).orElseThrow();            |
|                                                                 |
| if (newQty.compareTo(item.getReorderLevel()) \<= 0) {           |
|                                                                 |
| eventProducer.publishStockLow(item, stock);                     |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
|                                                                 |
| /\*\*                                                           |
|                                                                 |
| \* Called on challan DISPATCH. Deducts stock from source        |
| location.                                                       |
|                                                                 |
| \* Throws InsufficientStockException if quantity unavailable.   |
|                                                                 |
| \*/                                                             |
|                                                                 |
| public void deductStock(UUID itemId, UUID locationId,           |
| BigDecimal qty) {                                               |
|                                                                 |
| Stock stock = stockRepo.findByItemIdAndLocationId(itemId,       |
| locationId)                                                     |
|                                                                 |
| .orElseThrow(() -\> new InsufficientStockException(itemId,      |
| locationId));                                                   |
|                                                                 |
| if (stock.getQuantity().compareTo(qty) \< 0) {                  |
|                                                                 |
| throw new InsufficientStockException(itemId, locationId, qty,   |
| stock.getQuantity());                                           |
|                                                                 |
| }                                                               |
|                                                                 |
| BigDecimal newQty = stock.getQuantity().subtract(qty);          |
|                                                                 |
| stock.setQuantity(newQty);                                      |
|                                                                 |
| stockRepo.save(stock);                                          |
|                                                                 |
| writeLedgerEntry(itemId, locationId, \"OUT\", qty, newQty,      |
| stock.getWeightedAvgPrice());                                   |
|                                                                 |
| }                                                               |
|                                                                 |
| private void writeLedgerEntry(UUID itemId, UUID locationId,     |
| String type,                                                    |
|                                                                 |
| BigDecimal qty, BigDecimal balance, BigDecimal price) {         |
|                                                                 |
| Ledger entry = Ledger.builder()                                 |
|                                                                 |
| .itemId(itemId).locationId(locationId).movementType(type)       |
|                                                                 |
| .quantity(qty).balanceAfter(balance).unitPrice(price)           |
|                                                                 |
| .value(qty.multiply(price))                                     |
|                                                                 |
| .recordedAt(Instant.now())                                      |
|                                                                 |
| .build();                                                       |
|                                                                 |
| ledgerRepo.save(entry);                                         |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**3.5 Frontend: Zustand Auth Store**

+-----------------------------------------------------------------+
| // src/store/authStore.ts                                       |
|                                                                 |
| interface AuthState {                                           |
|                                                                 |
| user: UserProfile \| null;                                      |
|                                                                 |
| accessToken: string \| null;                                    |
|                                                                 |
| isAuthenticated: boolean;                                       |
|                                                                 |
| login: (email: string, password: string) =\> Promise\<void\>;   |
|                                                                 |
| verifyOtp: (email: string, otp: string) =\> Promise\<void\>;    |
|                                                                 |
| logout: () =\> Promise\<void\>;                                 |
|                                                                 |
| refreshToken: () =\> Promise\<void\>;                           |
|                                                                 |
| }                                                               |
|                                                                 |
| export const useAuthStore = create\<AuthState\>((set, get) =\>  |
| ({                                                              |
|                                                                 |
| user: null,                                                     |
|                                                                 |
| accessToken: null,                                              |
|                                                                 |
| isAuthenticated: false,                                         |
|                                                                 |
| login: async (email, password) =\> {                            |
|                                                                 |
| await apiClient.post(\'/auth/login\', { email, password });     |
|                                                                 |
| // Response confirms OTP sent --- no token yet                  |
|                                                                 |
| },                                                              |
|                                                                 |
| verifyOtp: async (email, otp) =\> {                             |
|                                                                 |
| const { data } = await apiClient.post(\'/auth/verify-otp\', {   |
| email, otp });                                                  |
|                                                                 |
| set({ accessToken: data.accessToken, user: data.user,           |
| isAuthenticated: true });                                       |
|                                                                 |
| // Refresh token set in httpOnly cookie by server               |
|                                                                 |
| },                                                              |
|                                                                 |
| logout: async () =\> {                                          |
|                                                                 |
| await apiClient.post(\'/auth/logout\');                         |
|                                                                 |
| set({ user: null, accessToken: null, isAuthenticated: false }); |
|                                                                 |
| },                                                              |
|                                                                 |
| refreshToken: async () =\> {                                    |
|                                                                 |
| const { data } = await apiClient.post(\'/auth/refresh\');       |
|                                                                 |
| // Cookie sent automatically (httpOnly, SameSite=Strict)        |
|                                                                 |
| set({ accessToken: data.accessToken });                         |
|                                                                 |
| },                                                              |
|                                                                 |
| }));                                                            |
+-----------------------------------------------------------------+

**4. DESIGN PATTERNS**

**4.1 Patterns Applied --- Full Catalogue**

  ------------------ ---------------- ---------------------------------- -----------------------------------
     **Pattern**       **Category**           **Where Applied**                     **Rationale**

      **Template        Behavioral    AbstractStatusTransition-Service → Defines the algorithm skeleton for
       Method**                             PurchaseOrderService,          status transitions (validate →
                                                ChallanService             execute → publish event → log).
                                                                         Subclasses override specific steps.

     **Strategy**       Behavioral       Email template selection in        Each notification type (OTP,
                                             notification-service         low-stock, PO confirmation) is a
                                                                                strategy implementing
                                                                           NotificationStrategy interface.
                                                                           NotificationContext selects the
                                                                           correct strategy by eventType.

  **Factory Method**    Creational           LedgerEntryFactory,             Encapsulates complex object
                                              AuditEventFactory            construction (Ledger, AuditLog)
                                                                         with all required fields. Prevents
                                                                            incomplete object creation in
                                                                                  service classes.

     **Builder**        Creational     All DTO response objects, Kafka    All response DTOs and Kafka event
                                                event payloads              objects use Lombok \@Builder.
                                                                          Prevents telescoping constructor
                                                                         anti-pattern for objects with many
                                                                                  optional fields.

    **Repository**      Structural    All JPA entities (Spring Data JPA)  Abstracts persistence mechanics.
                                                                              Service classes depend on
                                                                           repository interfaces, enabling
                                                                                 easy test mocking.

    **Decorator**       Structural       Axios request interceptor in       Each Axios interceptor adds a
                                                   frontend                  layer: Authorization header
                                                                          injection, then token refresh on
                                                                          401, then error standardization.

     **Observer**       Behavioral         Kafka publish/subscribe         Store-service publishes events.
                                                                              Notification-service and
                                                                           audit-service observe (consume)
                                                                         without tight coupling. Adding new
                                                                          consumers requires no changes to
                                                                                     producers.

    **Singleton**       Creational         Spring \@Bean singletons         Spring IoC container manages
                                        (KafkaTemplate, RedisTemplate,    lifecycle. All stateless services
                                                 JwtService)                and infrastructure beans are
                                                                                     singletons.

      **Proxy**         Structural      Spring Security \@PreAuthorize    Spring Security wraps controller
                                                 (AOP proxy)              methods in AOP proxies that check
                                                                         permissions before the real method
                                                                                      executes.

      **Chain of        Behavioral       Spring Security FilterChain     Each filter handles its concern and
   Responsibility**                   (JwtAuthFilter → RateLimiterFilter       passes to the next, or
                                           → CorrelationIdFilter →          short-circuits with an error
                                                 Controller)                          response.

  **State Machine**     Behavioral     PO status (DRAFT→SENT→RECEIVED),     Status column + service-layer
                                       Challan status, Production Order   transition methods enforce valid
                                         status, Daily Report status         state transitions. Invalid
                                                                                  transitions throw
                                                                          InvalidStatusTransitionException.

      **Facade**        Structural      PurchaseOrderService as facade      Complex GRN operation (update
                                             over StockService +         stock + write ledger + update WAP +
                                        LedgerService + EventProducer    publish event) exposed as a single
                                                                               receiveGoods() method.
  ------------------ ---------------- ---------------------------------- -----------------------------------

**5. STATE MACHINE DEFINITIONS**

**5.1 Purchase Order State Machine**

+-----------------------------------------------------------------+
| ┌─────────┐                                                     |
|                                                                 |
| create() │ │                                                    |
|                                                                 |
| ──────────────────► DRAFT │                                     |
|                                                                 |
| │ │                                                             |
|                                                                 |
| └────┬────┘                                                     |
|                                                                 |
| │ send()                                                        |
|                                                                 |
| │ (validates \>= 1 line, supplier active)                       |
|                                                                 |
| ▼                                                               |
|                                                                 |
| ┌─────────┐ Kafka: po-sent                                      |
|                                                                 |
| │ SENT │──────────────────► notification-svc (email to          |
| supplier)                                                       |
|                                                                 |
| └────┬────┘ audit-svc (PO_SENT event)                           |
|                                                                 |
| │                                                               |
|                                                                 |
| ┌──────────┴──────────────┐                                     |
|                                                                 |
| │ receive() partial │ receive() all lines                       |
|                                                                 |
| ▼ ▼                                                             |
|                                                                 |
| ┌─────────────────────┐ ┌──────────────────┐ Kafka: po-received |
|                                                                 |
| │ PARTIALLY_RECEIVED │───►│ FULLY_RECEIVED                      |
| │──────────────────────►                                        |
|                                                                 |
| └─────────────────────┘ └──────────────────┘                    |
|                                                                 |
| ▲                                                               |
|                                                                 |
| From DRAFT or SENT:                                             |
|                                                                 |
| │ cancel()                                                      |
|                                                                 |
| ▼                                                               |
|                                                                 |
| ┌──────────┐                                                    |
|                                                                 |
| │ CANCELLED │                                                   |
|                                                                 |
| └──────────┘                                                    |
|                                                                 |
| Invalid transitions throw: InvalidStatusTransitionException     |
| (HTTP 422)                                                      |
+-----------------------------------------------------------------+

**5.2 Transfer Challan State Machine**

+-----------------------------------------------------------------+
| create() ─► DRAFT ─► SUBMITTED ─► APPROVED ─► PACKING ─► ...    |
|              │          │           │           │               |
|           cancel()   cancel()    cancel()    dispatch()         |
|              ▼          ▼           ▼        (deduct stock)      |
|          CANCELLED  CANCELLED   CANCELLED    DISPATCHED          |
|                                                  │              |
|                                            acknowledge()         |
|                                                  ▼              |
|                                             IN_TRANSIT           |
|                                                  │              |
|                                              receive()          |
|                                            (record recv qty)     |
|                                                  ▼              |
|                                              RECEIVED ─► DISPUTED |
|                                                  │              |
|                                              verify()           |
|                                          (credits stock at dest) |
|                                                  ▼              |
|                                              VERIFIED ─► DISPUTED |
|                                                  │              |
|                                               close()           |
|                                                  ▼              |
|                                               CLOSED            |
|                                                                 |
| Quantity per line item flows through the transitions:           |
|   create()  → requested_quantity  (requester asks)              |
|   approve(approvals[]) → approved_quantity                       |
|                 (per-line; must be ≤ requested and ≤ stock;      |
|                  approver adjusts DOWN only — never above)       |
|   pack(packItems[])    → packed_quantity   (≤ approved)          |
|   dispatch()           → dispatched_quantity (packed else appr.) |
|   receive(receipts[])  → received_quantity  (≤ dispatched)       |
|                                                                 |
| Kafka events:                                                   |
|   dispatch() → challan-dispatched → notification-svc + audit-svc |
|   verify()   → challan-received   → notification-svc + audit-svc |
+-----------------------------------------------------------------+

Notes:
- Transitions are `PUT /api/store/challans/{id}/{action}`.
- `approve()` is NOT a bare status flip: it accepts a
  `List<ChallanApprovalItem>` body and sets per-line
  `approved_quantity`, enforcing `approved ≤ requested` and
  `approved ≤ available stock`. Roles: ADMIN, STORE_MANAGER.
- `cancel()` allowed from DRAFT, SUBMITTED, or APPROVED.
- `dispute()` allowed from RECEIVED or VERIFIED.

**5.3 Production Order State Machine**

+-----------------------------------------------------------------+
| create() ──► PENDING                                            |
|                                                                 |
| │                                                               |
|                                                                 |
| start() ── validates sufficient raw material stock              |
|                                                                 |
| │ reserves materials (reserved_quantity += required)            |
|                                                                 |
| ▼                                                               |
|                                                                 |
| IN_PROGRESS                                                     |
|                                                                 |
| │ │                                                             |
|                                                                 |
| complete() fail()                                               |
|                                                                 |
| (records yield, (releases reserved                              |
|                                                                 |
| consumes stock) materials)                                      |
|                                                                 |
| │ │                                                             |
|                                                                 |
| ▼ ▼                                                             |
|                                                                 |
| COMPLETED FAILED                                                |
|                                                                 |
| cancel() allowed only from PENDING.                             |
|                                                                 |
| After COMPLETED: distribute() records batch_distributions.      |
+-----------------------------------------------------------------+

**5.4 Daily Report State Machine**

+-----------------------------------------------------------------+
| generate() ──► DRAFT                                            |
|                                                                 |
| │                                                               |
|                                                                 |
| submit() (locks report for editing)                             |
|                                                                 |
| │                                                               |
|                                                                 |
| ▼                                                               |
|                                                                 |
| SUBMITTED                                                       |
|                                                                 |
| │ │                                                             |
|                                                                 |
| approve() reject(rejectionReason)                               |
|                                                                 |
| │ │                                                             |
|                                                                 |
| ▼ ▼                                                             |
|                                                                 |
| APPROVED REJECTED                                               |
|                                                                 |
| │                                                               |
|                                                                 |
| (manager may revise remarks                                     |
|                                                                 |
| and re-submit via DRAFT→SUBMITTED)                              |
+-----------------------------------------------------------------+

**6. INTERNAL SEQUENCE DIAGRAMS**

**6.1 JWT Login + OTP Verification (Internal Method Flow)**

+-----------------------------------------------------------------+
| AuthController AuthService UserRepository JwtService            |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| login(req) ─────────────────► │ │                               |
|                                                                 |
| │ findByEmail(email) ─────────────► │                           |
|                                                                 |
| │ ◄───────────── User entity ─────│ │                           |
|                                                                 |
| │ BCryptEncoder.matches(pwd, hash) │ │                          |
|                                                                 |
| │ if !match → throw BadCredentialsException │                   |
|                                                                 |
| │ if !enabled → throw DisabledAccountException │                |
|                                                                 |
| │ RateLimiterService.isAllowed(rate:login:{ip}) │               |
|                                                                 |
| │ OtpService.generateOtp() → 6-digit │                          |
|                                                                 |
| │ RedisTemplate.opsForValue().set(otp:{email}, otp, 5m)│        |
|                                                                 |
| │ KafkaTemplate.send(otp-generated, OtpEvent) │                 |
|                                                                 |
| ◄── 200 {otpExpiresIn: 300} │ │                                 |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| verifyOtp(req) ─────────────► │ │                               |
|                                                                 |
| │ RedisTemplate.get(otp:{email}) → storedOtp │                  |
|                                                                 |
| │ if null → throw OtpExpiredException │                         |
|                                                                 |
| │ if !match → throw InvalidOtpException │                       |
|                                                                 |
| │ RedisTemplate.delete(otp:{email}) │                           |
|                                                                 |
| │ findByEmail(email) ──────────────► │                          |
|                                                                 |
| │ ◄──────────────── User entity ───│ │                          |
|                                                                 |
| │ userRepo.updateLastLoginAt(now) ──► │                         |
|                                                                 |
| │ ────────────────────────────────────► generateAccess │        |
|                                                                 |
| │ Token(user) │                                                 |
|                                                                 |
| │ ────────────────────────────────────► generateRefresh│        |
|                                                                 |
| │ Token(user) │                                                 |
|                                                                 |
| ◄── 200 {accessToken, user} Set-Cookie: refreshToken=\...;      |
| HttpOnly                                                        |
+-----------------------------------------------------------------+

**6.2 GRN Recording --- Purchase Order Receive (Internal Flow)**

+-----------------------------------------------------------------+
| PurchaseOrderController PurchaseOrderService StockService       |
| EventProducer                                                   |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| receive(id, req) ──────────────► │ │                            |
|                                                                 |
| │ findPOById(id) │ │                                            |
|                                                                 |
| │ if status NOT IN \[SENT, PARTIALLY_RECEIVED\] │               |
|                                                                 |
| │ → throw InvalidStatusTransitionException │                    |
|                                                                 |
| │ for each receivedLine: │                                      |
|                                                                 |
| │ validateLine(lineId, qty) │                                   |
|                                                                 |
| │ if qty \> (ordered - alreadyReceived) │                       |
|                                                                 |
| │ → throw ExcessReceiptException │                              |
|                                                                 |
| │ stockService.recordGoodsReceipt( │                            |
|                                                                 |
| │ itemId, locationId, qty, unitPrice) ──────►                   |
|                                                                 |
| │ │ updateStock()                                               |
|                                                                 |
| │ │ recalcWAP()                                                 |
|                                                                 |
| │ │ writeLedger(IN)                                             |
|                                                                 |
| │ │ updateItemWAP()                                             |
|                                                                 |
| │ │ checkReorderLevel()                                         |
|                                                                 |
| │ │─► if low: pub stock-low                                     |
|                                                                 |
| │ poLineRepo.updateReceivedQty(lineId, qty) │                   |
|                                                                 |
| │ determineNewStatus(): │                                       |
|                                                                 |
| │ ALL fully received? → FULLY_RECEIVED │                        |
|                                                                 |
| │ else → PARTIALLY_RECEIVED │                                   |
|                                                                 |
| │ poRepo.save(po with new status) │                             |
|                                                                 |
| │ ────────────────────────────────────────────► │               |
|                                                                 |
| │ publish(po-received, PoReceivedEvent) │                       |
|                                                                 |
| ◄─── 200 {updatedPO} │ │                                        |
+-----------------------------------------------------------------+

**6.3 Daily Report Auto-Generation (Internal Flow)**

+-----------------------------------------------------------------+
| DailyReportController DailyReportService Repos (canteendb)      |
| DailyReport                                                     |
|                                                                 |
| │ │ │ │                                                         |
|                                                                 |
| generate(canteenId,date) ──────► │ │                            |
|                                                                 |
| │ check: report exists for (canteenId, date)? │                 |
|                                                                 |
| │ if exists & status != REJECTED → throw 409 │                  |
|                                                                 |
| │ get all active menu items for canteen │                       |
|                                                                 |
| │ for each menuItem: │                                          |
|                                                                 |
| │ openingStock ← prev day\'s report closingStock │              |
|                                                                 |
| │ receivedFromKitchen ← canteen_transfer_lines │                |
|                                                                 |
| │ preparedToday ← preparation_orders (COMPLETED)│               |
|                                                                 |
| │ consumedToday ← consumption_records │                         |
|                                                                 |
| │ wastedToday ← wastage_records │                               |
|                                                                 |
| │ closingStock = opening+received+prepared │                    |
|                                                                 |
| │ -consumed-wasted │                                            |
|                                                                 |
| │ INSERT daily_report (DRAFT) ──────────────────► │             |
|                                                                 |
| │ INSERT daily_report_lines (1 per menuItem) ─────►│            |
|                                                                 |
| ◄─── 201 {reportId} │ │ │                                       |
+-----------------------------------------------------------------+

**7. FRONTEND ARCHITECTURE (REACT 18 + TYPESCRIPT)**

**7.1 Directory Structure**

+-----------------------------------------------------------------+
| src/                                                            |
|                                                                 |
| ├── main.tsx ← React 18 root (createRoot)                       |
|                                                                 |
| ├── App.tsx ← Router setup, theme provider                      |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── api/                                                        |
|                                                                 |
| │ └── apiClient.ts ← Axios instance with interceptors           |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── store/ ← Zustand state slices                               |
|                                                                 |
| │ ├── authStore.ts ← auth state, login/logout/refresh           |
|                                                                 |
| │ ├── storeModuleStore.ts ← items, stock, PO, challan state     |
|                                                                 |
| │ ├── kitchenStore.ts ← recipes, production orders              |
|                                                                 |
| │ └── canteenStore.ts ← menu items, prep orders, daily reports  |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── routes/                                                     |
|                                                                 |
| │ ├── AppRoutes.tsx ← React Router v6 route declarations        |
|                                                                 |
| │ ├── PrivateRoute.tsx ← Redirect to /login if not              |
| authenticated                                                   |
|                                                                 |
| │ └── RoleRoute.tsx ← Redirect to /unauthorized if wrong role   |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── pages/                                                      |
|                                                                 |
| │ ├── auth/                                                     |
|                                                                 |
| │ │ ├── LoginPage.tsx                                           |
|                                                                 |
| │ │ └── OtpVerifyPage.tsx                                       |
|                                                                 |
| │ ├── admin/                                                    |
|                                                                 |
| │ │ ├── UserListPage.tsx                                        |
|                                                                 |
| │ │ └── UserCreatePage.tsx                                      |
|                                                                 |
| │ ├── store/                                                    |
|                                                                 |
| │ │ ├── ItemListPage.tsx                                        |
|                                                                 |
| │ │ ├── PurchaseOrderListPage.tsx                               |
|                                                                 |
| │ │ ├── PurchaseOrderCreatePage.tsx                             |
|                                                                 |
| │ │ ├── ChallanListPage.tsx                                     |
|                                                                 |
| │ │ └── StockDashboardPage.tsx                                  |
|                                                                 |
| │ ├── kitchen/                                                  |
|                                                                 |
| │ │ ├── RecipeListPage.tsx                                      |
|                                                                 |
| │ │ └── ProductionOrderPage.tsx                                 |
|                                                                 |
| │ └── canteen/                                                  |
|                                                                 |
| │ ├── DailyReportPage.tsx                                       |
|                                                                 |
| │ └── ConsumptionPage.tsx                                       |
|                                                                 |
| │                                                               |
|                                                                 |
| ├── components/                                                 |
|                                                                 |
| │ ├── layout/                                                   |
|                                                                 |
| │ │ ├── AppLayout.tsx ← Ant Design Layout (Sider + Header +     |
| Content)                                                        |
|                                                                 |
| │ │ └── SidebarMenu.tsx ← Role-filtered Ant Design Menu         |
|                                                                 |
| │ ├── common/                                                   |
|                                                                 |
| │ │ ├── PageHeader.tsx                                          |
|                                                                 |
| │ │ ├── StatusBadge.tsx ← Color-coded status chips              |
|                                                                 |
| │ │ ├── ConfirmModal.tsx                                        |
|                                                                 |
| │ │ └── ErrorBoundary.tsx                                       |
|                                                                 |
| │ └── forms/                                                    |
|                                                                 |
| │ └── (form components per module)                              |
|                                                                 |
| │                                                               |
|                                                                 |
| └── types/                                                      |
|                                                                 |
| └── (TypeScript interfaces matching API response shapes)        |
+-----------------------------------------------------------------+

**7.2 Axios Interceptor Design**

+-----------------------------------------------------------------+
| // src/api/apiClient.ts                                         |
|                                                                 |
| const apiClient = axios.create({                                |
|                                                                 |
| baseURL: import.meta.env.VITE_API_BASE_URL \|\|                 |
| \'http://localhost:8080/api/v1\',                               |
|                                                                 |
| withCredentials: true, // sends httpOnly refresh cookie on      |
| every request                                                   |
|                                                                 |
| timeout: 15000,                                                 |
|                                                                 |
| });                                                             |
|                                                                 |
| // REQUEST INTERCEPTOR: Attach JWT to every outgoing request    |
|                                                                 |
| apiClient.interceptors.request.use((config) =\> {               |
|                                                                 |
| const token = useAuthStore.getState().accessToken;              |
|                                                                 |
| if (token) {                                                    |
|                                                                 |
| config.headers.Authorization = \`Bearer \${token}\`;            |
|                                                                 |
| }                                                               |
|                                                                 |
| return config;                                                  |
|                                                                 |
| });                                                             |
|                                                                 |
| // RESPONSE INTERCEPTOR: Silent token refresh on 401            |
|                                                                 |
| let isRefreshing = false;                                       |
|                                                                 |
| let failedQueue: Array\<(token: string) =\> void\> = \[\];      |
|                                                                 |
| apiClient.interceptors.response.use(                            |
|                                                                 |
| (response) =\> response,                                        |
|                                                                 |
| async (error) =\> {                                             |
|                                                                 |
| const originalRequest = error.config;                           |
|                                                                 |
| if (error.response?.status === 401 && !originalRequest.\_retry) |
| {                                                               |
|                                                                 |
| if (isRefreshing) {                                             |
|                                                                 |
| // Queue subsequent requests until refresh completes            |
|                                                                 |
| return new Promise((resolve) =\> {                              |
|                                                                 |
| failedQueue.push((token) =\> {                                  |
|                                                                 |
| originalRequest.headers.Authorization = \`Bearer \${token}\`;   |
|                                                                 |
| resolve(apiClient(originalRequest));                            |
|                                                                 |
| });                                                             |
|                                                                 |
| });                                                             |
|                                                                 |
| }                                                               |
|                                                                 |
| originalRequest.\_retry = true;                                 |
|                                                                 |
| isRefreshing = true;                                            |
|                                                                 |
| try {                                                           |
|                                                                 |
| await useAuthStore.getState().refreshToken();                   |
|                                                                 |
| const newToken = useAuthStore.getState().accessToken!;          |
|                                                                 |
| failedQueue.forEach(cb =\> cb(newToken));                       |
|                                                                 |
| failedQueue = \[\];                                             |
|                                                                 |
| originalRequest.headers.Authorization = \`Bearer                |
| \${newToken}\`;                                                 |
|                                                                 |
| return apiClient(originalRequest);                              |
|                                                                 |
| } catch {                                                       |
|                                                                 |
| useAuthStore.getState().logout();                               |
|                                                                 |
| window.location.href = \'/login\';                              |
|                                                                 |
| } finally {                                                     |
|                                                                 |
| isRefreshing = false;                                           |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
|                                                                 |
| return Promise.reject(error);                                   |
|                                                                 |
| }                                                               |
|                                                                 |
| );                                                              |
+-----------------------------------------------------------------+

**7.3 Routing Design**

+-----------------------------------------------------------------+
| // src/routes/AppRoutes.tsx                                     |
|                                                                 |
| \<Routes\>                                                      |
|                                                                 |
| {/\* Public routes \*/}                                         |
|                                                                 |
| \<Route path=\'/login\' element={\<LoginPage /\>} /\>           |
|                                                                 |
| \<Route path=\'/verify-otp\' element={\<OtpVerifyPage /\>} /\>  |
|                                                                 |
| \<Route path=\'/unauthorized\' element={\<UnauthorizedPage /\>} |
| /\>                                                             |
|                                                                 |
| {/\* Protected routes --- all roles \*/}                        |
|                                                                 |
| \<Route element={\<PrivateRoute /\>}\>                          |
|                                                                 |
| \<Route element={\<AppLayout /\>}\>                             |
|                                                                 |
| \<Route path=\'/dashboard\' element={\<DashboardPage /\>} /\>   |
|                                                                 |
| {/\* Admin only \*/}                                            |
|                                                                 |
| \<Route element={\<RoleRoute roles={\[\'ROLE_ADMIN\'\]} /\>}\>  |
|                                                                 |
| \<Route path=\'/admin/users\' element={\<UserListPage /\>} /\>  |
|                                                                 |
| \<Route path=\'/admin/users/create\' element={\<UserCreatePage  |
| /\>} /\>                                                        |
|                                                                 |
| \<Route path=\'/admin/audit\' element={\<AuditLogPage /\>} /\>  |
|                                                                 |
| \</Route\>                                                      |
|                                                                 |
| {/\* Store Manager \*/}                                         |
|                                                                 |
| \<Route element={\<RoleRoute                                    |
| roles={\[\'ROLE_ADMIN\',\'ROLE_STORE_MANAGER\'\]} /\>}\>        |
|                                                                 |
| \<Route path=\'/store/items\' element={\<ItemListPage /\>} /\>  |
|                                                                 |
| \<Route path=\'/store/purchase-orders\' element={\<POListPage   |
| /\>} /\>                                                        |
|                                                                 |
| \<Route path=\'/store/challans\' element={\<ChallanListPage     |
| /\>} /\>                                                        |
|                                                                 |
| \<Route path=\'/store/stock\' element={\<StockDashboardPage     |
| /\>} /\>                                                        |
|                                                                 |
| \</Route\>                                                      |
|                                                                 |
| {/\* Kitchen Manager \*/}                                       |
|                                                                 |
| \<Route element={\<RoleRoute                                    |
| roles={\[\'ROLE_ADMIN\',\'ROLE_KITCHEN_MANAGER\'\]} /\>}\>      |
|                                                                 |
| \<Route path=\'/kitchen/recipes\' element={\<RecipeListPage     |
| /\>} /\>                                                        |
|                                                                 |
| \<Route path=\'/kitchen/production\'                            |
| element={\<ProductionOrderPage /\>} /\>                         |
|                                                                 |
| \</Route\>                                                      |
|                                                                 |
| {/\* Canteen Manager \*/}                                       |
|                                                                 |
| \<Route element={\<RoleRoute                                    |
| roles={\[\'ROLE_ADMIN\',\'ROLE_CANTEEN_MANAGER\'\]} /\>}\>      |
|                                                                 |
| \<Route path=\'/canteen/daily-reports\'                         |
| element={\<DailyReportPage /\>} /\>                             |
|                                                                 |
| \<Route path=\'/canteen/consumption\'                           |
| element={\<ConsumptionPage /\>} /\>                             |
|                                                                 |
| \</Route\>                                                      |
|                                                                 |
| \</Route\>                                                      |
|                                                                 |
| \</Route\>                                                      |
|                                                                 |
| \<Route path=\'\*\' element={\<Navigate to=\'/login\' /\>} /\>  |
|                                                                 |
| \</Routes\>                                                     |
+-----------------------------------------------------------------+

**8. CONFIGURATION REFERENCE**

**8.1 Spring Security Config (per service)**

+-----------------------------------------------------------------+
| \@Configuration                                                 |
|                                                                 |
| \@EnableMethodSecurity // enables \@PreAuthorize                |
|                                                                 |
| public class SecurityConfig {                                   |
|                                                                 |
| \@Bean                                                          |
|                                                                 |
| public SecurityFilterChain filterChain(HttpSecurity http)       |
| throws Exception {                                              |
|                                                                 |
| return http                                                     |
|                                                                 |
| .csrf(AbstractHttpConfigurer::disable) // JWT = stateless, no   |
| CSRF needed                                                     |
|                                                                 |
| .sessionManagement(sm -\>                                       |
|                                                                 |
| sm.sessionCreationPolicy(SessionCreationPolicy.STATELESS))      |
|                                                                 |
| .authorizeHttpRequests(auth -\> auth                            |
|                                                                 |
| .requestMatchers(\"/api/v1/auth/\*\*\").permitAll()             |
|                                                                 |
| .requestMatchers(\"/actuator/health\",                          |
| \"/actuator/info\").permitAll()                                 |
|                                                                 |
| .anyRequest().authenticated()                                   |
|                                                                 |
| )                                                               |
|                                                                 |
| .addFilterBefore(jwtAuthenticationFilter,                       |
|                                                                 |
| UsernamePasswordAuthenticationFilter.class)                     |
|                                                                 |
| .build();                                                       |
|                                                                 |
| }                                                               |
|                                                                 |
| \@Bean                                                          |
|                                                                 |
| public PasswordEncoder passwordEncoder() {                      |
|                                                                 |
| return new BCryptPasswordEncoder(12); // cost factor 12         |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**8.2 Kafka Producer & Consumer Bean Configuration**

+-----------------------------------------------------------------+
| // KafkaProducerConfig.java (all producer services)             |
|                                                                 |
| \@Configuration                                                 |
|                                                                 |
| public class KafkaProducerConfig {                              |
|                                                                 |
| \@Bean                                                          |
|                                                                 |
| public ProducerFactory\<String, Object\> producerFactory() {    |
|                                                                 |
| Map\<String, Object\> props = new HashMap\<\>();                |
|                                                                 |
| props.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG,              |
| bootstrapServers);                                              |
|                                                                 |
| props.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG,           |
| StringSerializer.class);                                        |
|                                                                 |
| props.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG,         |
| JsonSerializer.class);                                          |
|                                                                 |
| props.put(ProducerConfig.ACKS_CONFIG, \"all\");                 |
|                                                                 |
| props.put(ProducerConfig.RETRIES_CONFIG, 3);                    |
|                                                                 |
| return new DefaultKafkaProducerFactory\<\>(props);              |
|                                                                 |
| }                                                               |
|                                                                 |
| \@Bean                                                          |
|                                                                 |
| public KafkaTemplate\<String, Object\> kafkaTemplate() {        |
|                                                                 |
| return new KafkaTemplate\<\>(producerFactory());                |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
|                                                                 |
| // KafkaConsumerConfig.java (notification-service,              |
| audit-service)                                                  |
|                                                                 |
| \@Configuration                                                 |
|                                                                 |
| public class KafkaConsumerConfig {                              |
|                                                                 |
| \@Bean                                                          |
|                                                                 |
| public ConsumerFactory\<String, Object\> consumerFactory() {    |
|                                                                 |
| Map\<String, Object\> props = new HashMap\<\>();                |
|                                                                 |
| props.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG,              |
| bootstrapServers);                                              |
|                                                                 |
| props.put(ConsumerConfig.GROUP_ID_CONFIG, groupId); //          |
| notification-service                                            |
|                                                                 |
| props.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG,              |
| \"earliest\");                                                  |
|                                                                 |
| props.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, false);     |
|                                                                 |
| props.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG,         |
| StringDeserializer.class);                                      |
|                                                                 |
| props.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG,       |
| JsonDeserializer.class);                                        |
|                                                                 |
| props.put(JsonDeserializer.TRUSTED_PACKAGES, \"com.cms.\*\");   |
|                                                                 |
| return new DefaultKafkaConsumerFactory\<\>(props);              |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
|                                                                 |
| // Usage in notification-service:                               |
|                                                                 |
| \@KafkaListener(topics =                                        |
| {\"otp-generated\",\"stock-low\",\"po-sent\",                   |
|                                                                 |
| \"po-received\",\"challan-dispatched\",\"challan-received\"},   |
|                                                                 |
| groupId = \"notification-service\")                             |
|                                                                 |
| public void handleEvent(ConsumerRecord\<String, Object\>        |
| record) {                                                       |
|                                                                 |
| notificationStrategy.process(record.topic(), record.value());   |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

  CMS Engineering   Technical Lead      Solution        June 2026
        Team                           Architect     
  ---------------- ---------------- ---------------- ----------------
