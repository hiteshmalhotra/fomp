**CANTEEN MANAGEMENT SYSTEM (CMS)**

**TEST STRATEGY DOCUMENT**

Document No: CMS-TSD-013

Version: 1.0 \| Status: Draft \| Date: June 2026

  ---------------- ---------------- ---------------- -----------------
    **Version**        **Date**        **Author**     **Description**

        1.0           June 2026       CMS QA Team      Initial Draft
  ---------------- ---------------- ---------------- -----------------

**1. TEST STRATEGY OVERVIEW**

**1.1 Purpose**

This Test Strategy Document defines the complete quality assurance
approach for the Canteen Management System (CMS). It covers test levels
(unit, integration, API, UI, performance, security, UAT), test tools,
coverage targets, sample test cases for each layer, defect management
process, and the entry/exit criteria for each testing phase. This
document is the reference for QA leads, developers, business analysts,
and project managers.

**1.2 Testing Philosophy**

CMS follows a Shift-Left Testing approach: testing begins during
development, not after. Unit tests are written alongside production code
(TDD encouraged). Integration tests run in CI on every pull request. API
contract tests catch regressions before deployment. Manual exploratory
and UAT testing supplement automated coverage for business scenario
validation.

**1.3 Test Levels Summary**

  ----------------- ---------------- -------------- ---------------------------
      **Level**         **Tool**       **Scope**        **Coverage Target**

      **Unit**         JUnit 5 +     Service layer     80% line coverage on
                        Mockito      logic, utility  service classes. 100% on
                                        classes      critical paths (WAP calc,
                                                        OTP, rate limiter).

   **Integration**    Spring Boot    Service → DB,  All repository operations.
                         Test +        Service →    All Kafka producer/consumer
                     Testcontainers  Redis, Service           flows.
                                        → Kafka     

       **API /       REST Assured +   All 112 REST    100% endpoint coverage.
     Contract**         MockMvc      endpoints via  Happy path + all documented
                                          HTTP             error paths.

    **UI / E2E**       Playwright    Critical user   12 critical journey flows
                      (TypeScript)      journeys    (login, PO lifecycle, daily
                                       end-to-end          report, etc.)

   **Performance**         k6        API throughput     P95 \< 500ms at 50
                                      and latency   concurrent users. 0% error
                                       under load      rate at nominal load.

    **Security**      OWASP ZAP +     Auth, RBAC,   All OWASP Top 10 categories
                    manual pen test  rate limiting, verified. No HIGH findings
                                       injection            in release.

       **UAT**      Manual (business    Business    All functional requirements
                         users)         scenario      signed off by business
                                      walkthroughs           sponsor.
  ----------------- ---------------- -------------- ---------------------------

**1.4 Entry & Exit Criteria**

  --------------- ------------------------- ---------------------------
     **Phase**       **Entry Criteria**          **Exit Criteria**

      **Unit       Feature branch created.     80%+ line coverage on
     Testing**         Code compiles.        service layer. 0 failing
                                                    unit tests.

   **Integration   Unit tests pass. Docker  All integration tests pass.
     Testing**     Compose environment up.      DB state verifiable
                                                    post-test.

  **API Testing** Services deployed to test  100% endpoint coverage. 0
                   environment. Test data    blocker/critical defects
                           seeded.                     open.

    **UI / E2E    API tests pass. Frontend    All 12 journey scripts
     Testing**        deployed to test      pass. 0 visual regressions.
                        environment.        

   **Performance  Test environment mirrors  P95 \< 500ms. P99 \< 2s. 0
     Testing**    production sizing. 100GB    errors at 50 concurrent
                      test data seeded.               users.

    **Security        Full application       No HIGH or CRITICAL OWASP
     Testing**       deployed. No known      findings. All rate limits
                      critical defects.              verified.

      **UAT**        All automated tests    All scenarios signed off by
                    passed. Business test   business sponsor. Go/No-Go
                       data prepared.                obtained.
  --------------- ------------------------- ---------------------------

**2. UNIT TESTING**

**2.1 Framework & Configuration**

- Framework: JUnit 5 (Jupiter) + Mockito 5.x

- Build integration: Maven Surefire plugin runs unit tests on every
  build (mvn test)

- Coverage tool: JaCoCo. Reports generated to target/site/jacoco/.
  Minimum 80% line coverage enforced via Surefire build-breaker
  configuration.

- Test naming convention: MethodName_StateUnderTest_ExpectedBehavior
  (e.g., recordGoodsReceipt_ValidInputs_UpdatesStockAndWritesLedger)

**2.2 Sample Unit Tests --- AuthService**

+---------------------------------------------------------------------------------------+
| \@ExtendWith(MockitoExtension.class)                                                  |
|                                                                                       |
| class AuthServiceTest {                                                               |
|                                                                                       |
| \@Mock private UserRepository userRepo;                                               |
|                                                                                       |
| \@Mock private PasswordEncoder passwordEncoder;                                       |
|                                                                                       |
| \@Mock private OtpService otpService;                                                 |
|                                                                                       |
| \@Mock private RateLimiterService rateLimiter;                                        |
|                                                                                       |
| \@Mock private KafkaTemplate\<String,Object\> kafka;                                  |
|                                                                                       |
| \@InjectMocks private AuthService authService;                                        |
|                                                                                       |
| // TC-UNIT-001                                                                        |
|                                                                                       |
| \@Test                                                                                |
|                                                                                       |
| void login_ValidCredentials_PublishesOtpEvent() {                                     |
|                                                                                       |
| User user = buildUser(\"ROLE_ADMIN\", true);                                          |
|                                                                                       |
| when(userRepo.findByEmail(\"admin@cms.org\")).thenReturn(Optional.of(user));          |
|                                                                                       |
| when(passwordEncoder.matches(\"Admin@123\", user.getPassword())).thenReturn(true);    |
|                                                                                       |
| when(rateLimiter.isAllowed(anyString(), eq(5), eq(60))).thenReturn(true);             |
|                                                                                       |
| when(otpService.generateOtp()).thenReturn(\"123456\");                                |
|                                                                                       |
| LoginResponse response = authService.login(\"admin@cms.org\", \"Admin@123\",          |
| \"127.0.0.1\");                                                                       |
|                                                                                       |
| assertThat(response.getOtpExpiresInSeconds()).isEqualTo(300);                         |
|                                                                                       |
| verify(kafka).send(eq(\"otp-generated\"), any(OtpEvent.class));                       |
|                                                                                       |
| }                                                                                     |
|                                                                                       |
| // TC-UNIT-002                                                                        |
|                                                                                       |
| \@Test                                                                                |
|                                                                                       |
| void login_WrongPassword_ThrowsBadCredentialsException() {                            |
|                                                                                       |
| User user = buildUser(\"ROLE_ADMIN\", true);                                          |
|                                                                                       |
| when(userRepo.findByEmail(anyString())).thenReturn(Optional.of(user));                |
|                                                                                       |
| when(passwordEncoder.matches(anyString(), anyString())).thenReturn(false);            |
|                                                                                       |
| when(rateLimiter.isAllowed(anyString(), anyInt(), anyInt())).thenReturn(true);        |
|                                                                                       |
| assertThatThrownBy(()-\>authService.login(\"admin@cms.org\",\"wrong\",\"127.0.0.1\")) |
|                                                                                       |
| .isInstanceOf(BadCredentialsException.class);                                         |
|                                                                                       |
| verify(kafka, never()).send(anyString(), any());                                      |
|                                                                                       |
| }                                                                                     |
|                                                                                       |
| // TC-UNIT-003                                                                        |
|                                                                                       |
| \@Test                                                                                |
|                                                                                       |
| void login_DisabledAccount_ThrowsDisabledAccountException() {                         |
|                                                                                       |
| User user = buildUser(\"ROLE_STORE_MANAGER\", false); // is_enabled = false           |
|                                                                                       |
| when(userRepo.findByEmail(anyString())).thenReturn(Optional.of(user));                |
|                                                                                       |
| when(passwordEncoder.matches(anyString(), anyString())).thenReturn(true);             |
|                                                                                       |
| when(rateLimiter.isAllowed(anyString(), anyInt(), anyInt())).thenReturn(true);        |
|                                                                                       |
| assertThatThrownBy(()-\>authService.login(\"store@cms.org\",\"pass\",\"127.0.0.1\"))  |
|                                                                                       |
| .isInstanceOf(DisabledAccountException.class);                                        |
|                                                                                       |
| }                                                                                     |
|                                                                                       |
| // TC-UNIT-004                                                                        |
|                                                                                       |
| \@Test                                                                                |
|                                                                                       |
| void login_RateLimitBreached_ThrowsRateLimitExceededException() {                     |
|                                                                                       |
| when(rateLimiter.isAllowed(anyString(), eq(5), eq(60))).thenReturn(false);            |
|                                                                                       |
| assertThatThrownBy(()-\>authService.login(\"any@email.com\",\"pass\",\"1.2.3.4\"))    |
|                                                                                       |
| .isInstanceOf(RateLimitExceededException.class);                                      |
|                                                                                       |
| }                                                                                     |
|                                                                                       |
| // TC-UNIT-005                                                                        |
|                                                                                       |
| \@Test                                                                                |
|                                                                                       |
| void verifyOtp_ValidOtp_ReturnsTokenResponse() {                                      |
|                                                                                       |
| User user = buildUser(\"ROLE_ADMIN\", true);                                          |
|                                                                                       |
| when(userRepo.findByEmail(anyString())).thenReturn(Optional.of(user));                |
|                                                                                       |
| when(otpService.validateOtp(\"admin@cms.org\", \"123456\")).thenReturn(true);         |
|                                                                                       |
| when(jwtService.generateAccessToken(any())).thenReturn(\"access.token.here\");        |
|                                                                                       |
| TokenResponse res = authService.verifyOtp(\"admin@cms.org\", \"123456\");             |
|                                                                                       |
| assertThat(res.getAccessToken()).isNotBlank();                                        |
|                                                                                       |
| assertThat(res.getUser().getRole()).isEqualTo(\"ROLE_ADMIN\");                        |
|                                                                                       |
| }                                                                                     |
|                                                                                       |
| }                                                                                     |
+---------------------------------------------------------------------------------------+

**2.3 Sample Unit Tests --- StockService (WAP Calculation)**

+-----------------------------------------------------------------+
| class StockServiceTest {                                        |
|                                                                 |
| \@Mock private StockRepository stockRepo;                       |
|                                                                 |
| \@Mock private LedgerRepository ledgerRepo;                     |
|                                                                 |
| \@Mock private ItemRepository itemRepo;                         |
|                                                                 |
| \@Mock private StoreEventProducer eventProducer;                |
|                                                                 |
| \@InjectMocks private StockService stockService;                |
|                                                                 |
| // TC-UNIT-010: Weighted Average Price recalculation            |
|                                                                 |
| \@Test                                                          |
|                                                                 |
| void recordGoodsReceipt_ExistingStock_RecalculatesWAP() {       |
|                                                                 |
| // Existing stock: 100 kg at Rs.50/kg                           |
|                                                                 |
| Stock existing = new Stock(ITEM_ID, LOCATION_ID);               |
|                                                                 |
| existing.setQuantity(new BigDecimal(\"100\"));                  |
|                                                                 |
| existing.setWeightedAvgPrice(new BigDecimal(\"50.0000\"));      |
|                                                                 |
| when(stockRepo.findByItemIdAndLocationId(ITEM_ID,LOCATION_ID))  |
|                                                                 |
| .thenReturn(Optional.of(existing));                             |
|                                                                 |
| Item item = new Item(); item.setReorderLevel(new                |
| BigDecimal(\"10\"));                                            |
|                                                                 |
| when(itemRepo.findById(ITEM_ID)).thenReturn(Optional.of(item)); |
|                                                                 |
| // Receive: 50 kg at Rs.60/kg                                   |
|                                                                 |
| stockService.recordGoodsReceipt(ITEM_ID, LOCATION_ID,           |
|                                                                 |
| new BigDecimal(\"50\"), new BigDecimal(\"60.0000\"));           |
|                                                                 |
| // New WAP = (100\*50 + 50\*60) / 150 = 8000/150 = 53.3333      |
|                                                                 |
| ArgumentCaptor\<Stock\> captor =                                |
| ArgumentCaptor.forClass(Stock.class);                           |
|                                                                 |
| verify(stockRepo).save(captor.capture());                       |
|                                                                 |
| assertThat(captor.getValue().getQuantity())                     |
|                                                                 |
| .isEqualByComparingTo(new BigDecimal(\"150\"));                 |
|                                                                 |
| assertThat(captor.getValue().getWeightedAvgPrice())             |
|                                                                 |
| .isEqualByComparingTo(new BigDecimal(\"53.3333\"));             |
|                                                                 |
| }                                                               |
|                                                                 |
| // TC-UNIT-011: Insufficient stock on deduction                 |
|                                                                 |
| \@Test                                                          |
|                                                                 |
| void deductStock_InsufficientStock_ThrowsException() {          |
|                                                                 |
| Stock stock = new Stock(ITEM_ID, LOCATION_ID);                  |
|                                                                 |
| stock.setQuantity(new BigDecimal(\"10\"));                      |
|                                                                 |
| when(stockRepo.findByItemIdAndLocationId(ITEM_ID, LOCATION_ID)) |
|                                                                 |
| .thenReturn(Optional.of(stock));                                |
|                                                                 |
| assertThatThrownBy(()-\>                                        |
|                                                                 |
| stockService.deductStock(ITEM_ID, LOCATION_ID, new              |
| BigDecimal(\"50\")))                                            |
|                                                                 |
| .isInstanceOf(InsufficientStockException.class)                 |
|                                                                 |
| .hasMessageContaining(\"Insufficient stock\");                  |
|                                                                 |
| }                                                               |
|                                                                 |
| // TC-UNIT-012: Low stock event published when below reorder    |
| level                                                           |
|                                                                 |
| \@Test                                                          |
|                                                                 |
| void                                                            |
| recordGoodsReceipt_BelowReorderLevel_PublishesStockLowEvent() { |
|                                                                 |
| Stock stock = new Stock(ITEM_ID, LOCATION_ID);                  |
|                                                                 |
| stock.setQuantity(BigDecimal.ZERO);                             |
|                                                                 |
| stock.setWeightedAvgPrice(BigDecimal.ZERO);                     |
|                                                                 |
| when(stockRepo.findByItemIdAndLocationId(any(),any()))          |
|                                                                 |
| .thenReturn(Optional.of(stock));                                |
|                                                                 |
| Item item = new Item();                                         |
|                                                                 |
| item.setReorderLevel(new BigDecimal(\"20\")); // reorder = 20   |
|                                                                 |
| when(itemRepo.findById(any())).thenReturn(Optional.of(item));   |
|                                                                 |
| // Receive only 5 units --- well below reorder level of 20      |
|                                                                 |
| stockService.recordGoodsReceipt(ITEM_ID, LOCATION_ID,           |
|                                                                 |
| new BigDecimal(\"5\"), new BigDecimal(\"10\"));                 |
|                                                                 |
| verify(eventProducer).publishStockLow(any(Item.class),          |
| any(Stock.class));                                              |
|                                                                 |
| }                                                               |
|                                                                 |
| }                                                               |
+-----------------------------------------------------------------+

**3. INTEGRATION TESTING**

**3.1 Framework & Infrastructure**

- Framework: Spring Boot Test (@SpringBootTest) + Testcontainers 1.19.x

- Testcontainers spins up real Docker containers: PostgreSQL 16, MongoDB
  7.0, Redis 7.2, Kafka (Confluent 7.6.0). Tests run against real
  infrastructure --- no mocks for persistence.

- Each test class uses \@Transactional and \@Rollback(true) for
  PostgreSQL tests (automatic cleanup). MongoDB tests use \@BeforeEach
  to clear collections.

- Maven Failsafe plugin runs integration tests (mvn verify). Separated
  from unit tests by \*IT.java naming convention.

**3.2 Sample Integration Tests --- UserRepository**

+------------------------------------------------------------------------------+
| \@SpringBootTest                                                             |
|                                                                              |
| \@Testcontainers                                                             |
|                                                                              |
| class UserRepositoryIT {                                                     |
|                                                                              |
| \@Container                                                                  |
|                                                                              |
| static PostgreSQLContainer\<?\> postgres =                                   |
|                                                                              |
| new PostgreSQLContainer\<\>(\"postgres:16\")                                 |
|                                                                              |
| .withDatabaseName(\"userdb\").withUsername(\"test\").withPassword(\"test\"); |
|                                                                              |
| \@Autowired private UserRepository userRepo;                                 |
|                                                                              |
| \@Autowired private PasswordEncoder passwordEncoder;                         |
|                                                                              |
| // TC-INT-001                                                                |
|                                                                              |
| \@Test                                                                       |
|                                                                              |
| \@Transactional                                                              |
|                                                                              |
| void save_NewUser_PersistsWithHashedPassword() {                             |
|                                                                              |
| User user = User.builder()                                                   |
|                                                                              |
| .firstName(\"Test\").lastName(\"User\")                                      |
|                                                                              |
| .email(\"test@cms.org\")                                                     |
|                                                                              |
| .password(passwordEncoder.encode(\"Test@1234\"))                             |
|                                                                              |
| .role(\"ROLE_STORE_MANAGER\")                                                |
|                                                                              |
| .isEnabled(true).build();                                                    |
|                                                                              |
| User saved = userRepo.save(user);                                            |
|                                                                              |
| assertThat(saved.getId()).isNotNull();                                       |
|                                                                              |
| assertThat(saved.getPassword()).startsWith(\"\$2a\$\"); // BCrypt prefix     |
|                                                                              |
| assertThat(saved.getCreatedAt()).isNotNull();                                |
|                                                                              |
| }                                                                            |
|                                                                              |
| // TC-INT-002                                                                |
|                                                                              |
| \@Test                                                                       |
|                                                                              |
| \@Transactional                                                              |
|                                                                              |
| void save_DuplicateEmail_ThrowsDataIntegrityViolationException() {           |
|                                                                              |
| userRepo.save(buildUser(\"test@cms.org\"));                                  |
|                                                                              |
| assertThatThrownBy(() -\> userRepo.save(buildUser(\"test@cms.org\")))        |
|                                                                              |
| .isInstanceOf(DataIntegrityViolationException.class);                        |
|                                                                              |
| }                                                                            |
|                                                                              |
| }                                                                            |
+------------------------------------------------------------------------------+

**3.3 Sample Integration Tests --- Kafka Producer/Consumer**

+-------------------------------------------------------------------------+
| \@SpringBootTest                                                        |
|                                                                         |
| \@Testcontainers                                                        |
|                                                                         |
| class StoreEventProducerIT {                                            |
|                                                                         |
| \@Container                                                             |
|                                                                         |
| static KafkaContainer kafka =                                           |
|                                                                         |
| new                                                                     |
| KafkaContainer(DockerImageName.parse(\"confluentinc/cp-kafka:7.6.0\")); |
|                                                                         |
| \@Autowired private StoreEventProducer producer;                        |
|                                                                         |
| \@Autowired private KafkaConsumer\<String, String\> consumer;           |
|                                                                         |
| // TC-INT-010                                                           |
|                                                                         |
| \@Test                                                                  |
|                                                                         |
| void publishPoSentEvent_ValidPayload_ReceivedByConsumer() throws        |
| Exception {                                                             |
|                                                                         |
| PoSentEvent event = PoSentEvent.builder()                               |
|                                                                         |
| .poId(UUID.randomUUID().toString())                                     |
|                                                                         |
| .poNumber(\"PO-2026-00001\")                                            |
|                                                                         |
| .supplierEmail(\"supplier@vendor.com\")                                 |
|                                                                         |
| .totalAmount(new BigDecimal(\"15000.00\"))                              |
|                                                                         |
| .build();                                                               |
|                                                                         |
| producer.publishPoSent(event);                                          |
|                                                                         |
| consumer.subscribe(List.of(\"po-sent\"));                               |
|                                                                         |
| ConsumerRecords\<String,String\> records =                              |
|                                                                         |
| consumer.poll(Duration.ofSeconds(10));                                  |
|                                                                         |
| assertThat(records.count()).isEqualTo(1);                               |
|                                                                         |
| assertThat(records.iterator().next().value())                           |
|                                                                         |
| .contains(\"PO-2026-00001\");                                           |
|                                                                         |
| }                                                                       |
|                                                                         |
| }                                                                       |
+-------------------------------------------------------------------------+

**4. API TESTING**

**4.1 Framework & Approach**

- Framework: MockMvc (Spring Boot Test) for in-process API tests; REST
  Assured for deployed environment API tests.

- Test data: dedicated test Spring profile (application-test.yml) with
  H2 or Testcontainers DB. \@Sql annotations seed data per test class.

- Authentication: test helper generates valid JWT tokens for each role.
  All protected endpoint tests include a valid Bearer token for the
  appropriate role.

**4.2 Sample API Tests --- Auth Endpoints**

+-----------------------------------------------------------------------------------------+
| \@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)            |
|                                                                                         |
| \@ActiveProfiles(\"test\")                                                              |
|                                                                                         |
| class AuthControllerIT {                                                                |
|                                                                                         |
| \@Autowired private MockMvc mvc;                                                        |
|                                                                                         |
| // TC-API-001: Login with valid credentials returns 200 + OTP message                   |
|                                                                                         |
| \@Test                                                                                  |
|                                                                                         |
| void login_ValidCredentials_Returns200() throws Exception {                             |
|                                                                                         |
| mvc.perform(post(\"/api/v1/auth/login\")                                                |
|                                                                                         |
| .contentType(MediaType.APPLICATION_JSON)                                                |
|                                                                                         |
| .content(\"{\\\"email\\\":\\\"admin@cms.org\\\",\\\"password\\\":\\\"Admin@123\\\"}\")) |
|                                                                                         |
| .andExpect(status().isOk())                                                             |
|                                                                                         |
| .andExpect(jsonPath(\"\$.message\").value(containsString(\"OTP sent\")))                |
|                                                                                         |
| .andExpect(jsonPath(\"\$.otpExpiresInSeconds\").value(300));                            |
|                                                                                         |
| }                                                                                       |
|                                                                                         |
| // TC-API-002: Login with wrong password returns 401                                    |
|                                                                                         |
| \@Test                                                                                  |
|                                                                                         |
| void login_WrongPassword_Returns401() throws Exception {                                |
|                                                                                         |
| mvc.perform(post(\"/api/v1/auth/login\")                                                |
|                                                                                         |
| .contentType(MediaType.APPLICATION_JSON)                                                |
|                                                                                         |
| .content(\"{\\\"email\\\":\\\"admin@cms.org\\\",\\\"password\\\":\\\"Wrong@999\\\"}\")) |
|                                                                                         |
| .andExpect(status().isUnauthorized())                                                   |
|                                                                                         |
| .andExpect(jsonPath(\"\$.message\").value(\"Invalid credentials\"));                    |
|                                                                                         |
| }                                                                                       |
|                                                                                         |
| // TC-API-003: Access protected endpoint without token returns 401                      |
|                                                                                         |
| \@Test                                                                                  |
|                                                                                         |
| void getUsers_NoToken_Returns401() throws Exception {                                   |
|                                                                                         |
| mvc.perform(get(\"/api/v1/users\"))                                                     |
|                                                                                         |
| .andExpect(status().isUnauthorized());                                                  |
|                                                                                         |
| }                                                                                       |
|                                                                                         |
| // TC-API-004: ROLE_STORE_MANAGER cannot access /users admin endpoint                   |
|                                                                                         |
| \@Test                                                                                  |
|                                                                                         |
| void getUsers_StoreManagerRole_Returns403() throws Exception {                          |
|                                                                                         |
| String token = TestTokenHelper.generateToken(\"ROLE_STORE_MANAGER\");                   |
|                                                                                         |
| mvc.perform(get(\"/api/v1/users\")                                                      |
|                                                                                         |
| .header(\"Authorization\", \"Bearer \" + token))                                        |
|                                                                                         |
| .andExpect(status().isForbidden());                                                     |
|                                                                                         |
| }                                                                                       |
|                                                                                         |
| // TC-API-005: ROLE_ADMIN can access /users                                             |
|                                                                                         |
| \@Test                                                                                  |
|                                                                                         |
| void getUsers_AdminRole_Returns200() throws Exception {                                 |
|                                                                                         |
| String token = TestTokenHelper.generateToken(\"ROLE_ADMIN\");                           |
|                                                                                         |
| mvc.perform(get(\"/api/v1/users\")                                                      |
|                                                                                         |
| .header(\"Authorization\", \"Bearer \" + token))                                        |
|                                                                                         |
| .andExpect(status().isOk())                                                             |
|                                                                                         |
| .andExpect(jsonPath(\"\$.content\").isArray());                                         |
|                                                                                         |
| }                                                                                       |
|                                                                                         |
| }                                                                                       |
+-----------------------------------------------------------------------------------------+

**4.3 Sample API Tests --- Purchase Order Endpoints**

+-----------------------------------------------------------------------------------------------------+
| class PurchaseOrderControllerIT {                                                                   |
|                                                                                                     |
| // TC-API-020: Create PO as STORE_MANAGER returns 201                                               |
|                                                                                                     |
| \@Test                                                                                              |
|                                                                                                     |
| void createPO_ValidBody_Returns201WithLocation() throws Exception {                                 |
|                                                                                                     |
| String token = TestTokenHelper.generateToken(\"ROLE_STORE_MANAGER\");                               |
|                                                                                                     |
| String body = buildPoCreateBody(supplierId, locationId);                                            |
|                                                                                                     |
| mvc.perform(post(\"/api/v1/store/purchase-orders\")                                                 |
|                                                                                                     |
| .header(\"Authorization\",\"Bearer \"+token)                                                        |
|                                                                                                     |
| .contentType(MediaType.APPLICATION_JSON)                                                            |
|                                                                                                     |
| .content(body))                                                                                     |
|                                                                                                     |
| .andExpect(status().isCreated())                                                                    |
|                                                                                                     |
| .andExpect(header().exists(\"Location\"))                                                           |
|                                                                                                     |
| .andExpect(jsonPath(\"\$.status\").value(\"DRAFT\"))                                                |
|                                                                                                     |
| .andExpect(jsonPath(\"\$.poNumber\").value(matchesPattern(\"PO-\\\\d{4}-\\\\d{5}\")));              |
|                                                                                                     |
| }                                                                                                   |
|                                                                                                     |
| // TC-API-021: Create PO without lines returns 400                                                  |
|                                                                                                     |
| \@Test                                                                                              |
|                                                                                                     |
| void createPO_EmptyLines_Returns400() throws Exception {                                            |
|                                                                                                     |
| String token = TestTokenHelper.generateToken(\"ROLE_STORE_MANAGER\");                               |
|                                                                                                     |
| mvc.perform(post(\"/api/v1/store/purchase-orders\")                                                 |
|                                                                                                     |
| .header(\"Authorization\",\"Bearer \"+token)                                                        |
|                                                                                                     |
| .contentType(MediaType.APPLICATION_JSON)                                                            |
|                                                                                                     |
| .content(\"{\\\"supplierId\\\":\\\"\...\\\",\\\"locationId\\\":\\\"\...\\\",\\\"lines\\\":\[\]}\")) |
|                                                                                                     |
| .andExpect(status().isBadRequest())                                                                 |
|                                                                                                     |
| .andExpect(jsonPath(\"\$.message\").value(containsString(\"lines\")));                              |
|                                                                                                     |
| }                                                                                                   |
|                                                                                                     |
| // TC-API-022: Send PO transitions status to SENT                                                   |
|                                                                                                     |
| \@Test                                                                                              |
|                                                                                                     |
| void sendPO_DraftPO_TransitionsToSent() throws Exception {                                          |
|                                                                                                     |
| String token = TestTokenHelper.generateToken(\"ROLE_STORE_MANAGER\");                               |
|                                                                                                     |
| UUID poId = createDraftPO();                                                                        |
|                                                                                                     |
| mvc.perform(patch(\"/api/v1/store/purchase-orders/\"+poId+\"/send\")                                |
|                                                                                                     |
| .header(\"Authorization\",\"Bearer \"+token))                                                       |
|                                                                                                     |
| .andExpect(status().isOk())                                                                         |
|                                                                                                     |
| .andExpect(jsonPath(\"\$.status\").value(\"SENT\"));                                                |
|                                                                                                     |
| }                                                                                                   |
|                                                                                                     |
| // TC-API-023: Cannot send an already-SENT PO (invalid transition)                                  |
|                                                                                                     |
| \@Test                                                                                              |
|                                                                                                     |
| void sendPO_AlreadySent_Returns422() throws Exception {                                             |
|                                                                                                     |
| String token = TestTokenHelper.generateToken(\"ROLE_STORE_MANAGER\");                               |
|                                                                                                     |
| UUID poId = createSentPO();                                                                         |
|                                                                                                     |
| mvc.perform(patch(\"/api/v1/store/purchase-orders/\"+poId+\"/send\")                                |
|                                                                                                     |
| .header(\"Authorization\",\"Bearer \"+token))                                                       |
|                                                                                                     |
| .andExpect(status().isUnprocessableEntity())                                                        |
|                                                                                                     |
| .andExpect(jsonPath(\"\$.message\").value(containsString(\"Invalid status transition\")));          |
|                                                                                                     |
| }                                                                                                   |
|                                                                                                     |
| }                                                                                                   |
+-----------------------------------------------------------------------------------------------------+

**5. UI / END-TO-END TESTING**

**5.1 Framework & Approach**

- Framework: Playwright (TypeScript) --- cross-browser, headless by
  default in CI

- Browser targets: Chromium (primary), Firefox (secondary)

- Test environment: staging environment with test data seeded by a
  pre-test fixture script

- Page Object Model (POM) pattern: each screen has a Page class with
  locators and action methods. Test files compose Page Objects to build
  scenarios.

- Screenshots and video recorded on failure for debugging.

**5.2 Critical Journey Test Cases**

  --------------- ---------------- ----------------------------------------
     **TC ID**      **Journey**          **Steps & Expected Result**

   **TC-UI-001**    Login (Happy    1\. Navigate to /login. 2. Enter valid
                       Path)        email+password. 3. Enter correct OTP.
                                   Expected: Redirected to /dashboard. User
                                   name visible in header. Role-appropriate
                                                menu visible.

   **TC-UI-002**    Login (Wrong    1\. Navigate to /login. 2. Enter valid
                     Password)     email + wrong password. Expected: Error
                                    toast \'Invalid credentials\'. Stay on
                                           login page. No OTP sent.

   **TC-UI-003**   Login (Expired   1\. Complete password step. 2. Wait 6
                        OTP)        minutes. 3. Enter OTP. Expected: Error
                                    \'OTP has expired\'. Option to resend
                                                  OTP shown.

   **TC-UI-004**    Create User    1\. Login as Admin. 2. Navigate to Admin
                      (Admin)      \> Users. 3. Click Create. 4. Fill form.
                                     5. Submit. Expected: User appears in
                                      list. Toast \'User created\'. Role
                                             displayed correctly.

   **TC-UI-005**  Create Purchase  1\. Login as Store Manager. 2. Store \>
                       Order         Purchase Orders \> Create. 3. Select
                                   supplier, location. 4. Add 3 line items.
                                    5. Save as Draft. Expected: PO appears
                                     in list with status DRAFT. PO number
                                                  generated.

   **TC-UI-006**   Send Purchase    1\. Open a DRAFT PO. 2. Click Send. 3.
                       Order         Confirm. Expected: Status changes to
                                    SENT. Send button disappears. Receive
                                               button appears.

   **TC-UI-007**     Record GRN    1\. Open a SENT PO. 2. Click Receive. 3.
                                    Enter received quantities. 4. Submit.
                                   Expected: Status → PARTIALLY_RECEIVED or
                                   FULLY_RECEIVED. Stock levels updated on
                                                 Stock page.

   **TC-UI-008**      Complete     1\. Login as Kitchen Manager. 2. Kitchen
                  Production Order    \> Production Orders \> Create. 3.
                                     Select recipe, kitchen, quantity. 4.
                                   Start. 5. Complete with yield. Expected:
                                    Status COMPLETED. Semi-finished stock
                                                   updated.

   **TC-UI-009**       Record      1\. Login as Canteen Manager. 2. Canteen
                    Consumption      \> Consumption. 3. Select menu item,
                                   quantity. 4. Submit. Expected: Finished
                                   goods stock decremented. Record appears
                                             in consumption list.

   **TC-UI-010**    Submit Daily       1\. Login as Canteen Manager. 2.
                       Report        Generate report for today. 3. Review
                                    line items. 4. Add remarks. 5. Submit.
                                      Expected: Status SUBMITTED. Submit
                                      button disabled after submission.

   **TC-UI-011**   Approve Daily      1\. Login as Admin. 2. Navigate to
                   Report (Admin)   Canteen \> Daily Reports \> Submitted.
                                      3. Open report. 4. Click Approve.
                                     Expected: Status → APPROVED. Canteen
                                        manager sees approved status.

   **TC-UI-012**    RBAC: Store    1\. Login as Store Manager. Expected: No
                   Manager cannot  \'Admin\' menu item visible in sidebar.
                   see Admin menu     Direct navigation to /admin/users
                                         redirects to /unauthorized.
  --------------- ---------------- ----------------------------------------

**5.3 Sample Playwright Script**

+---------------------------------------------------------------------+
| // tests/login.spec.ts                                              |
|                                                                     |
| import { test, expect } from \'@playwright/test\';                  |
|                                                                     |
| import { LoginPage } from \'./pages/LoginPage\';                    |
|                                                                     |
| import { OtpPage } from \'./pages/OtpPage\';                        |
|                                                                     |
| test(\'TC-UI-001: Admin can login and see dashboard\', async ({     |
| page }) =\> {                                                       |
|                                                                     |
| const loginPage = new LoginPage(page);                              |
|                                                                     |
| const otpPage = new OtpPage(page);                                  |
|                                                                     |
| await loginPage.goto();                                             |
|                                                                     |
| await loginPage.enterEmail(\'admin@cms.org\');                      |
|                                                                     |
| await loginPage.enterPassword(\'Admin@123\');                       |
|                                                                     |
| await loginPage.clickLogin();                                       |
|                                                                     |
| // OTP page should appear                                           |
|                                                                     |
| await expect(page).toHaveURL(/\\/verify-otp/);                      |
|                                                                     |
| await expect(page.getByText(\'OTP sent to your registered           |
| email\')).toBeVisible();                                            |
|                                                                     |
| // Fetch OTP from test mail server (MailHog API)                    |
|                                                                     |
| const otp = await fetchLatestOtp(\'admin@cms.org\');                |
|                                                                     |
| await otpPage.enterOtp(otp);                                        |
|                                                                     |
| await otpPage.clickVerify();                                        |
|                                                                     |
| // Dashboard reached                                                |
|                                                                     |
| await expect(page).toHaveURL(/\\/dashboard/);                       |
|                                                                     |
| await expect(page.getByText(\'Welcome, Rajesh\')).toBeVisible();    |
|                                                                     |
| await                                                               |
| expect(page.getByTestId(\'sidebar-menu-admin\')).toBeVisible();     |
|                                                                     |
| });                                                                 |
|                                                                     |
| test(\'TC-UI-012: Store Manager cannot see Admin menu\', async ({   |
| page }) =\> {                                                       |
|                                                                     |
| await loginAs(page, \'store@cms.org\', \'Store@123\');              |
|                                                                     |
| await                                                               |
| expect(page.getByTestId(\'sidebar-menu-admin\')).not.toBeVisible(); |
|                                                                     |
| await page.goto(\'/admin/users\');                                  |
|                                                                     |
| await expect(page).toHaveURL(/\\/unauthorized/);                    |
|                                                                     |
| });                                                                 |
+---------------------------------------------------------------------+

**6. PERFORMANCE TESTING**

**6.1 Approach & Targets**

Performance testing uses k6 (JavaScript-based load testing tool). Tests
run against the staging environment. Test scenarios simulate realistic
user behavior across all modules.

  --------------------- --------------------- -----------------------
       **Metric**            **Target**          **Test Scenario**

   **P95 Response Time        \< 500ms         50 concurrent users,
   (read endpoints)**                         5-minute sustained load

   **P95 Response Time        \< 2000ms        50 concurrent users,
   (write endpoints)**                        5-minute sustained load

  **P99 Response Time**       \< 3000ms        50 concurrent users,
                                              5-minute sustained load

     **Error Rate**      0% at nominal load      50 VUs, no errors
                                                     expected

     **Throughput**         ≥ 200 req/sec       Ramp to 200 req/sec
                            (system-wide)         over 2 minutes

   **Spike Handling**      No errors at 2×     Spike test: 0→100 VUs
                        nominal (100 VUs) for    in 10s, hold 30s
                                 30s          

  **DB Connection Pool    No HikariCP pool     Monitor pool metrics
      Saturation**           exhaustion          during peak load
  --------------------- --------------------- -----------------------

**6.2 Sample k6 Load Test Script**

+----------------------------------------------------------------------+
| // load-tests/stock-api.js                                           |
|                                                                      |
| import http from \'k6/http\';                                        |
|                                                                      |
| import { check, sleep } from \'k6\';                                 |
|                                                                      |
| import { Rate, Trend } from \'k6/metrics\';                          |
|                                                                      |
| const errorRate = new Rate(\'errors\');                              |
|                                                                      |
| const stockGetTrend = new Trend(\'stock_get_duration\', true);       |
|                                                                      |
| export const options = {                                             |
|                                                                      |
| stages: \[                                                           |
|                                                                      |
| { duration: \'1m\', target: 50 }, // Ramp up to 50 VUs               |
|                                                                      |
| { duration: \'5m\', target: 50 }, // Hold at 50 VUs                  |
|                                                                      |
| { duration: \'1m\', target: 0 }, // Ramp down                        |
|                                                                      |
| \],                                                                  |
|                                                                      |
| thresholds: {                                                        |
|                                                                      |
| \'http_req_duration{name:stock_list}\': \[\'p(95)\<500\'\],          |
|                                                                      |
| \'http_req_duration{name:po_create}\': \[\'p(95)\<2000\'\],          |
|                                                                      |
| \'errors\': \[\'rate\<0.01\'\], // \< 1% error rate                  |
|                                                                      |
| },                                                                   |
|                                                                      |
| };                                                                   |
|                                                                      |
| const BASE_URL = \'http://cms-staging:8080/api/v1\';                 |
|                                                                      |
| const TOKEN = \_\_ENV.JWT_TOKEN; // Injected via k6 env              |
|                                                                      |
| export default function () {                                         |
|                                                                      |
| const params = {                                                     |
|                                                                      |
| headers: { Authorization: \`Bearer \${TOKEN}\` },                    |
|                                                                      |
| tags: { name: \'stock_list\' },                                      |
|                                                                      |
| };                                                                   |
|                                                                      |
| // GET stock list                                                    |
|                                                                      |
| const stockRes =                                                     |
| http.get(\`\${BASE_URL}/store/stock?locationId=\${\_\_ENV.LOC_ID}\`, |
| params);                                                             |
|                                                                      |
| stockGetTrend.add(stockRes.timings.duration);                        |
|                                                                      |
| check(stockRes, {                                                    |
|                                                                      |
| \'stock list 200\': (r) =\> r.status === 200,                        |
|                                                                      |
| \'stock list \< 500ms\': (r) =\> r.timings.duration \< 500,          |
|                                                                      |
| });                                                                  |
|                                                                      |
| errorRate.add(stockRes.status !== 200);                              |
|                                                                      |
| sleep(1); // 1 second think time between requests                    |
|                                                                      |
| }                                                                    |
+----------------------------------------------------------------------+

**7. SECURITY TESTING**

**7.1 Security Test Cases**

  ---------------- ---------------- ---------------------------------------------
     **TC ID**       **Category**      **Test Description & Expected Result**

   **TC-SEC-001**   Authentication      Send request to /api/v1/users with no
                                         Authorization header. Expected: 401
                                                    Unauthorized.

   **TC-SEC-002**   Authentication   Send request with an expired JWT (manually
                                    set exp to past). Expected: 401 Unauthorized.

   **TC-SEC-003**   Authentication  Send request with a JWT signed by a different
                                          key. Expected: 401 Unauthorized.

   **TC-SEC-004**  Token Revocation Login → get access token → logout → use same
                                        access token on a protected endpoint.
                                          Expected: 401 Unauthorized (token
                                                    blacklisted).

   **TC-SEC-005**        RBAC          Login as ROLE_STORE_MANAGER. Call POST
                                       /api/v1/users. Expected: 403 Forbidden.

   **TC-SEC-006**        RBAC          Login as ROLE_KITCHEN_MANAGER. Call GET
                                    /api/v1/store/stock. Expected: 403 Forbidden.

   **TC-SEC-007**   Rate Limiting   Send 6 POST /auth/login requests from same IP
                                      within 60 seconds. Expected: 6th request
                                           returns 429 Too Many Requests.

   **TC-SEC-008**   Rate Limiting   Send 4 POST /auth/request-otp for same email
                                       within 5 minutes. Expected: 4th request
                                                    returns 429.

   **TC-SEC-009**   SQL Injection      Send email field as: admin@cms.org\' OR
                                     \'1\'=\'1. Expected: 400 validation failure
                                     (email regex reject). No SQL error exposed.

   **TC-SEC-010**        XSS                     Send firstName as:
                                        \<script\>alert(\'xss\')\</script\>.
                                       Expected: 400 validation failure (regex
                                     reject). Never reflected back in response.

   **TC-SEC-011**        IDOR       Login as User A (canteen manager). Attempt to
                                      approve daily report ID belonging to User
                                               B\'s canteen via PATCH
                                     /api/v1/canteen/daily-reports/{id}/approve.
                                    Expected: 403 Forbidden (only ROLE_ADMIN can
                                                      approve).

   **TC-SEC-012**    Brute Force     Send 10 login requests with wrong passwords
                                       rapidly from same IP. Expected: First 5
                                        return 401. Requests 6-10 return 429.

   **TC-SEC-013**  Password Policy      Attempt to create user with password
                                     \'password\'. Expected: 400 with validation
                                      error (no uppercase, no digit, no special
                                                       char).

   **TC-SEC-014**   Sensitive Data   Create a user via API. Check response body.
                     in Response    Expected: No password field in response. Only
                                          hashed confirmation not present.

   **TC-SEC-015**        CORS           Send request to /api/v1/users from an
                                       unlisted origin (http://attacker.com).
                                         Expected: Response does not include
                                       Access-Control-Allow-Origin header for
                                                    attacker.com.
  ---------------- ---------------- ---------------------------------------------

**8. UAT & DEFECT MANAGEMENT**

**8.1 UAT Approach**

User Acceptance Testing (UAT) is conducted by designated business users
(one per role) on the staging environment. The QA team prepares test
scripts as step-by-step guided scenarios based on the SRS functional
requirements. UAT is the final gate before production deployment.

  ------------- ---------------- -------------------------------------
      **UAT     **Business User        **Scenario Description**
   Scenario**        Role**      

   **UAT-001**       Admin        Create 3 new user accounts (one per
                                 role). Verify email receipt. Login as
                                 each user to confirm credentials and
                                       role-appropriate access.

   **UAT-002**   Store Manager   Create a purchase order for 5 items.
                                     Send to supplier. Record GRN
                                    (partial). Verify stock levels
                                 updated. Record final GRN. Verify PO
                                          is FULLY_RECEIVED.

   **UAT-003**   Store Manager      Create a transfer challan from
                                  Central Warehouse to Block B Store.
                                 Dispatch. Verify stock deducted from
                                    source. Receive at destination.
                                        Verify stock credited.

   **UAT-004**  Kitchen Manager  Create a recipe (Chapati Dough: wheat
                                      flour, water, salt). Create
                                   production order for 50 batches.
                                  Start. Complete with actual yield.
                                  Verify semi-finished stock updated.

   **UAT-005**  Canteen Manager      Record 30 portions of Chapati
                                  consumed. Record 5 portions wasted
                                   (reason: Expired). Generate daily
                                   report. Submit. Verify line item
                                       calculations are correct.

   **UAT-006**       Admin       Open submitted daily reports. Review
                                 two reports. Approve one. Reject one
                                  with reason. Verify canteen manager
                                   sees the rejection reason and can
                                               resubmit.

   **UAT-007**     All roles      Verify that each role sees only the
                                    correct menu items. Verify that
                                 direct URL navigation to unauthorized
                                  screens redirects to /unauthorized.
  ------------- ---------------- -------------------------------------

**8.2 Defect Severity Classification**

  -------------- ---------------- --------------------------------------------
   **Severity**   **Definition**                  **Examples**

     **P1 ---    System unusable   Login fails for all users. PO send crashes
    Critical**                         the server. Data corruption on GRN
                                                   recording.

     **P2 ---      Core feature   RBAC not enforced (Store Manager can approve
      High**          broken       daily reports). Stock not updated on GRN.
                                            Rate limit not working.

     **P3 ---    Feature degraded     Pagination not working on item list.
     Medium**                       Incorrect WAP calculation. OTP email not
                                          sent but workflow continues.

  **P4 --- Low**   Minor issue      UI alignment issue. Sort order wrong on
                                       audit log. Typo in error message.
  -------------- ---------------- --------------------------------------------

**8.3 Defect Management Process**

- All defects logged in JIRA (or equivalent issue tracker) with: title,
  severity, steps to reproduce, expected result, actual result,
  screenshot/log, environment.

- P1/P2 defects block release. Must be fixed and retested before
  go/no-go.

- P3 defects are fixed in the same sprint if capacity allows, else
  deferred to next sprint.

- P4 defects are logged as backlog items and prioritized in future
  sprint planning.

- All fixed defects undergo regression testing. Automated regression
  suite re-run on every fix.

  ---------------- ---------------- ---------------- ----------------
  **Prepared By**  **Reviewed By**  **Approved By**      **Date**

    CMS QA Team     Technical Lead  Project Manager     June 2026
  ---------------- ---------------- ---------------- ----------------
