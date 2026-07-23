**CANTEEN MANAGEMENT SYSTEM (CMS)**

**SECURITY DESIGN DOCUMENT**

Document No: CMS-SDD-012

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026       CMS Security     Initial Draft
                                          Team       
  ---------------- ---------------- ---------------- -----------------

**1. SECURITY OVERVIEW**

**1.1 Purpose**

This Security Design Document defines the complete security architecture
of the Canteen Management System (CMS). It covers authentication
mechanisms, authorization model, JWT token design, session lifecycle
management, input validation controls, transport security, secret
management, audit logging, and OWASP Top 10 mitigation controls. This
document is the reference for security reviews, penetration testing
scoping, and compliance audits.

**1.2 Security Principles**

- Defense in Depth: Multiple independent security layers --- TLS at
  ingress, JWT at gateway, RBAC at method level, DB-level constraints,
  and audit logging.

- Zero Trust at Perimeter: No client ever calls a microservice directly.
  All traffic enters through the API Gateway which enforces
  authentication, rate limiting, and correlation tracking before
  forwarding.

- Least Privilege: Each role has the minimum permissions required for
  its function. No role has universal access. Admin cannot delete its
  own account or modify its own role.

- Fail Secure: On any security check failure (invalid JWT, rate limit
  exceeded, insufficient stock), the system returns an explicit error
  and denies the operation. No partial execution.

- Immutable Audit Trail: Every state-changing operation is captured in
  the audit-service (MongoDB, 90-day TTL, append-only). Audit records
  are never updated or deleted.

- No Secrets in Code: All credentials, JWT signing keys, and API
  passwords are externalized via Spring Cloud Config with encryption. No
  secrets appear in source control.

**1.3 Security Control Summary**

  ------------------- -------------- -----------------------------------
  **Security Domain**  **Control**           **Implementation**

     **Identity &       Two-Factor   BCrypt(12) password + 6-digit email
   Authentication**                  OTP via Kafka/notification-service

       **Session      Stateless JWT     HS256 access token (15 min) +
     Management**                      httpOnly refresh token (7 days)

        **Token           Redis        jti stored in Redis on logout;
     Revocation**       Blacklist    gateway rejects blacklisted tokens

   **Authorization**       RBAC       Spring Security \@PreAuthorize; 6
                                       roles with explicit permission
                                                   matrix

   **Rate Limiting**    Redis Lua    Per-IP login (5/min), per-email OTP
                                      (3/5min), per-user API (100/min)

      **Transport        TLS 1.2+         Nginx TLS termination in
      Security**                      production; HTTPS enforced; HSTS
                                                   header

        **Input            Bean       Jakarta Validation annotations on
     Validation**       Validation       all DTOs; custom validators

       **Secret         Encrypted    Spring Cloud Config + {cipher} AES
     Management**         Config      encryption; no plaintext secrets

   **Audit Logging**     Kafka +     All write operations publish audit
                         MongoDB     events; 90-day immutable retention

       **CORS**       Gateway Policy  Allow-list of known origins only;
                                          no wildcard in production

   **OWASP Top 10**      Multiple       See Section 8 for full OWASP
                         Controls                  mapping
  ------------------- -------------- -----------------------------------

**2. AUTHENTICATION DESIGN**

**2.1 Two-Factor Authentication Flow**

CMS implements a mandatory two-factor authentication mechanism for all
users. Factor 1 is a BCrypt-hashed password. Factor 2 is a 6-digit
time-limited OTP delivered via email. Both factors must succeed for a
JWT to be issued.

+-----------------------------------------------------------------+
| Factor 1: Password Verification                                 |
|                                                                 |
| ─────────────────────────────────────────────────────────       |
|                                                                 |
| User submits: { email, password }                               |
|                                                                 |
| System: BCryptPasswordEncoder.matches(plaintext, storedHash)    |
|                                                                 |
| Cost Factor: 12 (approx 300ms per comparison --- brute-force    |
| resistant)                                                      |
|                                                                 |
| On failure: 401 Unauthorized (generic message --- no user       |
| enumeration)                                                    |
|                                                                 |
| Rate limit: 5 attempts / 60 seconds / IP (Redis:                |
| rate:login:{ip})                                                |
|                                                                 |
| On limit breach: 429 Too Many Requests + Retry-After: 60        |
|                                                                 |
| Factor 2: Email OTP                                             |
|                                                                 |
| ─────────────────────────────────────────────────────────       |
|                                                                 |
| System: SecureRandom.nextInt(900000) + 100000 → 6-digit OTP     |
|                                                                 |
| Storage: Redis SET otp:{email} {otp} EX 300 (5-minute TTL)      |
|                                                                 |
| Delivery: Kafka event \'otp-generated\' → notification-service  |
| → JavaMailSender                                                |
|                                                                 |
| Verification: constant-time string comparison                   |
| (MessageDigest.isEqual)                                         |
|                                                                 |
| On success: DEL otp:{email} from Redis (one-time use)           |
|                                                                 |
| On failure: 401 Invalid or expired OTP                          |
|                                                                 |
| Rate limit: 3 requests / 300 seconds / email (rate:otp:{email}) |
+-----------------------------------------------------------------+

**2.2 Password Policy**

  --------------------- --------------------------------------------
        **Rule**                     **Specification**

   **Minimum Length**                   8 characters

   **Maximum Length**    64 characters (prevents BCrypt DoS on very
                                        long inputs)

     **Complexity**       At least 1 uppercase letter, 1 lowercase
                            letter, 1 digit, 1 special character
                                       (!@#\$%\^&\*)

  **Hashing Algorithm**           BCrypt (Spring Security
                          BCryptPasswordEncoder). Cost factor: 12.

    **Hash Storage**     Only the BCrypt hash is stored. Plain-text
                          password is never persisted, logged, or
                             transmitted after initial receipt.

   **Password Change**       Requires the current password for
                        verification before accepting new password.

     **Admin Reset**    ROLE_ADMIN can set a temporary password for
                           a user. User must change on next login
                           (future enhancement --- not Phase 1).

    **Common Password    Future Phase 2 enhancement: check against
         Block**               HIBP (Have I Been Pwned) API.
  --------------------- --------------------------------------------

**2.3 BCrypt Implementation**

+------------------------------------------------------------------+
| // Password hashing on user creation / password change:          |
|                                                                  |
| \@Bean                                                           |
|                                                                  |
| public PasswordEncoder passwordEncoder() {                       |
|                                                                  |
| return new BCryptPasswordEncoder(12);                            |
|                                                                  |
| // Cost 12 ≈ 300ms per hash on modern hardware                   |
|                                                                  |
| // Makes brute-force of 1M passwords take \~83 hours on single   |
| core                                                             |
|                                                                  |
| }                                                                |
|                                                                  |
| // Hash on create:                                               |
|                                                                  |
| user.setPassword(passwordEncoder.encode(request.getPassword())); |
|                                                                  |
| // Verify on login:                                              |
|                                                                  |
| if (!passwordEncoder.matches(request.getPassword(),              |
| user.getPassword())) {                                           |
|                                                                  |
| throw new BadCredentialsException(\"Invalid credentials\");      |
|                                                                  |
| // Generic message prevents user enumeration via error           |
| differentiation                                                  |
|                                                                  |
| }                                                                |
+------------------------------------------------------------------+

**3. JWT TOKEN DESIGN**

**3.1 Token Architecture**

  ---------------- ---------------- --------------------------------
    **Property**   **Access Token**        **Refresh Token**

   **Algorithm**        HS256             HS256 (HMAC-SHA256)
                    (HMAC-SHA256)   

  **Signing Key**   512-bit secret          Same signing key
                     from Spring    
                     Cloud Config   
                    (encrypted at   
                        rest)       

     **Expiry**    15 minutes (900      7 days (604,800 seconds)
                       seconds)     

     **Storage        JavaScript           httpOnly, Secure,
     (Client)**    memory (Zustand       SameSite=Strict cookie
                    store) --- NOT  
                     localStorage   

   **Transport**    Authorization:   Automatically sent with every
                   Bearer \<token\>        request via cookie
                        header      

   **Revocation**  Redis blacklist       Redis blacklist by jti
                      by jti (on    
                    logout, admin   
                    force-revoke)   

     **Claims**      sub, userId,   sub (email only), jti, iat, exp
                   role, jti, iat,         --- no role claim
                         exp        

    **Purpose**          API         Silent token refresh only ---
                    authentication   sent to /auth/refresh endpoint
                       on every     
                      protected     
                       request      
  ---------------- ---------------- --------------------------------

**3.2 JWT Payload Structure**

+-----------------------------------------------------------------+
| // Access Token Claims (decoded example):                       |
|                                                                 |
| {                                                               |
|                                                                 |
| \"sub\": \"admin@cms.org\", // Subject: user email              |
|                                                                 |
| \"userId\": \"550e8400-e29b-41d4-a716-446655440000\", // UUID   |
|                                                                 |
| \"role\": \"ROLE_ADMIN\", // Single role (CMS uses single role  |
| per user)                                                       |
|                                                                 |
| \"jti\": \"770e8400-e29b-41d4-a716-446655440001\", // JWT ID    |
| (UUID v4, unique per token)                                     |
|                                                                 |
| \"iat\": 1718444800, // Issued At (Unix timestamp)              |
|                                                                 |
| \"exp\": 1718445700 // Expiry = iat + 900 seconds               |
|                                                                 |
| }                                                               |
|                                                                 |
| // Refresh Token Claims:                                        |
|                                                                 |
| {                                                               |
|                                                                 |
| \"sub\": \"admin@cms.org\",                                     |
|                                                                 |
| \"jti\": \"880e8400-e29b-41d4-a716-446655440002\", // Different |
| jti from access token                                           |
|                                                                 |
| \"iat\": 1718444800,                                            |
|                                                                 |
| \"exp\": 1719049600 // Expiry = iat + 604800 seconds (7 days)   |
|                                                                 |
| }                                                               |
|                                                                 |
| // Gateway injects from access token claims into downstream     |
| service headers:                                                |
|                                                                 |
| // X-User-Id: 550e8400-e29b-41d4-a716-446655440000              |
|                                                                 |
| // X-User-Role: ROLE_ADMIN                                      |
|                                                                 |
| // X-User-Email: admin@cms.org                                  |
+-----------------------------------------------------------------+

**3.3 Token Validation Logic**

+-----------------------------------------------------------------+
| public boolean validateToken(String token) {                    |
|                                                                 |
| try {                                                           |
|                                                                 |
| Claims claims = Jwts.parserBuilder()                            |
|                                                                 |
| .setSigningKey(getSigningKey()) // HMAC-SHA256 key              |
|                                                                 |
| .build()                                                        |
|                                                                 |
| .parseClaimsJws(token)                                          |
|                                                                 |
| .getBody();                                                     |
|                                                                 |
| // Check 1: Signature validity (handled by parserBuilder ---    |
| throws if invalid)                                              |
|                                                                 |
| // Check 2: Expiry (handled by parserBuilder --- throws         |
| ExpiredJwtException)                                            |
|                                                                 |
| // Check 3: Redis blacklist (most critical for                  |
| logout/revocation)                                              |
|                                                                 |
| String jti = claims.getId();                                    |
|                                                                 |
| if (tokenBlacklistService.isBlacklisted(jti)) {                 |
|                                                                 |
| log.warn(\"Rejected blacklisted token jti={}\", jti);           |
|                                                                 |
| return false;                                                   |
|                                                                 |
| }                                                               |
|                                                                 |
| return true;                                                    |
|                                                                 |
| } catch (ExpiredJwtException e) {                               |
|                                                                 |
| log.debug(\"Token expired: {}\", e.getMessage());               |
|                                                                 |
| return false;                                                   |
|                                                                 |
| } catch (JwtException e) {                                      |
|                                                                 |
| log.warn(\"Invalid token: {}\", e.getMessage());                |
|                                                                 |
| return false;                                                   |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**3.4 Token Blacklist Design**

+-----------------------------------------------------------------+
| // TokenBlacklistService.java                                   |
|                                                                 |
| \@Service                                                       |
|                                                                 |
| public class TokenBlacklistService {                            |
|                                                                 |
| private final StringRedisTemplate redis;                        |
|                                                                 |
| // On logout: blacklist the access token jti                    |
|                                                                 |
| public void blacklistToken(String jti, long                     |
| remainingTtlSeconds) {                                          |
|                                                                 |
| redis.opsForValue().set(                                        |
|                                                                 |
| \"blacklist:\" + jti,                                           |
|                                                                 |
| \"revoked\",                                                    |
|                                                                 |
| Duration.ofSeconds(remainingTtlSeconds)                         |
|                                                                 |
| // TTL = remaining token lifetime so Redis auto-expires         |
|                                                                 |
| // when the token would have expired anyway                     |
|                                                                 |
| );                                                              |
|                                                                 |
| }                                                               |
|                                                                 |
| // On every protected request (called inside validateToken):    |
|                                                                 |
| public boolean isBlacklisted(String jti) {                      |
|                                                                 |
| return Boolean.TRUE.equals(redis.hasKey(\"blacklist:\" + jti)); |
|                                                                 |
| }                                                               |
|                                                                 |
| // Force-logout all sessions for a user (admin capability):     |
|                                                                 |
| public void blacklistAllForUser(String userId, long             |
| maxTtlSeconds) {                                                |
|                                                                 |
| redis.opsForValue().set(                                        |
|                                                                 |
| \"blacklist:user:\" + userId,                                   |
|                                                                 |
| \"force-logout\",                                               |
|                                                                 |
| Duration.ofSeconds(maxTtlSeconds)                               |
|                                                                 |
| );                                                              |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
|                                                                 |
| // Additional check in validateToken for user-level blacklist:  |
|                                                                 |
| String userId = claims.get(\"userId\", String.class);           |
|                                                                 |
| if (tokenBlacklistService.isUserBlacklisted(userId)) {          |
|                                                                 |
| return false; // All tokens for this user are revoked           |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**4. AUTHORIZATION MODEL**

**4.1 Role Definitions**

  -------------------------- -------------------------------------------------
           **Role**                         **Scope of Access**

        **ROLE_ADMIN**              Full system access. User management
                                (create/update/toggle users). Can view all
                             modules. Approves/rejects daily reports. Reviews
                              audit logs. Cannot delete their own account or
                                          modify their own role.

    **ROLE_STORE_MANAGER**             Full access to store module:
                                item/category/location/supplier master, PO
                                 lifecycle (create→send→receive), challan
                              lifecycle (create→dispatch→receive), stock and
                                               ledger views.

   **ROLE_KITCHEN_MANAGER**  Full access to kitchen module: recipe management,
                                production order lifecycle, kitchen stock,
                                    kitchen transfers, kitchen ledger.

   **ROLE_CANTEEN_MANAGER**     Full access to canteen module: menu items,
                                  preparation orders, consumption/wastage
                                  recording, daily report generation and
                                      submission, canteen transfers.

   **ROLE_ACCOUNT_MANAGER**    Planned (account-service not yet built). Will
                                  have access to bill management, payment
                                         recording, vendor ledger.

        **ROLE_USER**          Reserved. Read-only access to own profile. No
                                module-level access. Future Phase: canteen
                                          ordering by employees.
  -------------------------- -------------------------------------------------

**4.2 Method-Level Security with \@PreAuthorize**

+-----------------------------------------------------------------+
| // UserController.java --- ROLE_ADMIN only for user management  |
|                                                                 |
| \@GetMapping                                                    |
|                                                                 |
| \@PreAuthorize(\"hasRole(\'ADMIN\')\")                          |
|                                                                 |
| public ResponseEntity\<Page\<UserResponse\>\> listUsers(\...) { |
| \... }                                                          |
|                                                                 |
| \@PostMapping                                                   |
|                                                                 |
| \@PreAuthorize(\"hasRole(\'ADMIN\')\")                          |
|                                                                 |
| public ResponseEntity\<UserResponse\> createUser(\...) { \... } |
|                                                                 |
| // StockController.java --- Admin and Store Manager             |
|                                                                 |
| \@GetMapping                                                    |
|                                                                 |
| \@PreAuthorize(\"hasAnyRole(\'ADMIN\',\'STORE_MANAGER\')\")     |
|                                                                 |
| public ResponseEntity\<Page\<StockResponse\>\> getStock(\...) { |
| \... }                                                          |
|                                                                 |
| // PurchaseOrderController.java --- Store Manager creates,      |
| Admin can view                                                  |
|                                                                 |
| \@PostMapping                                                   |
|                                                                 |
| \@PreAuthorize(\"hasRole(\'STORE_MANAGER\')\")                  |
|                                                                 |
| public ResponseEntity\<PurchaseOrderResponse\> createPO(\...) { |
| \... }                                                          |
|                                                                 |
| \@PatchMapping(\"/{id}/send\")                                  |
|                                                                 |
| \@PreAuthorize(\"hasRole(\'STORE_MANAGER\')\")                  |
|                                                                 |
| public ResponseEntity\<PurchaseOrderResponse\> sendPO(\...) {   |
| \... }                                                          |
|                                                                 |
| // DailyReportController.java --- Canteen Manager submits,      |
| Admin approves                                                  |
|                                                                 |
| \@PatchMapping(\"/{id}/submit\")                                |
|                                                                 |
| \@PreAuthorize(\"hasRole(\'CANTEEN_MANAGER\')\")                |
|                                                                 |
| public ResponseEntity\<?\> submitReport(\...) { \... }          |
|                                                                 |
| \@PatchMapping(\"/{id}/approve\")                               |
|                                                                 |
| \@PreAuthorize(\"hasRole(\'ADMIN\')\")                          |
|                                                                 |
| public ResponseEntity\<?\> approveReport(\...) { \... }         |
|                                                                 |
| // Self-service: any authenticated user can see their own       |
| profile                                                         |
|                                                                 |
| \@GetMapping(\"/me\")                                           |
|                                                                 |
| \@PreAuthorize(\"isAuthenticated()\")                           |
|                                                                 |
| public ResponseEntity\<UserResponse\> getMyProfile(\...) { \... |
| }                                                               |
+-----------------------------------------------------------------+

**4.3 Resource Ownership Constraints**

Beyond role-level access, certain resources implement ownership
constraints enforced at the service layer (not just annotation level):

- A ROLE_ADMIN cannot change their own role (UserService checks if
  request.userId == target.userId and throws
  ForbiddenOperationException).

- A ROLE_ADMIN cannot deactivate their own account (same self-protection
  check).

- A ROLE_CANTEEN_MANAGER can only generate/submit daily reports for the
  canteen location assigned to them (canteen_id match against user\'s
  managed canteen --- future enhancement; Phase 1 trusts the canteenId
  in request).

- A ROLE_STORE_MANAGER can only operate on locations they are assigned
  to (Phase 2 enhancement --- Phase 1 allows all active locations).

**5. RATE LIMITING DESIGN**

**5.1 Rate Limit Controls**

  ------------------- ------------- ------------ ---------------------------
     **Endpoint /       **Limit**    **Window**   **Redis Key & Behavior**
        Scope**                                  

   POST /auth/login        **5       60 seconds  rate:login:{ip}. On breach:
       (per IP)        attempts**                  429 + Retry-After: 60.
                                                 Protects against credential
                                                          stuffing.

         POST              **3      300 seconds     rate:otp:{email}. On
   /auth/request-otp   requests**                breach: 429 + Retry-After:
      (per email)                                300. Prevents OTP spam and
                                                        SMS bombing.

    All /auth/\*\*        **20       60 seconds    rate:auth:{ip}. General
  endpoints (per IP)   requests**                 auth endpoint protection.

   All authenticated      **100      60 seconds  rate:api:{userId}. Prevents
    endpoints (per     requests**                API abuse by authenticated
        userId)                                            users.

   POST /users (per       **10      300 seconds   rate:usercreate:{userId}.
      admin user)      creations**                  Prevents bulk account
                                                      creation attacks.
  ------------------- ------------- ------------ ---------------------------

**5.2 Redis Lua Script for Atomic Rate Limiting**

+-----------------------------------------------------------------+
| \-- rateLimiter.lua                                             |
|                                                                 |
| \-- KEYS\[1\] = Redis key (e.g. rate:login:192.168.1.1)         |
|                                                                 |
| \-- ARGV\[1\] = window duration in seconds                      |
|                                                                 |
| \-- ARGV\[2\] = max allowed requests                            |
|                                                                 |
| \-- Returns: current count after increment                      |
|                                                                 |
| local current = redis.call(\'INCR\', KEYS\[1\])                 |
|                                                                 |
| if current == 1 then                                            |
|                                                                 |
| redis.call(\'EXPIRE\', KEYS\[1\], ARGV\[1\])                    |
|                                                                 |
| end                                                             |
|                                                                 |
| return current                                                  |
|                                                                 |
| \-- Java execution:                                             |
|                                                                 |
| Long count = redisTemplate.execute(                             |
|                                                                 |
| new DefaultRedisScript\<\>(RATE_LIMIT_SCRIPT, Long.class),      |
|                                                                 |
| List.of(key), // KEYS\[1\]                                      |
|                                                                 |
| String.valueOf(windowSeconds) // ARGV\[1\]                      |
|                                                                 |
| );                                                              |
|                                                                 |
| if (count \> limit) {                                           |
|                                                                 |
| throw new RateLimitExceededException(windowSeconds);            |
|                                                                 |
| // GlobalExceptionHandler maps this to HTTP 429 + Retry-After   |
| header                                                          |
|                                                                 |
| }                                                               |
|                                                                 |
| // Why Lua script?                                              |
|                                                                 |
| // Atomic INCR + EXPIRE prevents race conditions in concurrent  |
| environments.                                                   |
|                                                                 |
| // Plain Java INCR → check → EXPIRE is NOT atomic and can be    |
| exploited.                                                      |
+-----------------------------------------------------------------+

**6. INPUT VALIDATION & INJECTION PREVENTION**

**6.1 Request Validation Strategy**

All incoming request data is validated at the DTO layer using Jakarta
Bean Validation annotations before reaching service logic. The
GlobalExceptionHandler (in common-security) catches
MethodArgumentNotValidException and returns a standardized 400 error
with field-level details.

+---------------------------------------------------------------------------+
| // Example: CreateUserRequest.java                                        |
|                                                                           |
| public class CreateUserRequest {                                          |
|                                                                           |
| \@NotBlank(message = \"First name is required\")                          |
|                                                                           |
| \@Size(min = 1, max = 100, message = \"First name must be 1-100           |
| characters\")                                                             |
|                                                                           |
| \@Pattern(regexp = \"\^\[a-zA-Z\\\\s\\\\-\'\]+\$\", message = \"First     |
| name contains invalid characters\")                                       |
|                                                                           |
| private String firstName;                                                 |
|                                                                           |
| \@NotBlank(message = \"Email is required\")                               |
|                                                                           |
| \@Email(message = \"Must be a valid email address\")                      |
|                                                                           |
| \@Size(max = 255, message = \"Email must not exceed 255 characters\")     |
|                                                                           |
| private String email;                                                     |
|                                                                           |
| \@NotBlank(message = \"Password is required\")                            |
|                                                                           |
| \@Size(min = 8, max = 64, message = \"Password must be 8-64 characters\") |
|                                                                           |
| \@Pattern(                                                                |
|                                                                           |
| regexp =                                                                  |
| \"\^(?=.\*\[a-z\])(?=.\*\[A-Z\])(?=.\*\\\\d)(?=.\*\[!@#\$%\^&\*\]).+\$\", |
|                                                                           |
| message = \"Password must contain uppercase, lowercase, digit, and        |
| special character\"                                                       |
|                                                                           |
| )                                                                         |
|                                                                           |
| private String password;                                                  |
|                                                                           |
| \@NotNull(message = \"Role is required\")                                 |
|                                                                           |
| \@ValidRole // Custom annotation --- validates against allowed role enum  |
| values                                                                    |
|                                                                           |
| private String role;                                                      |
|                                                                           |
| }                                                                         |
|                                                                           |
| // Controller: \@Valid triggers Bean Validation                           |
|                                                                           |
| \@PostMapping                                                             |
|                                                                           |
| \@PreAuthorize(\"hasRole(\'ADMIN\')\")                                    |
|                                                                           |
| public ResponseEntity\<UserResponse\> createUser(                         |
|                                                                           |
| \@RequestBody \@Valid CreateUserRequest request) { \... }                 |
+---------------------------------------------------------------------------+

**6.2 SQL Injection Prevention**

- All database queries use JPA (JPQL / Spring Data Query Methods) or
  named parameters. Raw SQL is never concatenated with user input.

- Spring Data JPA repositories automatically use parameterized queries.
  \@Query annotations with named parameters (:param) are used for custom
  queries.

- Flyway migration scripts are developer-written and never contain user
  input. No dynamic SQL in migrations.

+-----------------------------------------------------------------+
| // SAFE: JPA named parameter (parameterized query)              |
|                                                                 |
| \@Query(\"SELECT u FROM User u WHERE u.email = :email AND       |
| u.isEnabled = true\")                                           |
|                                                                 |
| Optional\<User\> findActiveByEmail(@Param(\"email\") String     |
| email);                                                         |
|                                                                 |
| // SAFE: Spring Data method name derivation (generates          |
| parameterized SQL)                                              |
|                                                                 |
| Optional\<User\> findByEmailAndIsEnabled(String email, boolean  |
| isEnabled);                                                     |
|                                                                 |
| // NEVER DO THIS (vulnerable to SQL injection --- not present   |
| in CMS codebase):                                               |
|                                                                 |
| // entityManager.createNativeQuery(\"SELECT \* FROM users WHERE |
| email = \'\" + email + \"\'\");                                 |
+-----------------------------------------------------------------+

**6.3 MongoDB Injection Prevention**

- Spring Data MongoDB uses typed query objects (Criteria, Query) ---
  never raw query string construction.

- User-supplied filter values (e.g., ?status=SENT in audit log queries)
  are validated against enum whitelists before being used in queries.

+-----------------------------------------------------------------+
| // SAFE: Typed MongoDB query                                    |
|                                                                 |
| Query query = new Query();                                      |
|                                                                 |
| query.addCriteria(Criteria.where(\"status\").is(status)); //    |
| \'status\' is a validated enum                                  |
|                                                                 |
| query.addCriteria(Criteria.where(\"userId\").is(userId)); //    |
| \'userId\' is validated UUID                                    |
|                                                                 |
| List\<AuditLog\> logs = mongoTemplate.find(query,               |
| AuditLog.class);                                                |
|                                                                 |
| // Enum validation prevents injection via status parameter:     |
|                                                                 |
| NotificationStatus validStatus =                                |
| NotificationStatus.valueOf(statusParam);                        |
|                                                                 |
| // Throws IllegalArgumentException if not a valid enum → caught |
| as 400 Bad Request                                              |
+-----------------------------------------------------------------+

**7. TRANSPORT SECURITY & SECRET MANAGEMENT**

**7.1 Transport Security**

  ---------------------------- ----------------------------------------------
          **Control**                        **Specification**

        **TLS Version**        TLS 1.2 minimum, TLS 1.3 preferred. SSLv3, TLS
                                      1.0, TLS 1.1 disabled at Nginx.

        **Certificate**         X.509 certificate from a trusted CA (Let\'s
                                Encrypt or organizational CA). Auto-renewed.

        **HSTS Header**         Strict-Transport-Security: max-age=31536000;
                                includeSubDomains (1 year). Forces HTTPS on
                                             subsequent visits.

       **HTTPS Redirect**      Nginx redirects all HTTP (port 80) requests to
                               HTTPS (port 443). No unencrypted API traffic.

      **Internal Traffic**        Service-to-service traffic is within the
                                Docker private network (172.x.x.x). TLS not
                                applied to internal traffic (acceptable for
                                 private network). Future Phase: mutual TLS
                                   (mTLS) for zero-trust internal comms.

      **Cookie Security**      Refresh token cookie: HttpOnly (not accessible
                               via JS), Secure (HTTPS only), SameSite=Strict
                                  (blocks CSRF), Max-Age=604800 (7 days).

  **Content Security Policy**  CSP header on React app responses: default-src
                                 \'self\'; script-src \'self\'; object-src
                                          \'none\'. Mitigates XSS.

      **X-Frame-Options**             DENY --- prevents clickjacking.

   **X-Content-Type-Options**     nosniff --- prevents MIME-type sniffing.
  ---------------------------- ----------------------------------------------

**7.2 Secret Management**

  ------------------- ----------------------------------------------
      **Secret**                   **Storage & Access**

   **JWT Signing Key    Stored as {cipher}\... in Git config repo.
      (512-bit)**         Spring Cloud Config decrypts with AES
                       symmetric key (provided via ENCRYPT_KEY env
                              var on Config Server startup).

      **Database        Same pattern: {cipher}\... in config repo.
    Passwords (all      Never plain-text. Never in Docker Compose
        DBs)**         files in source control (use .env files not
                                       committed).

  **Redis Password**           {cipher}\... in config repo.

     **Kafka SASL       {cipher}\... in config repo (SASL/PLAIN or
     Credentials**     SASL/SCRAM in production Confluent cluster).

        **SMTP         {cipher}\... in config repo. Email password
     Credentials**                 for JavaMailSender.

    **Spring Cloud    Provided via ENCRYPT_KEY environment variable
   Config Encryption     on the Config Server container. Never in
         Key**               config files or source control.

   **Docker Compose       Development: .env file (git-ignored).
       Secrets**      Production: Kubernetes Secrets or Docker Swarm
                      Secrets --- not environment variables in plain
                                      Compose files.
  ------------------- ----------------------------------------------

**7.3 Config Server Encryption Example**

+-----------------------------------------------------------------+
| \# In Git config repo (e.g. user-service.yml):                  |
|                                                                 |
| jwt:                                                            |
|                                                                 |
| secret: \'{cipher}AQA8r9K2mXgVz3Tp7NQWrU4bJKlO\...\'            |
|                                                                 |
| access-token-expiry: 900000                                     |
|                                                                 |
| refresh-token-expiry: 604800000                                 |
|                                                                 |
| spring:                                                         |
|                                                                 |
| datasource:                                                     |
|                                                                 |
| url: jdbc:postgresql://postgres-userdb:5432/userdb              |
|                                                                 |
| username: cms_user                                              |
|                                                                 |
| password: \'{cipher}BQC9s8L3nYhW\....\'                         |
|                                                                 |
| \# Config Server decrypts {cipher} values before serving to     |
| requesting service.                                             |
|                                                                 |
| \# The decrypted value is transmitted over the internal network |
| (not exposed externally).                                       |
|                                                                 |
| \# Encrypt a new value:                                         |
|                                                                 |
| curl -X POST http://config-server:8888/encrypt -d               |
| \'mySecretValue\'                                               |
|                                                                 |
| \# Returns: AQA8r9K2mXgVz3Tp7NQWrU4bJKlO\... (paste into        |
| {cipher}\...)                                                   |
+-----------------------------------------------------------------+

**8. AUDIT LOGGING DESIGN**

**8.1 Audit Event Catalogue**

  ------------------------ ------------------ ----------------- --------------------------
      **Action Code**       **Entity Type**      **Producer          **Description**
                                                  Service**     

           LOGIN                  USER          user-service      Successful user login
                                                                 (after OTP verification)

           LOGOUT                 USER          user-service    User initiated logout (JWT
                                                                       blacklisted)

        USER_CREATED              USER          user-service     New user account created
                                                                         by admin

        USER_UPDATED              USER          user-service       User details updated
                                                                       (name, role)

    USER_STATUS_CHANGED           USER          user-service     User account enabled or
                                                                         disabled

         PO_CREATED          PURCHASE_ORDER     store-service   New purchase order created
                                                                         (DRAFT)

          PO_SENT            PURCHASE_ORDER     store-service   PO status changed DRAFT →
                                                                           SENT

        PO_RECEIVED          PURCHASE_ORDER     store-service    GRN recorded (partial or
                                                                          full)

        PO_CANCELLED         PURCHASE_ORDER     store-service     PO cancelled by store
                                                                     manager or admin

       STOCK_ADJUSTED            STOCK          store-service    Manual stock adjustment
                                                                         recorded

      CHALLAN_CREATED       TRANSFER_CHALLAN    store-service      New transfer challan
                                                                         created

     CHALLAN_DISPATCHED     TRANSFER_CHALLAN    store-service    Challan dispatched from
                                                                     source location

      CHALLAN_RECEIVED      TRANSFER_CHALLAN    store-service      Challan received at
                                                                       destination

     PRODUCTION_CREATED     PRODUCTION_ORDER   kitchen-service   Production order created

    PRODUCTION_COMPLETED    PRODUCTION_ORDER   kitchen-service  Production completed with
                                                                       actual yield

     PRODUCTION_FAILED      PRODUCTION_ORDER   kitchen-service     Production marked as
                                                                          failed

   DAILY_REPORT_SUBMITTED     DAILY_REPORT     canteen-service  Daily report submitted by
                                                                     canteen manager

   DAILY_REPORT_APPROVED      DAILY_REPORT     canteen-service   Daily report approved by
                                                                          admin

   DAILY_REPORT_REJECTED      DAILY_REPORT     canteen-service  Daily report rejected with
                                                                          reason

       RECIPE_CREATED            RECIPE        kitchen-service      New recipe created

       RECIPE_UPDATED            RECIPE        kitchen-service      Recipe details or
                                                                   ingredients updated
  ------------------------ ------------------ ----------------- --------------------------

**8.2 Audit Event Publishing Pattern**

+-----------------------------------------------------------------+
| // AuditEventFactory.java --- builds the Kafka payload          |
|                                                                 |
| public class AuditEventFactory {                                |
|                                                                 |
| public static AuditEvent build(                                 |
|                                                                 |
| String action, String entityType, String entityId,              |
|                                                                 |
| String entityRef, Object oldValues, Object newValues,           |
|                                                                 |
| HttpServletRequest request) {                                   |
|                                                                 |
| return AuditEvent.builder()                                     |
|                                                                 |
| .userId(SecurityUtils.getCurrentUserId())                       |
|                                                                 |
| .userName(SecurityUtils.getCurrentUserName())                   |
|                                                                 |
| .userRole(SecurityUtils.getCurrentUserRole())                   |
|                                                                 |
| .action(action)                                                 |
|                                                                 |
| .entityType(entityType)                                         |
|                                                                 |
| .entityId(entityId)                                             |
|                                                                 |
| .entityRef(entityRef)                                           |
|                                                                 |
| .description(String.format(\"%s %s %s\", action, entityType,    |
| entityRef))                                                     |
|                                                                 |
| .oldValues(oldValues)                                           |
|                                                                 |
| .newValues(newValues)                                           |
|                                                                 |
| .ipAddress(getClientIp(request))                                |
|                                                                 |
| .correlationId(request.getHeader(\"X-Correlation-ID\"))         |
|                                                                 |
| .service(\"store-service\")                                     |
|                                                                 |
| .build();                                                       |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
|                                                                 |
| // Usage in PurchaseOrderService after status change:           |
|                                                                 |
| AuditEvent event = AuditEventFactory.build(                     |
|                                                                 |
| \"PO_SENT\", \"PURCHASE_ORDER\", po.getId().toString(),         |
|                                                                 |
| po.getPoNumber(), Map.of(\"status\", \"DRAFT\"),                |
| Map.of(\"status\", \"SENT\"), request                           |
|                                                                 |
| );                                                              |
|                                                                 |
| kafkaTemplate.send(\"audit-events\", event.getEntityId(),       |
| event);                                                         |
+-----------------------------------------------------------------+

**8.3 Audit Log Retention & Purge Policy**

- MongoDB TTL index on createdAt field: expireAfterSeconds = 7,776,000
  (90 days).

- MongoDB automatically deletes records older than 90 days via
  background TTL monitor (runs every 60 seconds).

- No manual purge required. No application code needed for deletion.

- Audit records are immutable: no UPDATE or DELETE operations are
  permitted by any application service on the auditdb collection.

- For regulatory compliance requiring longer retention: export audit
  logs to cold storage (S3 / object store) via a scheduled Logstash job
  before the 90-day TTL deletes them.

**9. OWASP TOP 10 (2021) MITIGATION CONTROLS**

  --------- -------------------- ------------ ---------------------------------
   **\#**    **OWASP Category**     **Risk           **CMS Mitigation**
                                   Level**    

   **A01**    **Broken Access      **HIGH**   Spring Security \@PreAuthorize on
                 Control**                      all controller methods. Role
                                                  hierarchy enforced. Admin
                                              self-protection checks. No direct
                                                  object references without
                                                   ownership verification.

   **A02**    **Cryptographic      **HIGH**    BCrypt(12) for passwords. HS256
                 Failures**                    JWT with 512-bit key. TLS 1.2+
                                                 for all transport. Secrets
                                               encrypted in Config Server. No
                                              sensitive data in logs. httpOnly
                                                  cookie for refresh token.

   **A03**     **Injection**       **HIGH**     Parameterized JPA queries (no
                                                string concatenation). Spring
                                              Data MongoDB typed queries. Input
                                              validated at DTO layer with Bean
                                              Validation. Enum whitelisting for
                                                     filter parameters.

   **A04**  **Insecure Design**   **MEDIUM**  Security designed from the start
                                                 (this document). Two-factor
                                                authentication. State machine
                                                   enforces business logic
                                              transitions. Immutable ledger and
                                                audit trail. Defense in depth
                                                          layering.

   **A05**       **Security       **MEDIUM**    Spring Security blocks all by
             Misconfiguration**                            default
                                               (anyRequest().authenticated()).
                                              CSRF disabled (stateless JWT ---
                                                  not cookie-session auth).
                                               Actuator endpoints not exposed
                                              publicly. No debug info in error
                                              responses. Secrets not in source
                                                          control.

   **A06**     **Vulnerable &     **MEDIUM**  Spring Boot 3.3.6 (current LTS).
                  Outdated                     Dependencies reviewed via Maven
                Components**                   Dependency Check plugin. Docker
                                                         base image:
                                                eclipse-temurin:17-jre-alpine
                                              (minimal attack surface). Regular
                                               updates as part of CI pipeline.

   **A07**   **Identification &    **HIGH**     Two-factor login (password +
               Authentication                   OTP). Rate limiting on login
                 Failures**                          (5/min/IP) and OTP
                                              (3/5min/email). JWT blacklisting
                                                on logout. Short-lived access
                                               tokens (15 min). Generic error
                                               messages (no user enumeration).

   **A08**   **Software & Data    **MEDIUM**     Maven dependency checksums
            Integrity Failures**                verified. Docker image builds
                                                from controlled base images.
                                                 Flyway migration checksums
                                                prevent tampered migrations.
                                                    Kafka events include
                                               correlationId for traceability.

   **A09**  **Security Logging &  **MEDIUM**      X-Correlation-ID on every
                 Monitoring                   request. Structured JSON logging
                 Failures**                     (Logback + Logstash encoder).
                                              Centralized ELK stack. Immutable
                                               audit trail in MongoDB. Failed
                                              auth attempts logged with IP and
                                                         timestamp.

   **A10**     **Server-Side       **LOW**      CMS does not make server-side
              Request Forgery                 HTTP calls to user-supplied URLs.
                  (SSRF)**                    Only outgoing connections: Config
                                                  Server (internal), Eureka
                                                (internal), Kafka (internal),
                                                SMTP (allow-listed host). No
                                                 URL-fetch endpoints exist.
  --------- -------------------- ------------ ---------------------------------

**9.1 Additional Security Controls Beyond OWASP**

  ------------------- -----------------------------------------------
      **Control**                   **Implementation**

    **CORS Policy**    Gateway-level CORS: allowedOrigins=\[cms.org,
                           localhost:3000\]. No wildcard origin.
                       allowedMethods=\[GET,POST,PUT,PATCH,DELETE\].
                       allowCredentials=true (required for httpOnly
                                         cookie).

  **Error Information GlobalExceptionHandler returns only: timestamp,
     Disclosure**      status, error, message, path, correlationId.
                       Stack traces never exposed in API responses.
                         Full stack trace logged server-side with
                                      correlation ID.

     **Brute Force     Redis-based rate limiting on login endpoint.
     Protection**      Account lockout via is_enabled=false (manual,
                       by admin). Future: automatic lockout after N
                                   consecutive failures.

   **Mass Assignment   DTOs are separate from JPA entities. Explicit
     Prevention**     field mapping via MapStruct. No \@JsonProperty
                      on entity fields. Request body deserialization
                         never directly populates entity objects.

  **Sensitive Data in  Log patterns never include: passwords, OTPs,
        Logs**          JWT tokens, credit card numbers. User email
                       addresses are logged only at WARN/ERROR level
                                  with a truncation mask.

  **Docker Security**    Non-root user in Dockerfile (USER 1001).
                          Read-only filesystem where possible. No
                         privileged containers. Network isolation:
                         services only exposed on Docker internal
                                  network except gateway.
  ------------------- -----------------------------------------------

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

    CMS Security       Solution     Project Sponsor     June 2026
        Team          Architect                      
  ---------------- ---------------- ---------------- ----------------
