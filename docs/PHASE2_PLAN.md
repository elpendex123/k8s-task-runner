# Phase 2: Task Catalog & Execution

**Status:** PENDING
**Estimated Complexity:** High (AWX integration, dynamic forms, email setup)
**Previous Phase:** Phase 1 ✅ COMPLETE

---

## Goal

Enable users to browse available tasks, execute them with dynamic parameter forms, trigger AWX jobs, receive email notifications, and view execution history with results.

## Deliverables

By the end of Phase 2, users will be able to:
1. View a catalog of all 6 task types with descriptions and risk levels
2. Click on a task to execute it with a dynamically-rendered form
3. Submit parameters and trigger an AWX job
4. Receive email notification when job starts
5. View execution history with status and duration
6. View detailed results of past executions
7. See the full job summary
8. Receive email notification when job completes

---

## Implementation Tasks

### Task 2.1: Task Catalog Page

**Objective:** Display all available tasks from database as a card grid

**Files to Create:**
- `src/main/java/com/taskrunner/controller/TaskController.java`
- `src/main/resources/templates/task-catalog.html`

**Requirements:**
- GET `/tasks` endpoint - requires authentication
- Fetch all TaskDefinition records from database
- Display as card grid with:
  - Task name (large)
  - Description (subtitle)
  - Risk level badge (color-coded: green/yellow/red)
  - "Execute" button/link
- Responsive grid layout (4 columns on desktop, 2 on tablet, 1 on mobile)
- Link each card to task execution form: `/tasks/{id}/execute`

**Database Queries:**
- `TaskDefinitionRepository.findAll()` to get all 6 tasks

**Testing:**
- Navigate to `/tasks` after login
- Verify all 6 tasks display with correct information
- Verify risk level badges have correct colors
- Verify click on task redirects to execution form

---

### Task 2.2: Dynamic Task Execution Form

**Objective:** Render a form with fields based on task's parameter_schema JSON

**Files to Create:**
- `src/main/java/com/taskrunner/controller/TaskExecutionController.java` (separate from TaskController)
- `src/main/resources/templates/task-execute.html`
- `src/main/java/com/taskrunner/dto/TaskExecutionRequest.java`

**Requirements:**
- GET `/tasks/{id}/execute` - display form
- Form fields generated dynamically from `task_definitions.parameter_schema` JSON
- Supported field types (from V4_seed_task_definitions.sql):
  - `text` - text input
  - `textarea` - multi-line text area
  - `number` - numeric input
  - `select` - dropdown with options
  - `password` - masked password input

**Form Features:**
- Task name as heading
- Task description below heading
- Risk level badge (color-coded)
- Dynamic field rendering based on schema
- Submit button: "Execute Task"
- Cancel/back link
- Client-side validation (HTML5 required, type validation)

**Data Binding:**
- `TaskExecutionRequest` DTO with dynamic map or flexible structure:
  ```java
  @Data
  class TaskExecutionRequest {
      Long taskDefinitionId;
      Map<String, String> parameters; // dynamic key-value pairs
  }
  ```

**Form Submission:**
- POST `/tasks/{id}/execute`
- Validate all required fields are present
- Convert parameters to JSON for storage
- Call TaskExecutionService to trigger job

**Testing:**
- Load each of 6 task forms
- Verify correct fields render for each task
- Verify field types (text, textarea, number, select, password)
- Submit form with valid data
- Verify job execution (see Task 2.3)

---

### Task 2.3: AWX REST Client

**Objective:** Communicate with AWX REST API to launch and monitor jobs

**Files to Create:**
- `src/main/java/com/taskrunner/service/AwxService.java`
- `src/main/java/com/taskrunner/dto/AwxJobResponse.java`
- `src/main/java/com/taskrunner/dto/AwxJobLaunchRequest.java`

**Requirements:**
- RestTemplate or WebClient for HTTP communication
- Configuration in `application.properties`:
  ```properties
  awx.url=http://localhost:8052  # or environment variable
  awx.token=xxxxxxxxxxxx        # or environment variable
  ```

**Methods to Implement:**

#### 1. Launch Job
```java
AwxJobResponse launchJob(Long templateId, Map<String, Object> extraVars)
```
- POST `/api/v2/job_templates/{templateId}/launch/`
- Request body: `{ "extra_vars": {...} }`
- Returns: Job ID and status
- Throws: Exception with AWX error message if 4xx/5xx response

#### 2. Get Job Status
```java
AwxJobResponse getJobStatus(Long jobId)
```
- GET `/api/v2/jobs/{jobId}/`
- Returns: Current job status (pending, running, success, failed, error)
- Fields needed: id, status, started, finished, elapsed, failed

#### 3. Get Job Output/Logs
```java
String getJobStdout(Long jobId)
```
- GET `/api/v2/jobs/{jobId}/stdout/?format=txt`
- Returns: Full job log as plain text

**Error Handling:**
- Catch and log HTTP errors
- Throw custom exception with user-friendly message
- Never expose internal AWS credentials or sensitive data in error messages
- Log full error response at DEBUG level

**Testing:**
- Mock AWX server for unit tests (use WireMock or MockServer)
- Test successful job launch
- Test job status polling
- Test error scenarios (401 unauthorized, 404 not found, 500 server error)

**Notes:**
- AWX authentication: Bearer token in Authorization header
- Extra vars passed as JSON in request body
- Job creation is async - returns immediately with job ID
- Job needs to be polled for status updates (see Task 2.5)

---

### Task 2.4: Task Execution Service

**Objective:** Orchestrate the flow: save to DB → launch AWX job → send email → return result

**Files to Create:**
- `src/main/java/com/taskrunner/service/TaskExecutionService.java`

**Requirements:**

#### Method: Execute Task
```java
TaskExecution executeTask(Long taskDefinitionId, Map<String, String> parameters, String username)
```

**Flow:**
1. Load TaskDefinition from database
2. Create TaskExecution entity with:
   - task_definition_id
   - executed_by (username from Spring Security)
   - parameters (as JSON)
   - status = "PENDING"
   - created_at = now
3. Save to database
4. Call AwxService.launchJob():
   - templateName = task_definition.awx_template_name
   - extraVars = parameters map
5. On successful launch:
   - Update TaskExecution: status = "RUNNING", awx_job_id = returned ID, started_at = now
   - Save to database
   - Call EmailService.sendJobStartedEmail() (see Task 2.6)
   - Return updated TaskExecution
6. On AWX error:
   - Update TaskExecution: status = "FAILED", result_summary = error message
   - Do NOT send email
   - Log error
   - Throw exception to be caught by controller

**Transaction Handling:**
- Use `@Transactional` to ensure all DB changes are atomic
- If email send fails, don't let it fail the job launch (log and continue)

**Testing:**
- Mock TaskDefinitionRepository and AwxService
- Verify TaskExecution saved with correct status
- Verify AWX job launched with correct template and parameters
- Verify email triggered after successful launch
- Verify error handling on AWX failure

---

### Task 2.5: Email Notifications (AWS SES)

**Objective:** Send HTML emails when job starts and completes

**Files to Create:**
- `src/main/java/com/taskrunner/service/EmailService.java`
- `src/main/java/com/taskrunner/config/AwsConfig.java`
- `src/main/resources/templates/email/job-started.html`
- `src/main/resources/templates/email/job-completed.html`

**Requirements:**

#### EmailService Methods:

1. Send Job Started Email
```java
void sendJobStartedEmail(TaskExecution execution)
```
- Subject: `[K8S-TASK-RUNNER] Job Started: {task_type} - {target_resource}`
- Body: HTML template `job-started.html`
- Variables: task name, executed by, parameters, AWX job ID, timestamp
- Recipients: from `notification.email.recipients` property (comma-separated)

2. Send Job Completed Email
```java
void sendJobCompletedEmail(TaskExecution execution)
```
- Subject: `[K8S-TASK-RUNNER] Job {SUCCESS|FAILED}: {task_type} - {target_resource}`
- Body: HTML template `job-completed.html`
- Variables: result status, duration, summary output, link to results page
- Recipients: same as above

#### AWS SES Configuration
- `src/main/java/com/taskrunner/config/AwsConfig.java`:
  ```java
  @Bean
  public SesClient sesClient() {
      return SesClient.builder()
          .region(Region.of(awsRegion))
          .build();
  }
  ```
- Use AWS SDK for Java v2
- Configuration in `application.properties`:
  ```properties
  aws.ses.from-email=ops@yourdomain.com
  aws.ses.region=us-east-1
  notification.email.recipients=admin@company.com,oncall@company.com
  ```
- AWS credentials: Use EC2 instance IAM role (in production)

#### Email Templates
- `job-started.html`:
  - Who triggered it
  - Task type and name
  - Parameters submitted
  - AWX job ID
  - Timestamp (formatted)
  - Professional HTML styling

- `job-completed.html`:
  - Result: SUCCESS / FAILED / ERROR
  - Duration (completed_at - started_at)
  - Summary output
  - Link to results page in app
  - Professional HTML styling

**Error Handling:**
- Log email send failures (don't fail the job if email fails)
- Use Try-Catch to prevent email errors from crashing the application
- Track failed emails for manual follow-up

**Testing:**
- Mock SES client for unit tests
- Verify email content is generated correctly
- Verify recipients are read from properties
- Verify HTML templates render without errors
- Local: Use MailHog or similar to test email delivery

---

### Task 2.6: Execution History Page

**Objective:** Display paginated table of all task executions

**Files to Create:**
- Enhanced `TaskController` with new method
- `src/main/resources/templates/history.html`

**Requirements:**
- GET `/history` - requires authentication
- Display paginated table (20 per page, sorted by created_at DESC)
- Columns:
  - Timestamp (created_at, formatted)
  - Task Type
  - Executed By (username)
  - Parameters (truncated summary or icon)
  - Status (badge with color: green/orange/red)
  - Duration (if completed)
  - Link to detail page

**Pagination:**
- Use Spring Data's `Page<TaskExecution>`
- Query: `findByOrderByCreatedAtDesc(Pageable)` or similar
- Display page 1 by default
- Show page numbers, prev/next buttons
- Show total count

**Filtering (optional for Phase 2):**
- Filter by status
- Filter by executed_by
- Filter by date range

**Testing:**
- Create multiple test executions
- Navigate to `/history`
- Verify pagination works
- Verify correct columns display
- Verify sorting (newest first)
- Click on execution to view detail

---

### Task 2.7: Execution Detail Page

**Objective:** Show full details of a single task execution

**Files to Create:**
- `src/main/resources/templates/execution-detail.html`
- New controller method: GET `/history/{id}`

**Requirements:**
- GET `/history/{id}` - display detail page
- Page must verify the execution exists (404 if not found)
- Display all information:
  - Task name and type
  - Risk level badge
  - Executed by (user)
  - Status (badge)
  - All parameters (formatted as key-value pairs)
  - Started at timestamp
  - Completed at timestamp (if available)
  - Duration (if completed)
  - AWX job ID (if available)
  - Result summary (text block)
  - S3 log link (if available - see Task 2.8)

**Back Button:**
- Link to return to `/history`

**Testing:**
- Click on execution from history page
- Verify all fields display correctly
- Verify back button works
- Verify 404 on invalid execution ID

---

### Task 2.8: S3 Log Storage (Phase 2 Part B - Optional)

**Objective:** Archive full AWX job logs to S3 for long-term storage

**Note:** This is included in Phase 2 plan but can be deferred to Phase 3 if time is limited.

**Files (if implementing):**
- `src/main/java/com/taskrunner/service/S3LogService.java`
- Enhanced `AwsConfig.java` with S3 client

**Requirements:**
- After job completes, fetch full stdout from AWX
- Upload to S3 with key pattern: `logs/{year}/{month}/{day}/execution-{execution_id}-awx-{awx_job_id}.txt`
- Update TaskExecution.s3_log_key in database
- Generate presigned URL (1-hour expiry) for viewing
- Display link on execution detail page

---

## Testing Strategy

### Unit Tests
- AwxService: Mock HTTP responses, test all methods
- TaskExecutionService: Mock repositories and services
- EmailService: Mock SES client
- Controllers: Mock services, test happy path and errors

### Integration Tests (if time permits)
- End-to-end flow with test database
- Mock AWX and SES services
- Verify complete flow: form submit → DB save → AWX call → email send

### Manual Testing
- Create test task executions
- Verify email arrives (use MailHog locally)
- Check database records are created correctly
- Verify AWX job IDs are captured

---

## Configuration Required

### application.properties additions:
```properties
# AWX
awx.url=${AWX_URL:http://localhost:8052}
awx.token=${AWX_API_TOKEN}
awx.timeout=30

# AWS SES
aws.ses.from-email=${SES_FROM_EMAIL:ops@taskrunner.local}
aws.ses.region=${AWS_REGION:us-east-1}
notification.email.recipients=${NOTIFICATION_EMAILS:admin@localhost}

# S3 (for Task 2.8)
aws.s3.log-bucket=${S3_LOG_BUCKET}
aws.s3.region=${AWS_REGION}
```

### Environment Variables (for local testing):
```bash
AWX_URL=http://localhost:8052
AWX_API_TOKEN=yourtoken
AWS_REGION=us-east-1
SES_FROM_EMAIL=test@example.com
NOTIFICATION_EMAILS=test@example.com
```

---

## Known Dependencies

- **AWX**: Must be running and accessible
  - Test with: `curl -H "Authorization: Bearer {token}" http://awx-url/api/v2/`
- **AWS SES** (or local mock for testing)
  - Account must be verified in SES
  - Sender email must be verified
- **S3 bucket** (if doing Task 2.8)
  - Bucket must exist and be writable

---

## Success Criteria

All of the following must be true for Phase 2 completion:

1. ✅ Task catalog page loads with all 6 tasks
2. ✅ Each task card is clickable and navigates to execution form
3. ✅ Dynamic form renders correct fields for each task
4. ✅ Form submission saves to database with RUNNING status
5. ✅ AWX job is launched successfully
6. ✅ Job start email is sent to configured recipients
7. ✅ Execution appears in history page
8. ✅ History page shows paginated list sorted by newest first
9. ✅ Execution detail page shows all information correctly
10. ✅ Status badge colors are correct (green/orange/red)
11. ✅ No unhandled exceptions - all errors logged gracefully
12. ✅ All 4 commits pushed to GitHub with conventional messages

---

## Recommended Implementation Order

1. **Task 2.1** - Task Catalog (simple, no dependencies)
2. **Task 2.2** - Execution Form (UI only, no external calls)
3. **Task 2.3** - AWX Service (core integration, needs mocking for testing)
4. **Task 2.4** - Execution Service (orchestration layer)
5. **Task 2.5** - Email Service (notification system)
6. **Task 2.6** - History Page (read-only, simple queries)
7. **Task 2.7** - Execution Detail (read-only, simple queries)
8. **Task 2.8** - S3 Logs (optional, nice-to-have)

---

## Risk Areas

1. **AWX Integration**: Requires running AWX instance
   - Mitigation: Use mock/test AWX for development

2. **Email Configuration**: SES verification and credentials
   - Mitigation: Test locally with MailHog first

3. **Dynamic Form Rendering**: Parameter schema JSON parsing
   - Mitigation: Thorough testing with all 6 task schemas

4. **Async Job Status**: Jobs are async in AWX
   - Mitigation: Polling mechanism or webhooks (Phase 3)

---

## Next Phase Preview (Phase 3)

- Background job status poller (scheduled task)
- S3 log archival with presigned URLs
- CSS polish and styling enhancements
- Pagination and filtering on history page
- Error handling and retry logic

---

## Notes

- All commits should include clear messages
- Tests should be comprehensive but focused
- Keep security in mind (no secrets in logs, validate inputs)
- Performance: Consider pagination and query optimization early
