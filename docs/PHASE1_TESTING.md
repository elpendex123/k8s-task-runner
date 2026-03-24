# Phase 1: Testing & Code Coverage

**Status:** IN PROGRESS
**Code Coverage Goal:** 80%+ using JaCoCo
**Test Framework:** JUnit 5 + Mockito

---

## JaCoCo Configuration

### Gradle Setup
Added to `build.gradle`:
```groovy
plugins {
    id 'jacoco'
}

jacoco {
    toolVersion = "0.8.10"
}

jacocoTestReport {
    dependsOn test
    reports {
        xml.required = true
        html.required = true
        csv.required = false
    }
}

test.finalizedBy jacocoTestReport

// Coverage verification
jacocoTestCoverageVerification {
    violationRules {
        rule {
            element = 'CLASS'
            excludes = ['**/config/*', '**/dto/*']
            includes = ['com.taskrunner.service.*', 'com.taskrunner.controller.*']

            limit {
                counter = 'LINE'
                value = 'COVEREDRATIO'
                minimum = 0.80
            }
        }
    }
}

test.finalizedBy jacocoTestCoverageVerification
```

### Running Coverage Reports
```bash
# Generate report
./gradlew jacocoTestReport

# View HTML report
open build/reports/jacoco/test/html/index.html

# Check coverage verification
./gradlew jacocoTestCoverageVerification
```

---

## Testing Tasks - All Java Classes

### ✅ Model Classes (Unit Tests)

#### User.java
**File:** `src/test/java/com/taskrunner/model/UserTest.java`
- [ ] Test entity creation with constructor
- [ ] Test all getters and setters
- [ ] Test @PrePersist hook sets createdAt
- [ ] Test validation annotations (username not blank, email valid)
- [ ] Test equals/hashCode (if implemented)

#### TaskDefinition.java
**File:** `src/test/java/com/taskrunner/model/TaskDefinitionTest.java`
- [ ] Test entity creation
- [ ] Test all getters and setters
- [ ] Test JSON column handling for parameter_schema
- [ ] Test @PrePersist hook
- [ ] Test validation annotations

#### TaskExecution.java
**File:** `src/test/java/com/taskrunner/model/TaskExecutionTest.java`
- [ ] Test entity creation
- [ ] Test all getters and setters
- [ ] Test ManyToOne relationship with TaskDefinition
- [ ] Test JSON column for parameters
- [ ] Test @PrePersist hook
- [ ] Test status field (enum-like values)

---

### ✅ Repository Classes (Integration Tests)

#### UserRepository.java
**File:** `src/test/java/com/taskrunner/repository/UserRepositoryTest.java`
- [ ] Test findByUsername - when exists
- [ ] Test findByUsername - when not exists
- [ ] Test findByEmail - when exists
- [ ] Test findByEmail - when not exists
- [ ] Test save and retrieve
- [ ] Test update operation
- [ ] Test delete operation

#### TaskDefinitionRepository.java
**File:** `src/test/java/com/taskrunner/repository/TaskDefinitionRepositoryTest.java`
- [ ] Test findAll returns all 6 seeded tasks
- [ ] Test findByTaskType returns correct task
- [ ] Test findByRiskLevel filters correctly
- [ ] Test findByAwxTemplateName finds correct template
- [ ] Test CRUD operations

#### TaskExecutionRepository.java
**File:** `src/test/java/com/taskrunner/repository/TaskExecutionRepositoryTest.java`
- [ ] Test findByExecutedByOrderByCreatedAtDesc
- [ ] Test findByStatusOrderByCreatedAtDesc
- [ ] Test findTop10ByOrderByCreatedAtDesc
- [ ] Test findByAwxJobId
- [ ] Test sorting order is DESC by created_at
- [ ] Test limit of 10 in findTop10

---

### ✅ Service Classes (Unit Tests with Mocks)

#### CustomUserDetailsService.java
**File:** `src/test/java/com/taskrunner/service/CustomUserDetailsServiceTest.java`
- [ ] Test loadUserByUsername - user exists
- [ ] Test loadUserByUsername - user not found throws exception
- [ ] Test returns UserDetails with correct username
- [ ] Test returns UserDetails with correct password
- [ ] Test returns UserDetails with ROLE_ADMIN authority
- [ ] Test enabled flag is respected

**Mocks Needed:**
- Mock UserRepository

---

### ✅ Controller Classes (Unit Tests with MockMvc)

#### LoginController.java
**File:** `src/test/java/com/taskrunner/controller/LoginControllerTest.java`
- [ ] Test GET /login returns login.html template
- [ ] Test GET /login doesn't require authentication
- [ ] Test GET / redirects to /login if not authenticated
- [ ] Test GET / redirects to dashboard if authenticated
- [ ] Test form submission with valid credentials succeeds
- [ ] Test form submission with invalid credentials fails

**Mocks Needed:**
- Mock CustomUserDetailsService
- Mock Spring Security context

#### DashboardController.java
**File:** `src/test/java/com/taskrunner/controller/DashboardControllerTest.java`
- [ ] Test GET / requires authentication
- [ ] Test GET / returns dashboard template
- [ ] Test model contains recentExecutions attribute
- [ ] Test fetches top 10 executions ordered by created_at DESC
- [ ] Test with empty execution list (0 executions)
- [ ] Test with 10+ executions (only returns top 10)

**Mocks Needed:**
- Mock TaskExecutionRepository
- Mock Spring Security context

---

### ✅ DTO Classes (Unit Tests)

#### TaskExecutionRequest.java
**File:** `src/test/java/com/taskrunner/dto/TaskExecutionRequestTest.java`
- [ ] Test creation with constructor
- [ ] Test all getters and setters
- [ ] Test validation annotations (if any)
- [ ] Test parameter map handling

#### AwxJobResponse.java
**File:** `src/test/java/com/taskrunner/dto/AwxJobResponseTest.java`
- [ ] Test JSON deserialization from AWX response
- [ ] Test all fields are mapped correctly
- [ ] Test optional fields handling

---

### ✅ Configuration Classes (Integration Tests)

#### SecurityConfig.java
**File:** `src/test/java/com/taskrunner/config/SecurityConfigTest.java`
- [ ] Test BCryptPasswordEncoder bean is created
- [ ] Test DaoAuthenticationProvider bean is created
- [ ] Test SecurityFilterChain allows public access to /login
- [ ] Test SecurityFilterChain allows public access to /css/**
- [ ] Test SecurityFilterChain requires auth for other endpoints
- [ ] Test form login configured correctly
- [ ] Test logout configured correctly

**Test Context:** Use @SpringBootTest or @WebMvcTest

---

### ✅ Initialization Classes (Unit Tests)

#### InitializeUsers.java
**File:** `src/test/java/com/taskrunner/InitializeUsersTest.java`
- [ ] Test CommandLineRunner bean is created
- [ ] Test admin user is created if not exists
- [ ] Test admin user is not duplicated on second run
- [ ] Test bcrypt hash is generated correctly
- [ ] Test default password is hashed (not plain text)

**Mocks Needed:**
- Mock UserRepository
- Mock PasswordEncoder

---

## Test Coverage Targets

| Class | Target | Files |
|-------|--------|-------|
| Model Classes | 95% | User, TaskDefinition, TaskExecution |
| Repository | 85% | UserRepository, TaskDefinitionRepository, TaskExecutionRepository |
| Controller | 90% | LoginController, DashboardController |
| Service | 90% | CustomUserDetailsService, InitializeUsers |
| Config | 85% | SecurityConfig |
| DTO | 100% | TaskExecutionRequest, AwxJobResponse |
| **OVERALL** | **80%** | All classes combined |

---

## Test Execution Commands

```bash
# Run all tests
./gradlew test

# Run tests with coverage
./gradlew test jacocoTestReport

# Generate and view coverage report
./gradlew jacocoTestReport && open build/reports/jacoco/test/html/index.html

# Verify coverage meets minimum threshold
./gradlew jacocoTestCoverageVerification

# Run specific test class
./gradlew test --tests UserTest

# Run tests with debug output
./gradlew test --debug
```

---

## Testing Checklist

### Setup Phase
- [ ] Add JaCoCo to build.gradle
- [ ] Add spring-boot-starter-test dependency (already present)
- [ ] Create test directory structure: `src/test/java/com/taskrunner/`
- [ ] Create test resources directory: `src/test/resources/`

### Model Tests
- [ ] User.java test (all fields, getters, setters, hooks)
- [ ] TaskDefinition.java test
- [ ] TaskExecution.java test

### Repository Tests
- [ ] UserRepository.java test (findByUsername, findByEmail, CRUD)
- [ ] TaskDefinitionRepository.java test (all finder methods)
- [ ] TaskExecutionRepository.java test (all finder methods, ordering)

### Service Tests
- [ ] CustomUserDetailsService.java test (user loading, exception handling)
- [ ] InitializeUsers.java test (user creation, idempotency)

### Controller Tests
- [ ] LoginController.java test (auth flow, template rendering)
- [ ] DashboardController.java test (auth required, model binding)

### Configuration Tests
- [ ] SecurityConfig.java test (beans, filters, authentication)

### DTO Tests
- [ ] TaskExecutionRequest.java test
- [ ] AwxJobResponse.java test

### Coverage Verification
- [ ] Run JaCoCo report generation
- [ ] Verify coverage percentage >= 80%
- [ ] Check HTML report at `build/reports/jacoco/test/html/`
- [ ] Verify all critical paths are covered
- [ ] Identify and document any intentional exclusions

---

## Testing Best Practices

### Unit Tests
- One test class per production class
- Clear test method names: `test{Method}{Condition}{Expected}`
- Use @DisplayName for readable test descriptions
- Mock external dependencies (repositories, services)
- Verify both success and failure paths
- Test edge cases (null, empty, boundary values)

### Integration Tests
- Use @SpringBootTest for full context
- Use @WebMvcTest for controller-specific tests
- Create TestContainer for database tests
- Use @DataJpaTest for repository tests

### Mocking
- Use Mockito for unit tests
- Use `@MockBean` for Spring context
- Use `@Mock` for standalone unit tests
- Verify mock interactions when relevant
- Reset mocks between tests if needed

### Test Data
- Use builders or factories for complex objects
- Keep test data minimal but realistic
- Use parameterized tests for multiple scenarios
- Use @ParameterizedTest for data variation

### Naming
- Test class: `{ClassName}Test`
- Test method: `test{Scenario}{Expected}`
- Readable and self-documenting

---

## Known Testing Challenges

### Repository Tests
- Need test database (H2 or Docker MySQL)
- Solution: Use `@DataJpaTest` with H2 in-memory database
- Alternative: Use TestContainers for real MySQL

### Controller Tests
- Need Spring context and security configuration
- Solution: Use `@WebMvcTest` + `@MockBean` for services
- Use `testRestTemplate` for full stack tests

### Security Tests
- Need to mock SecurityContext or use WithMockUser
- Solution: Use `@WithMockUser` annotation
- Create custom SecurityContextHolder for tests

---

## Continuous Integration Ready

Once tests are complete:
1. All tests pass locally
2. JaCoCo coverage >= 80%
3. No compiler warnings
4. All files formatted consistently
5. Ready for GitHub Actions CI/CD (Phase 5)

---

## Coverage Exclusions (Intentional)

These classes/methods may be excluded from coverage:
- Configuration classes (mostly beans) - covered by integration tests
- DTO getters/setters - can be excluded if auto-generated
- InitializeUsers - covered by integration tests, not unit

---

## Next Steps After Testing

1. Verify all tests pass: `./gradlew test`
2. Generate coverage report: `./gradlew jacocoTestReport`
3. Review HTML report and verify 80%+ coverage
4. Create commit: `feat: add comprehensive test suite with JaCoCo coverage`
5. Tag Phase 1: `git tag v0.1.0-phase1`
6. Push to GitHub: `git push --tags`

---

## Test Execution Timeline

- **Model Tests:** ~10 minutes
- **Repository Tests:** ~15 minutes (database setup)
- **Service Tests:** ~10 minutes
- **Controller Tests:** ~15 minutes
- **Configuration Tests:** ~5 minutes
- **Coverage Report:** ~2 minutes
- **Total:** ~60 minutes

---

## Resources

- [JaCoCo Documentation](https://www.jacoco.org/)
- [JUnit 5 User Guide](https://junit.org/junit5/docs/current/user-guide/)
- [Mockito Documentation](https://javadoc.io/doc/org.mockito/mockito-core/)
- [Spring Boot Testing](https://spring.io/guides/gs/testing-web/)
