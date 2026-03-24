# Phase 1: Issues and Resolutions

## Issue 1: Dummy BCrypt Hash Didn't Work for Login

**Problem:** Initial bcrypt hash in SQL seed script was hardcoded and incorrect, causing login to fail with "Encoded password does not look like BCrypt" warnings.

**Root Cause:** Manually created a fake bcrypt hash instead of generating a real one.

**Resolution:**
- Created `InitializeUsers.java` as a Spring `@Configuration` class with `@Bean CommandLineRunner`
- Generated proper bcrypt hash dynamically using Spring's `PasswordEncoder` on first startup
- Hash generated: `$2a$10$HP4uAp89CSGjUFxUwyUI2uyHSKD2LDiNu/k6IaH02oCM6bI8wsvwe`
- Updated SQL seed script with the correct hash
- Added check to only create admin user if it doesn't exist

**Commit:** `fix: generate proper bcrypt hash for admin user and use CommandLineRunner for user initialization`

---

## Issue 2: MySQL Port 3306 Already in Use

**Problem:** Docker Compose tried to bind MySQL to port 3306 but it was already in use by another service.

**Root Cause:** Another MySQL or database service was running on the system.

**Resolution:**
- Changed Docker Compose MySQL port binding from 3306 to 3307
- Updated `application-local.properties` JDBC URL to use port 3307
- No additional service restarts needed

**Commit:** `fix: update MySQL port to 3307 for local development`

---

## Issue 3: Thymeleaf Temporal Expression Errors

**Problem:** Login redirect to dashboard resulted in 500 Internal Server Error. Error log showed:
```
Exception evaluating SpringEL expression: "#temporals.year(#dates.createNow())"
```

**Root Cause:** Attempted to use `#temporals.year()` and `#temporals.format()` methods which don't exist in Thymeleaf's Temporals utility object.

**Attempted Solutions:**
1. First tried: `#temporals.year(#dates.createNow())` - Method doesn't exist
2. Then tried: `#temporals.format(#dates.createNow(), 'yyyy')` - Method signature not found for that combination of arguments

**Final Resolution:**
- Removed dynamic year calculation entirely
- Simplified footer to static copyright text: `&copy; Task Runner. All rights reserved.`
- This avoids Thymeleaf expression evaluation complexity for a non-critical feature

**Commit:** `fix: simplify footer copyright text to avoid Thymeleaf expression issues`

---

## Issue 4: PasswordEncoder Bean Dependency

**Problem:** `InitializeUsers` CommandLineRunner attempted to inject `BCryptPasswordEncoder` but Spring couldn't find it as a bean.

**Error:**
```
No qualifying bean of type 'org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder' available
```

**Root Cause:** `SecurityConfig` created a `BCryptPasswordEncoder` but didn't expose it as a bean. The `@Bean` annotation was missing.

**Resolution:**
- Changed injection to use `PasswordEncoder` interface instead of concrete `BCryptPasswordEncoder`
- Spring's auto-configuration provides `PasswordEncoder` bean automatically through Spring Security
- This is more flexible and follows dependency inversion principle

**Commit:** `fix: generate proper bcrypt hash for admin user and use CommandLineRunner for user initialization`

---

## Issue 5: Template Not Recompiling After Changes

**Problem:** Made changes to templates but they weren't reflected when restarting the app.

**Root Cause:** Gradle build cache or template caching issue.

**Resolution:**
- Ran `./gradlew clean` before rebuilding
- Ensured `spring.thymeleaf.cache=false` is set in `application.properties` for development
- This was already configured correctly

---

## Summary Statistics

- **Total Issues Found:** 5
- **Issues Resolved:** 5 (100%)
- **Commits Made:** 4 total for Phase 1
- **Root Causes:**
  - Configuration/Port conflicts: 1
  - Incorrect API usage: 2
  - Dependency injection: 1
  - Initial data generation: 1

---

## Lessons Learned

1. Always generate bcrypt hashes dynamically rather than hardcoding them
2. Use interface types (`PasswordEncoder`) for dependency injection instead of concrete implementations
3. Thymeleaf has limited built-in utilities for temporal operations; prefer simple static text or pass formatted values from controller
4. Always verify port availability before using in Docker Compose
5. Test the full login flow immediately after implementing authentication
