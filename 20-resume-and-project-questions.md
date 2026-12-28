# Section 3: Resume and Project-Based Interview Questions

**Target Candidate:** Shivansh Singh Kushwah  
**Experience:** 2+ Years at MPOnline Pvt. Ltd. (Trainee Software Developer: Jun 2024 – May 2025 | Assistant System Engineer – Full Stack: Jun 2025 – Present)  
**Tech Baseline:** .NET 9 / .NET 10 (C# 13/14), Entity Framework Core (EF Core) 9/10, React 18/19 (TypeScript), Angular (Modern Standalone/Signals), Flutter (REST API integration), Microsoft SQL Server (MSSQL), Clean Architecture, CQRS/MediatR, OIDC/PKCE, BFF/API Gateway.

> [!IMPORTANT]
> **How to Use `[Fill in: ...]` Placeholders:**  
> Never invent numbers, team sizes, or database table names in an interview. Wherever your exact project metric, team count, or schema detail is not in your resume, this guide uses `[Fill in: ...]`. **Replace every placeholder with your verified facts before your interview.**

---

## Difficulty Level Index (Quick Navigation)

| Difficulty Level | Questions | Focus Area |
| :--- | :--- | :--- |
| **Level 1 – Beginner** | Q1, Q8, Q14, Q17, Q19, Q21 | Project introductions, business purpose, tech stack basics, role clarity |
| **Level 2 – Intermediate** | Q3, Q4, Q9, Q10, Q11, Q15, Q18, Q20, Q22 | Architecture, API/DB design, auth flows, exports, notifications, workflows |
| **Level 3 – Experienced (2–3 Years)** | Q2, Q5, Q6, Q7, Q12, Q13, Q16, Q23, Q24, Q25, Q26, Q27, Q28 | BFF/Gateway, CQRS, legacy migration, MSSQL tuning, production debugging, leadership |
| **Level 4 – Tricky / Follow-up** | Q29, Q30, Q31, Q32 | Deep cross-questioning on Clean Architecture, OIDC/PKCE, BFF security, AI-assisted coding |

---

## Project 1: PACE – Performance Assessment, Career & Excellence

**Stack:** React (TypeScript), .NET 9, SPA -> BFF -> API Gateway -> Microservice/Modular API, OIDC/PKCE SSO, Clean Architecture, CQRS/MediatR, EF Core, Google Antigravity (AI-assisted development).  
**Domain:** Enterprise Human Resource (HR) Performance Management — Goals, Ratings, Promotions, and Disputes.

---

**Q1. Introduce the PACE project, its business purpose, and your specific role in leading its development.**  
**Difficulty:** Beginner  
**Priority:** Must Know  
**Interview Answer:**  
PACE stands for Performance Assessment, Career & Excellence. It is an internal enterprise performance management platform built to digitize and standardize the entire employee appraisal lifecycle—covering goal setting, self-assessments, manager ratings, promotion nominations, and rating dispute resolution. At MPOnline, I led the full-stack development of PACE using React with TypeScript on the frontend and .NET 9 on the backend, following Clean Architecture and CQRS with MediatR. My responsibilities spanned translating HR business rules into domain workflows, designing the SPA-to-BFF-to-Gateway-to-API architecture, implementing OIDC/PKCE Single Sign-On, and mentoring `[Fill in: number]` team members through code reviews and task breakdown.  
**Detailed Explanation:**  
Interviewers ask this to gauge both business understanding and ownership. A strong answer connects technical choices to business pain points (e.g., replacing scattered spreadsheets or manual forms with an auditable, role-based appraisal workflow). Clearly separate what *you* owned vs. what the *team* handled:
- **Your Individual Contribution:** `[Fill in: e.g., core Clean Architecture setup, BFF/OIDC integration, Goals & Disputes modules, PR reviews]`
- **Team Contribution:** `[Fill in: e.g., team size of X developers; UI screens, QA testing, DevOps coordination]`  
**Practical Example:**  
During an appraisal cycle, an employee submits quarterly/annual goals, a reporting manager rates them, an HR/reviewer panel calibrates promotions, and if an employee disagrees with a final rating, they can raise a formal dispute ticket tracked with full audit history.  
**Follow-up Questions:**  
1. *How big was the PACE team and how did you divide work?*  
   **Answer:** `[Fill in: team size, e.g., 3 developers + 1 QA]`. We split work vertically by feature module (Goals, Ratings, Promotions, Disputes) so each developer owned end-to-end delivery from API to React UI.  
2. *Who were the end users of PACE?*  
   **Answer:** Internal employees, reporting managers, HR administrators, and review/promotion committees (`[Fill in: approximate user count]`).  
**Common Mistake:**  
Saying "I did everything alone" when it was a team project, or only listing technologies ("I used React and .NET") without explaining the business problem PACE solves.

---

**Q2. Explain the `SPA -> BFF -> API Gateway -> API` architecture in PACE. Why not let the React SPA call the .NET 9 API directly?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  
**Interview Answer:**  
In PACE, the React Single Page Application (SPA) never stores OAuth/OIDC access tokens in browser `localStorage` or `sessionStorage`, because that exposes tokens to Cross-Site Scripting (XSS) attacks. Instead, the SPA communicates with a Backend for Frontend (BFF) using secure, `HttpOnly`, `SameSite` cookies. The BFF handles the OIDC/PKCE token exchange, stores tokens securely server-side (or in an encrypted session), and attaches the `Authorization: Bearer <token>` header when forwarding requests through the API Gateway to downstream .NET 9 APIs. The API Gateway centralizes routing, rate limiting, and cross-cutting policies.  
**Detailed Explanation:**  
- **SPA (React + TypeScript):** Renders UI and sends same-origin/cookie-authenticated requests to the BFF.
- **BFF (.NET):** Acts as a confidential OAuth client. Keeps `access_token` and `refresh_token` out of JavaScript's reach, translates cookie sessions into Bearer tokens, and can aggregate responses if needed.
- **API Gateway (e.g., YARP / Ocelot / `[Fill in: exact gateway used]`):** Single entry point for backend APIs; handles reverse proxying, rate limiting, request correlation IDs, and centralized logging.
- **Downstream .NET 9 API:** Focuses purely on domain logic (Goals, Ratings, Promotions, Disputes) and validates JWTs (JSON Web Tokens) issued by the Identity Provider (IdP).  
**Practical Example:**  
When a manager clicks "Submit Rating" in React, the browser sends a `POST /bff/api/ratings` request with an `HttpOnly` session cookie. The BFF validates the cookie, attaches the user's JWT, forwards it to the API Gateway `/gateway/ratings`, which routes it to the PACE API.  
**Code Example:**  
```csharp
// Conceptual YARP / BFF token-forwarding transform in .NET 9
builder.Services.AddReverseProxy()
    .LoadFromConfig(builder.Configuration.GetSection("ReverseProxy"))
    .AddTransforms(transformBuilder =>
    {
        transformBuilder.AddRequestTransform(async context =>
        {
            var accessToken = await context.HttpContext.GetTokenAsync("access_token");
            if (!string.IsNullOrEmpty(accessToken))
            {
                context.ProxyRequest.Headers.Authorization =
                    new AuthenticationHeaderValue("Bearer", accessToken);
            }
        });
    });
```
**Follow-up Questions:**  
1. *Does using cookies with BFF introduce CSRF (Cross-Site Request Forgery) risk?*  
   **Answer:** Yes, which is why we enforce `SameSite=Strict` or `Lax`, `Secure`, `HttpOnly` cookies and require anti-forgery tokens (or custom headers like `X-CSRF: 1`) on state-changing requests (`POST`, `PUT`, `DELETE`).  
2. *What is the latency overhead of BFF + Gateway?*  
   **Answer:** Usually a few milliseconds per hop within the same internal network/cluster, which is a worthwhile trade-off for eliminating browser token exposure and centralizing routing.  
**Common Mistake:**  
Confusing a BFF with an API Gateway. An API Gateway is a generic reverse proxy for multiple clients/services; a BFF is tailored specifically to one frontend (the React SPA) and manages its cookie-to-token security boundary.

---

**Q3. How did you implement OIDC/PKCE-based Single Sign-On (SSO) in PACE?**  
**Difficulty:** Intermediate  
**Priority:** Must Know  
**Interview Answer:**  
PACE uses OpenID Connect (OIDC) with the Authorization Code Flow and Proof Key for Code Exchange (PKCE). When an unauthenticated user hits the app, the BFF redirects them to the centralized Identity Provider (`[Fill in: IdP name, e.g., Keycloak / Azure AD / IdentityServer / internal SSO]`) with a `code_challenge` derived from a random `code_verifier`. After the user logs in, the IdP redirects back with a short-lived authorization `code`. The BFF exchanges that `code` plus the original `code_verifier` (and client secret, since BFF is a confidential client) for an ID token, access token, and refresh token, then creates an encrypted `HttpOnly` session cookie for the React SPA.  
**Detailed Explanation:**  
- **OIDC (OpenID Connect):** An identity layer on top of OAuth 2.0 that provides authentication via an `id_token` (who the user is) alongside `access_token` (what they can access).
- **PKCE (Proof Key for Code Exchange):** Protects the authorization code interception attack by binding the authorization request (`code_challenge = SHA256(code_verifier)`) to the token exchange request (`code_verifier`). Even with a confidential BFF, OAuth 2.1 / modern security best practices recommend PKCE for all Authorization Code flows.  
**Practical Example:**  
An employee already logged into MPOnline's internal portal opens PACE. Because of SSO at the IdP, they aren't prompted for a password again—the OIDC flow silently issues tokens and loads their PACE dashboard based on their `role` and `employeeId` claims.  
**Code Example:**  
```csharp
builder.Services.AddAuthentication(options =>
{
    options.DefaultScheme = CookieAuthenticationDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = OpenIdConnectDefaults.AuthenticationScheme;
})
.AddCookie(options =>
{
    options.Cookie.HttpOnly = true;
    options.Cookie.SecurePolicy = CookieSecurePolicy.Always;
    options.Cookie.SameSite = SameSiteMode.Lax;
})
.AddOpenIdConnect(options =>
{
    options.Authority = builder.Configuration["Oidc:Authority"];
    options.ClientId = builder.Configuration["Oidc:ClientId"];
    options.ClientSecret = builder.Configuration["Oidc:ClientSecret"];
    options.ResponseType = "code";
    options.UsePkce = true;
    options.SaveTokens = true;
});
```
**Follow-up Questions:**  
1. *How do you handle access token expiration without logging the user out?*  
   **Answer:** The BFF checks token expiry before forwarding API calls and uses the `refresh_token` in the background to obtain a new `access_token` seamlessly.  
2. *How do you implement Single Logout (SLO)?*  
   **Answer:** Clearing the local BFF cookie and redirecting to the IdP's `end_session_endpoint` with the `id_token_hint`.  
**Common Mistake:**  
Using the deprecated OAuth Implicit Flow (`response_type=token`) in SPAs, which exposes tokens in the URL fragment.

---

**Q4. How did you structure Clean Architecture, CQRS/MediatR, and EF Core in PACE's .NET 9 backend?**  
**Difficulty:** Intermediate  
**Priority:** Must Know  
**Interview Answer:**  
We organized the PACE backend into four concentric layers: **Domain** (entities like `Goal`, `AppraisalRating`, `PromotionNomination`, `Dispute`, value objects, domain exceptions), **Application** (CQRS commands/queries, MediatR handlers, FluentValidation behaviors, interfaces), **Infrastructure** (EF Core `AppDbContext`, MSSQL configurations, repositories/external services), and **API** (minimal/controller endpoints, middleware, DI registration). Dependencies point strictly inward—Domain has zero external NuGet dependencies.  
**Detailed Explanation:**  
- **CQRS (Command Query Responsibility Segregation):** Separates write operations (`CreateGoalCommand`, `SubmitDisputeCommand`) from read operations (`GetEmployeeGoalsQuery`). Commands mutate state via EF Core tracked entities and enforce business invariants; Queries use `.AsNoTracking()` and `.Select()` projections into DTOs for fast reads.
- **MediatR Pipeline Behaviors:** We used `IPipelineBehavior<TRequest, TResponse>` for cross-cutting concerns like request validation (FluentValidation) and structured logging so handlers stay clean and focused on business logic.  
**Practical Example:**  
When an employee submits a rating dispute, `SubmitDisputeCommand` goes through a MediatR validation behavior (checking that the dispute window is open and reason length is valid), then the handler loads the `Appraisal` aggregate, verifies state transitions, persists via EF Core, and returns a `Result<Guid>`.  
**Code Example:**  
```csharp
public sealed record SubmitDisputeCommand(Guid AppraisalId, string Reason) : IRequest<Result<Guid>>;

public sealed class SubmitDisputeHandler(IAppDbContext db) : IRequestHandler<SubmitDisputeCommand, Result<Guid>>
{
    public async Task<Result<Guid>> Handle(SubmitDisputeCommand request, CancellationToken ct)
    {
        var appraisal = await db.Appraisals
            .FirstOrDefaultAsync(a => a.Id == request.AppraisalId, ct);

        if (appraisal is null) return Result<Guid>.Failure("Appraisal not found.");
        var dispute = appraisal.RaiseDispute(request.Reason); // Domain logic inside entity

        await db.SaveChangesAsync(ct);
        return Result<Guid>.Success(dispute.Id);
    }
}
```
**Follow-up Questions:**  
1. *Did you use separate read and write databases for CQRS?*  
   **Answer:** No, we used logical CQRS against a single MSSQL database—EF Core tracked entities for writes and `AsNoTracking()` DTO projections (or optimized SQL views/queries) for reads.  
2. *Why put business rules inside the Domain entity (`appraisal.RaiseDispute`) instead of the handler?*  
   **Answer:** To avoid an Anemic Domain Model. Encapsulating state transitions in the entity guarantees invariants (e.g., "cannot dispute an unrated appraisal") can never be bypassed.  
**Common Mistake:**  
Letting `Application` or `Domain` directly reference `Microsoft.EntityFrameworkCore.SqlServer` or putting `DbContext` queries inside controllers.

---

**Q5. How did you model the core domain workflows (Goals, Ratings, Promotions, Disputes) and handle database design & state transitions?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  
**Interview Answer:**  
The core entities in PACE follow a cycle-based relational model in MSSQL: `AppraisalCycle` -> `EmployeeGoal` -> `AppraisalRating` -> `PromotionNomination` and `RatingDispute`, backed by `AuditLog` entries. Every workflow uses an explicit state machine (e.g., `Draft -> Submitted -> ManagerReviewed -> Calibrated -> Closed`, or `DisputeRaised -> UnderReview -> Resolved`). We enforced state transitions in the domain layer and used optimistic concurrency (`rowversion` / `Timestamp`) so two reviewers cannot overwrite each other's ratings simultaneously.  
**Detailed Explanation:**  
- **Database Design:** `[Fill in: exact table names if different]` Normalized relational schema with foreign keys, composite indexes on `(CycleId, EmployeeId)` for fast dashboard lookups, and soft-delete/audit columns (`CreatedAt`, `CreatedBy`, `ModifiedAt`).
- **Concurrency:** In HR rating calibration, a manager and HR reviewer might open the same record. Using EF Core's `[Timestamp]` (`byte[] RowVersion`) throws `DbUpdateConcurrencyException` on stale writes, which our API translates to HTTP `409 Conflict`.  
**Practical Example:**  
If an employee's final rating is `3.5` and they raise a dispute, the dispute record links to `AppraisalRatingId`, freezes promotion finalization for that employee until HR resolves the dispute, and logs both the original and revised rating.  
**Follow-up Questions:**  
1. *How do you handle historical organizational changes (e.g., an employee changes managers mid-year)?*  
   **Answer:** Snapshot the `ReviewerId` on the `AppraisalCycle` assignment record rather than relying solely on the live `Employee.ManagerId` foreign key, so historical appraisals remain accurate.  
**Common Mistake:**  
Using boolean flags (`IsSubmitted`, `IsApproved`, `IsDisputed`) instead of an explicit `Status` enum, which leads to invalid combinations like `IsSubmitted = false` and `IsApproved = true`.

---

**Q6. You used AI-assisted "vibe coding" with Google Antigravity on PACE. How did you ensure code quality, security, and architectural integrity?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  
**Interview Answer:**  
I used Google Antigravity as an AI pair-programmer to accelerate boilerplate generation—such as React TypeScript interfaces, MediatR command/validator scaffolding, and unit test skeletons—while keeping full human ownership over architecture, security, and business rules. Every AI-generated block went through strict review: checking Clean Architecture dependency rules, verifying parameterized EF Core queries, ensuring no secrets or insecure defaults slipped in, and running build/test checks before committing.  
**Detailed Explanation:**  
Interviewers are skeptical of "vibe coding" if it sounds like blindly accepting AI output. Frame it as **spec-driven AI-assisted engineering**:
1. **Context & Constraints First:** Define folder structure, naming conventions, and architectural boundaries before prompting.
2. **Small, Verifiable Increments:** Generate one CQRS slice or one React component at a time.
3. **Human Verification:** Manually inspect edge cases (nullability, authorization attributes, transaction boundaries, React hook dependencies).  
**Practical Example:**  
When building the React Goals table with TypeScript, I used Antigravity to scaffold the form validation and table columns, then manually audited the API hook error handling and RBAC (Role-Based Access Control) button visibility so managers and employees only saw permitted actions.  
**Follow-up Questions:**  
1. *What bugs or bad patterns did you catch in AI-generated code?*  
   **Answer:** Common ones include missing `CancellationToken` propagation in async handlers, N+1 EF Core queries (lazy loading or missing `.Include()`/`.Select()`), and overly broad `catch (Exception)` blocks swallowing errors.  
**Common Mistake:**  
Saying "AI wrote the whole app" or not being able to explain a single line of your own architecture when probed.

---

**Q7. How did you handle testing, error handling, and deployment for PACE?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  
**Interview Answer:**  
On the backend, we implemented global exception handling using .NET's `IExceptionHandler` returning RFC 7807 `ProblemDetails` with correlation IDs, alongside FluentValidation for input errors. For testing, we wrote unit tests for Domain/Application handlers (`[Fill in: xUnit/NUnit/Moq details]`) and API integration/Swagger tests (`[Fill in: details]`). Deployment followed a structured pipeline (`[Fill in: IIS / Docker / Azure / CI-CD details]`) with environment-specific `appsettings` and EF Core migrations.  
**Detailed Explanation:**  
- **Global Error Handling:** Never leak stack traces to the React SPA in production; return `ProblemDetails` (`status`, `title`, `traceId`) while logging full details to `[Fill in: Serilog / Seq / file / ELK]`.
- **Testing:** Unit-testing MediatR handlers is straightforward because `IAppDbContext` or repositories are abstracted behind interfaces.  
**Practical Example:**  
When a `ValidationException` occurs on `CreateGoalCommand`, the global exception handler maps it to `400 Bad Request` with field-level errors that React Hook Form/UI displays directly under the input fields.  
**Follow-up Questions:**  
1. *How do you manage configuration secrets like OIDC ClientSecret across environments?*  
   **Answer:** Never commit secrets to Git; use environment variables, user secrets in local dev, and `[Fill in: Azure Key Vault / IIS encrypted config / server env vars]` in staging/production.  
**Common Mistake:**  
Returning `200 OK` with `{ success: false, message: "error" }` instead of proper HTTP status codes (`400`, `401`, `403`, `404`, `409`, `500`).

---

## Project 2: RSK – Admission Management System

**Stack:** Legacy (ASP.NET Web Forms + ADO.NET + Direct Stored Procedures) -> Modern (Angular + .NET 10 Web API + EF Core + MSSQL).  
**Domain:** State-level Counselling & Merit Automation for D.Ed, B.Ed, M.Ed, and PG Diploma admissions.

---

**Q8. What is the RSK Admission Management System, and what was your role in its modernization?**  
**Difficulty:** Beginner  
**Priority:** Must Know  
**Interview Answer:**  
RSK is a large-scale admission and counselling management system used for courses like D.Ed, B.Ed, M.Ed, and PG Diploma. It automates student registration, choice filling, document verification, merit list generation, and seat allotment across multiple counselling rounds. Originally, it was built on legacy ASP.NET Web Forms with ADO.NET calling stored procedures directly. My role was migrating core modules to a modern decoupled architecture using Angular on the frontend and .NET 10 Web API with EF Core on the backend, while preserving 100% parity with complex government counselling rules.  
**Detailed Explanation:**  
- **Legacy Pain Points:** Tight coupling between `.aspx` UI and `.aspx.cs` code-behind, heavy `ViewState` payloads slowing down page loads, difficult unit testing, and business logic buried inside massive SQL stored procedures.
- **Modern Target:** Stateless RESTful .NET 10 Web APIs, Angular SPA for responsive client-side rendering, and EF Core for maintainable data access (while selectively keeping optimized stored procedures for heavy batch merit runs).  
**Practical Example:**  
During B.Ed counselling, thousands of candidates submit college preferences before a deadline, and the system must compute category-wise, quota-wise merit ranks and allot seats deterministically.  
**Follow-up Questions:**  
1. *Did you migrate the entire system in a "big bang" rewrite or incrementally?*  
   **Answer:** Incrementally (Strangler Fig approach)—migrating module by module (`[Fill in: which modules you migrated first]`) so existing admissions weren't disrupted.  
**Common Mistake:**  
Claiming you "deleted all stored procedures" without understanding when stored procedures are actually better (e.g., bulk merit calculation).

---

**Q9. How did you approach migrating from ASP.NET Web Forms to Angular and .NET 10 Web API?**  
**Difficulty:** Intermediate  
**Priority:** Must Know  
**Interview Answer:**  
Migrating Web Forms to Angular + .NET 10 isn't a 1-to-1 code conversion because Web Forms is stateful and event-driven (`PostBack`, `ViewState`, `Session`), whereas Angular + Web API is stateless and REST-driven. First, I cataloged all `.aspx` pages, `Page_Load` initializations, and postback button handlers to extract the underlying business rules and validation logic. Next, I designed clean REST endpoints in .NET 10 returning JSON DTOs, replaced `Session`-based state with token/stateless requests, and built modular Angular components with reactive forms and route guards.  
**Detailed Explanation:**  
| Aspect | Legacy (ASP.NET Web Forms) | Modern (Angular + .NET 10 API) |
| :--- | :--- | :--- |
| **Rendering** | Server-side HTML + heavy `ViewState` | Client-side SPA consuming JSON |
| **State** | `Session`, `ViewState`, `ControlState` | Stateless JWT/auth + Angular state/signals |
| **Lifecycle** | `Page_Init`, `Page_Load`, `PostBack` | Component lifecycle + HTTP `GET/POST/PUT` |
| **Testability** | Very low (coupled to `HttpContext`) | High (isolated services, unit-testable APIs) |

**Practical Example:**  
A legacy Web Forms choice-filling page used `GridView` postbacks to reorder college preferences, reloading the whole page each click. In Angular, we made reordering instant in client memory and sent a single `PUT /api/counselling/choices` payload to .NET 10.  
**Follow-up Questions:**  
1. *How did you handle validation that used to live in Web Forms `RequiredFieldValidator` / `CustomValidator`?*  
   **Answer:** Implemented Angular Reactive Forms validators on the client for UX, and duplicated/enforced authoritative validation in .NET 10 using FluentValidation/DataAnnotations on the server.  
**Common Mistake:**  
Trying to mimic Web Forms `Session` state on the .NET 10 API instead of making APIs stateless.

---

**Q10. How did you migrate from ADO.NET with direct Stored Procedures to EF Core without breaking performance or business logic?**  
**Difficulty:** Intermediate  
**Priority:** Must Know  
**Interview Answer:**  
We took a pragmatic, hybrid migration approach. Standard CRUD operations, applicant profile updates, and dashboard queries were moved to EF Core with strongly typed entities, LINQ projections (`.AsNoTracking().Select(...)`), and Fluent API configurations. However, for compute-heavy batch operations—like generating state-wide merit lists across lakhs of records—we kept or refactored the set-based SQL stored procedures and invoked them cleanly via EF Core (`FromSqlRaw` / `ExecuteSqlRaw` or Dapper) inside explicit transactions.  
**Detailed Explanation:**  
- **Why not 100% LINQ for everything?** Pulling 1 lakh+ student records into .NET memory to rank them in C# would cause massive memory pressure and slow execution. Set-based SQL (`ROW_NUMBER() OVER (PARTITION BY Category ORDER BY Score DESC, DOB ASC)`) is far faster.
- **Why EF Core for the rest?** Compile-time type safety, change tracking, clean migrations, and much faster developer velocity than writing `SqlCommand` + `SqlDataReader` boilerplate for every form.  
**Practical Example:**  
For applicant registration, EF Core handles saving `Applicant`, `AcademicDetails`, and `DocumentUploads` in a single atomic `SaveChangesAsync()` transaction. For Round-1 Seat Allotment, EF Core calls `EXEC usp_RunSeatAllotment @RoundId` and logs the execution result.  
**Code Example:**  
```csharp
// Hybrid approach: EF Core for clean read projection, SP for heavy batch merit run
var applicantSummary = await _context.Applicants
    .AsNoTracking()
    .Where(a => a.CycleId == cycleId && a.IsVerified)
    .Select(a => new ApplicantDto(a.Id, a.RollNumber, a.TotalScore))
    .ToListAsync(ct);

// Heavy set-based allotment via parameterized SP
await _context.Database.ExecuteSqlInterpolatedAsync(
    $"EXEC dbo.usp_GenerateMeritList @RoundId = {roundId}", ct);
```
**Follow-up Questions:**  
1. *How did you prevent SQL Injection when calling stored procedures from EF Core?*  
   **Answer:** Always using `ExecuteSqlInterpolatedAsync` / `FromSqlInterpolated` (which automatically parameterizes interpolated values) or `SqlParameter`, never string concatenation with `ExecuteSqlRaw`.  
**Common Mistake:**  
Rewriting a 500-line set-based stored procedure into row-by-row C# `foreach` loops with EF Core, causing 10x–50x slower performance.

---

**Q11. Explain the Counselling & Merit Automation logic in RSK and how you modeled it in the database.**  
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  
**Interview Answer:**  
Merit automation in RSK follows deterministic tie-breaking and reservation rules. Candidates are ranked based on qualifying exam percentage/marks; if two candidates have identical scores, tie-breakers apply in order (such as older Date of Birth, higher marks in specific subjects, or application timestamp, depending on government rules). In the database, we separate master tables (`Course`, `College`, `SeatMatrix` by category/quota) from transactional tables (`Applicant`, `ChoicePreference`, `MeritRank`, `AllotmentResult`) so each counselling round is auditable and repeatable.  
**Detailed Explanation:**  
- **Choice Filling:** Stored with `(ApplicantId, RoundId, CollegeId, CourseId, PriorityOrder)`.
- **Allotment Algorithm:** Iterates in merit order; checks the candidate's preferences from `PriorityOrder = 1` upward against remaining `SeatMatrix.AvailableSeats` (matching category/horizontal quota); decrements available seats and inserts an `AllotmentResult` row.  
**Practical Example:**  
If a candidate's 1st choice (Government B.Ed College) is full for their category, the engine automatically checks their 2nd choice and allots it if seats remain, recording `AllottedPriority = 2`.  
**Follow-up Questions:**  
1. *What happens if an allotment run fails halfway?*  
   **Answer:** The entire round allotment runs inside an explicit SQL transaction (`BEGIN TRAN ... COMMIT/ROLLBACK`) so partial allotments are never persisted.  
**Common Mistake:**  
Updating `SeatMatrix` counts without proper locking/transactions, leading to over-allotment (negative seat counts).

---

**Q12. How did you handle high traffic, concurrency, and performance optimization during peak admission deadlines in RSK?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  
**Interview Answer:**  
Admission portals experience massive traffic spikes right before registration or choice-filling deadlines. To handle this, we optimized MSSQL queries by adding covering indexes on high-frequency lookup columns (like `ApplicationNumber`, `MobileNumber`, `RoundId`), eliminated N+1 queries in EF Core, used `AsNoTracking()` for read-only merit/status checks, and cached static master data (college lists, course fee structures, district masters) using `IMemoryCache` / distributed caching (`[Fill in: Redis or IMemoryCache]`) so repeated dropdown loads didn't hit the database.  
**Detailed Explanation:**  
- **Read vs Write Bottlenecks:** 80% of traffic during counselling is read-heavy (checking merit rank, college seat availability, application status). Caching master lists and projecting only required columns dramatically cuts SQL CPU.
- **Connection Pooling:** Ensured `DbContext` is registered as `Scoped` (default in DI) and `using`/async disposal is respected so SQL connections return to the pool immediately.  
**Practical Example:**  
Previously, loading the college choice-filling dropdown queried 500+ colleges with joins on every page load. Caching the college-course master list for `[Fill in: X minutes]` reduced DB hits by over 90% for that endpoint.  
**Follow-up Questions:**  
1. *How did you handle duplicate form submissions if a user double-clicked "Submit" on a slow network?*  
   **Answer:** Disabled the submit button in Angular during the in-flight HTTP request, and enforced idempotency / unique constraints in MSSQL (e.g., unique index on `(ApplicantId, CourseId, CycleId)`).  
**Common Mistake:**  
Caching user-specific mutable data (like seat allotment status) with a long TTL without invalidation, causing users to see stale status.

---

**Q13. What authentication, security, testing, and deployment practices did you follow for RSK?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Good to Know  
**Interview Answer:**  
For RSK, security is critical because it handles sensitive student PII (Personally Identifiable Information), marksheets, and caste/income certificates. We enforced role-based access control (Student, Verification Officer, College Nodal Officer, State Admin), validated uploaded files by extension, size, and MIME/magic bytes (not just filename), parameterized all queries, and served everything over HTTPS. Deployment followed `[Fill in: IIS / CI-CD / staging-to-prod checklist]`, with regression testing against legacy outputs to verify merit/allotment parity.  
**Detailed Explanation:**  
- **IDOR Prevention (Insecure Direct Object Reference):** A student calling `GET /api/applicants/105` must be checked against their authenticated `ApplicantId` claim so they cannot view another student's marksheet.
- **Parity Testing:** During Web Forms -> .NET 10 migration, we ran parallel test datasets through both the legacy stored procs and new API endpoints to confirm 100% identical merit ranks.  
**Practical Example:**  
When a student uploads a PDF marksheet, the .NET 10 API checks the file signature (`%PDF-`), enforces a max size limit (`[Fill in: e.g., 2 MB]`), renames it to a GUID, and stores it outside the web root.  
**Follow-up Questions:**  
1. *How do you secure document downloads so only authorized officers or the owning student can view them?*  
   **Answer:** Stream files through an authorized `.NET` controller endpoint after checking ownership/role, rather than exposing a public `/uploads/doc123.pdf` URL.  
**Common Mistake:**  
Relying only on client-side Angular `accept=".pdf"` for file upload security.

---

## Project 3: WCDR – Women and Child Development Recruitment

**Stack:** `[Fill in: Frontend & Backend stack, e.g., Angular/React/.NET Web API/Web Forms, MSSQL]`  
**Domain:** Government Recruitment — Anganwadi Worker/Helper registration, multi-stage document verification, and merit list workflows.

---

**Q14. Introduce the WCDR project and explain its core business workflows.**  
**Difficulty:** Beginner  
**Priority:** Must Know  
**Interview Answer:**  
WCDR (Women and Child Development Recruitment) is a government recruitment portal built for Anganwadi worker and helper hiring. It automates the end-to-end hiring pipeline: candidate registration with ward/village/district mapping, educational and reservation document upload, multi-level document verification by designated officers, and automated merit list generation with objection/grievance handling. My role was `[Fill in: your exact responsibilities, e.g., developing registration APIs, verification workflow, merit list SQL/API logic]`.  
**Detailed Explanation:**  
Unlike general corporate hiring, Anganwadi recruitment has strict **local residency (ward/gram panchayat)** and **bonus-mark rules** (e.g., BPL status, widow/destitute category, experience). Digitizing this eliminates manual bias and ensures transparent merit calculation.  
**Practical Example:**  
A candidate applies for a specific Anganwadi center in a specific Gram Panchayat. Only verified applications for that center compete in that center's localized merit list.  
**Follow-up Questions:**  
1. *What happens if an applicant's document is rejected during verification?*  
   **Answer:** The officer records a structured rejection reason; depending on the recruitment phase, the candidate either sees the rejection status or can raise an objection within the configured window.  
**Common Mistake:**  
Generating a single state-wide merit list instead of center/ward-level localized merit lists.

---

**Q15. How did you design the document verification and merit list workflow in the database and APIs?**  
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  
**Interview Answer:**  
We modeled the workflow using a clear status progression: `Draft -> Submitted -> PendingVerification -> Verified / Rejected -> MeritPublished`. Each uploaded document (`Aadhaar/ID`, `Domicile`, `Marksheet`, `CategoryCertificate`) is tracked individually in an `ApplicantDocument` table with `VerificationStatus`, `VerifiedBy`, `VerifiedAt`, and `Remarks`, so an officer can approve or reject specific documents rather than guessing. The merit list endpoint/procedure aggregates only `Verified` applications, applies weightage rules, and persists a locked snapshot of the merit list for auditability.  
**Detailed Explanation:**  
Storing a **locked snapshot** of the merit list (rather than computing it dynamically on every `GET`) is crucial in government recruitment: if a rule or master table changes later, you must still be able to prove exact scores and ranks as of the publication date.  
**Practical Example:**  
When an officer opens the verification queue, the API filters applications by the officer's assigned `DistrictId` / `BlockId` (enforced server-side from their auth claims) and uses pagination so the officer loads 20 records at a time instead of thousands.  
**Follow-up Questions:**  
1. *How did you prevent two verification officers from verifying the same application simultaneously?*  
   **Answer:** Either by assigning/locking the application to an officer (`LockedBy`, `LockedAt` with timeout) or using optimistic concurrency (`RowVersion`) on update.  
**Common Mistake:**  
Allowing officers to pass `DistrictId` in the query string without verifying it against their JWT/session claims (horizontal privilege escalation).

---

**Q16. What technical challenges or production issues did you face in WCDR, and how did you resolve them?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  
**Interview Answer:**  
`[Fill in: Choose your real WCDR issue, or adapt carefully]` A key challenge in WCDR was handling high-volume document uploads and slow verification dashboard queries as data grew. Verification dashboards initially joined multiple large tables (applicant details, location masters, document counts) without proper indexing, causing timeouts. By adding composite indexes on `(DistrictId, BlockId, Status)`, switching dashboard queries to lightweight projections, and optimizing file storage/streaming, we stabilized response times under peak load.  
**Detailed Explanation:**  
In recruitment portals, two bottlenecks almost always appear:
1. **Unindexed Status/Location Filters:** Officers filter by `District + Block + Status = Pending`. Without a composite index, SQL Server does a full table scan.
2. **Large File Payloads:** Uploading uncompressed mobile camera photos (5–10 MB each) saturates bandwidth and storage. Enforcing client/server size limits and proper streaming prevents IIS/Kestrel memory spikes.  
**Practical Example:**  
Streaming uploaded files via `IFormFile.CopyToAsync(fileStream)` instead of reading them into a `byte[]` in memory avoids Large Object Heap (LOH) fragmentation in .NET.  
**Follow-up Questions:**  
1. *How do you test recruitment merit rules before going live?*  
   **Answer:** Using synthetic edge-case test applicants (exact tie scores, missing optional docs, boundary ages, special quotas) and verifying outputs with the QA/business team.  
**Common Mistake:**  
Loading entire uploaded files into `MemoryStream` / `byte[]` in API controllers, causing OutOfMemory exceptions under concurrent uploads.

---

## Project 4: OSMS – School Management System

**Stack:** Flutter (Mobile App), REST APIs (`.NET` `[Fill in: version]`), MSSQL, Dashboards & Push/In-App Notifications.  
**Domain:** Education / School Operations.

---

**Q17. What is OSMS, and how did the Flutter mobile app integrate with your backend REST APIs?**  
**Difficulty:** Beginner  
**Priority:** Frequently Asked  
**Interview Answer:**  
OSMS (School Management System) is a mobile-first platform built with Flutter that provides students, parents, teachers, and school admins with role-based dashboards, attendance/academic tracking, and real-time notifications. My role was `[Fill in: e.g., building/maintaining the .NET REST APIs, database schema, notification endpoints, and/or Flutter integration]`. The Flutter app communicates with the backend over HTTPS using RESTful JSON APIs secured with token-based authentication.  
**Detailed Explanation:**  
Mobile clients have different constraints than web apps: slower cellular networks, smaller screens, and app-store release cycles (you can't force every user to update the app immediately). Therefore, backend REST APIs for Flutter must return **lean, paginated DTOs** (no over-fetching) and maintain **backward compatibility** (API versioning or additive JSON changes).  
**Practical Example:**  
When a parent opens the OSMS dashboard, a single `GET /api/v1/dashboard/summary` endpoint returns attendance percentage, upcoming fee/exam alerts, and unread notification count in one round-trip instead of making 5 separate API calls.  
**Follow-up Questions:**  
1. *How did you handle API versioning or breaking changes for the Flutter app?*  
   **Answer:** Using URL/header API versioning (`/api/v1/...`) and avoiding removing/renaming existing JSON properties until older app versions are deprecated.  
**Common Mistake:**  
Returning huge nested EF Core entities with 30 unused columns to a mobile app, wasting user data and slowing JSON parsing in Flutter.

---

**Q18. How were dashboards and notifications implemented in OSMS, and how did you secure the mobile APIs?**  
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  
**Interview Answer:**  
Dashboards were powered by aggregated, role-specific REST endpoints using `AsNoTracking()` SQL/EF Core queries (returning counts, attendance summaries, and recent notices). Notifications were persisted in a `Notifications` table (`UserId`, `Title`, `Body`, `IsRead`, `CreatedAt`) and delivered via `[Fill in: Firebase Cloud Messaging (FCM) push notifications / in-app polling]`. Mobile APIs were secured using JWT Bearer authentication, HTTPS/TLS, strict role/parent-child ownership checks, and rate limiting on login/OTP endpoints.  
**Detailed Explanation:**  
- **Push vs In-App:** Push notifications (e.g., FCM) wake the device using a stored `DeviceToken`, while an in-app `Notifications` table ensures users can still view missed alerts inside the app's bell icon.
- **Security:** Mobile apps cannot hide secrets (never embed API master keys in Flutter code). Every user action is authorized server-side via short-lived JWTs + refresh tokens.  
**Practical Example:**  
When a teacher marks a student absent, the backend saves the attendance record and triggers a notification event so the parent receives an alert on their Flutter app.  
**Follow-up Questions:**  
1. *How do you handle a user logging out on mobile so they stop receiving push notifications?*  
   **Answer:** The Flutter app calls `POST /api/auth/logout` with its `DeviceToken`, and the backend deletes/deactivates that token mapping for the user.  
**Common Mistake:**  
Sending push notifications directly from the client app or forgetting to deactivate stale FCM device tokens.

---

## Project 5: MPSS – Survey Mobile Application

**Stack:** Flutter (Mobile App), REST APIs (`.NET` `[Fill in: version]`), MSSQL, Dashboards & Notifications.  
**Domain:** Field Survey & Data Collection.

---

**Q19. Introduce the MPSS Survey Mobile Application and your contribution to it.**  
**Difficulty:** Beginner  
**Priority:** Frequently Asked  
**Interview Answer:**  
MPSS is a Flutter-based field survey mobile application designed for surveyors and supervisors to collect structured field data, monitor survey completion progress via dashboards, and receive task/review notifications. My contribution involved `[Fill in: e.g., designing/building the .NET REST APIs, survey submission endpoints, dashboard aggregations, notification system, or Flutter-API integration]`.  
**Detailed Explanation:**  
Field survey apps differ from standard CRUD apps because surveyors often operate in low-connectivity areas, submit dynamic/multi-section forms, and need supervisor dashboards to track target vs. completed surveys by region.  
**Practical Example:**  
A field surveyor fills out a household/site survey form with geo-coordinates and answers, submits it to the REST API, and a supervisor immediately sees updated completion counts on their dashboard.  
**Follow-up Questions:**  
1. *How did you structure dynamic or multi-question survey data in the database?*  
   **Answer:** `[Fill in: e.g., normalized Survey -> Question -> SurveyResponse/Answer tables, or JSON column for flexible schemas]`.  
**Common Mistake:**  
Creating 100+ hardcoded columns in a single table for survey questions when questions change frequently.

---

**Q20. What are the key API design, validation, and performance considerations for a mobile survey app like MPSS?**  
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  
**Interview Answer:**  
The three biggest considerations are **idempotency** (preventing duplicate survey submissions on flaky mobile networks), **server-side validation** (never trusting mobile client data alone), and **fast dashboard aggregation**. We used unique client-generated submission IDs (UUIDs) so retried requests don't create duplicate surveys, validated all required fields and value ranges on the .NET API, and used indexed summary queries for supervisor dashboards.  
**Detailed Explanation:**  
- **Flaky Networks:** If a surveyor taps "Submit", the server saves the survey, but the HTTP response drops due to weak 4G, the Flutter app may retry. Without an idempotency key (`ClientSubmissionId`), you get duplicate records.
- **Notifications:** Supervisors or surveyors receive notifications when surveys are assigned, rejected for re-verification, or reach milestones.  
**Practical Example:**  
The `SurveySubmissions` table has a unique constraint on `ClientSubmissionId`. If the Flutter app retries the exact same submission, the API detects the existing `ClientSubmissionId` and returns `200 OK` (idempotent) instead of inserting a duplicate.  
**Follow-up Questions:**  
1. *How did you handle large dashboard queries as survey submissions grew?*  
   **Answer:** Indexed `(RegionId, SurveyDate, Status)` and used `GROUP BY` projections in SQL/EF Core rather than fetching all rows to count in C#.  
**Common Mistake:**  
Relying solely on Flutter form validation without server-side validation, allowing malformed data if an API is called directly.

---

## Project 6: MPBA – MP Badminton Association

**Stack:** `[Fill in: Tech stack used, e.g., ASP.NET / .NET Web API / Angular or React / MSSQL]`  
**Domain:** Sports Association — Player/Tournament Registration, Fixtures/Events, Print & Excel Export.

---

**Q21. What is the MPBA project, and what features did you build?**  
**Difficulty:** Beginner  
**Priority:** Frequently Asked  
**Interview Answer:**  
MPBA (Madhya Pradesh Badminton Association) is a web application built to manage player registrations, tournament entries, category-wise participation (e.g., U-15, U-19, Senior Singles/Doubles), and administrative reporting. A key operational requirement was generating clean **Print-ready views** (for registration receipts/match sheets) and **Excel exports** (for tournament organizers to manage draws and offline verification). My role was `[Fill in: your exact responsibilities]`.  
**Detailed Explanation:**  
Sports associations rely heavily on accurate category/age cut-off validations and offline-ready exports (Excel/Print) for stadium/court-side coordinators who may not always have reliable internet at venues.  
**Practical Example:**  
An admin filters all confirmed U-17 Boys Singles entries for a Bhopal district tournament and clicks "Export to Excel" to download a formatted `.xlsx` sheet for seeding and court scheduling.  
**Follow-up Questions:**  
1. *How did you validate age categories (like U-15 or U-19)?*  
   **Answer:** Calculated age against the tournament's official cut-off date (not `DateTime.Today`) in server-side validation before allowing category registration.  
**Common Mistake:**  
Checking age against `DateTime.Now` instead of the tournament's fixed cut-off date.

---

**Q22. How did you implement Excel Export and Print functionality securely and efficiently in MPBA?**  
**Difficulty:** Intermediate  
**Priority:** Frequently Asked  
**Interview Answer:**  
For Excel export, we generated genuine `.xlsx` files on the backend using `[Fill in: ClosedXML / EPPlus / NPOI]` (or client-side `[Fill in: SheetJS/xlsx]` if applicable) with proper `Content-Type` (`application/vnd.openxmlformats-officedocument.spreadsheetml.sheet`) and `Content-Disposition: attachment` headers. For Print functionality, we used dedicated print-friendly CSS (`@media print` rules hiding navigation bars and buttons) or server-generated PDFs. Importantly, we sanitized exported cell values to prevent CSV/Excel Formula Injection.  
**Detailed Explanation:**  
- **Why `.xlsx` over `.csv`?** Genuine `.xlsx` preserves column widths, headers, bold formatting, and avoids leading-zero stripping (e.g., phone numbers or registration IDs like `00451`).
- **Formula Injection (CSV/Excel Injection):** If a malicious user enters `=HYPERLINK(...)` or `=CMD|...` as their name, opening the exported file in Excel could execute formulas. Prefixing values starting with `=`, `+`, `-`, `@` with a single quote (`'`) neutralizes this.  
**Practical Example:**  
```csharp
// Using ClosedXML in .NET to stream an Excel export safely
using var workbook = new XLWorkbook();
var worksheet = workbook.Worksheets.Add("Registrations");
worksheet.Cell(1, 1).Value = "RegNo";
worksheet.Cell(1, 2).Value = "PlayerName";
worksheet.Cell(1, 3).Value = "Category";

for (int i = 0; i < players.Count; i++)
{
    worksheet.Cell(i + 2, 1).Value = players[i].RegNo;
    worksheet.Cell(i + 2, 2).Value = SanitizeExcelCell(players[i].Name);
    worksheet.Cell(i + 2, 3).Value = players[i].Category;
}

using var stream = new MemoryStream();
workbook.SaveAs(stream);
return File(stream.ToArray(),
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    "MPBA_Registrations.xlsx");
```
**Follow-up Questions:**  
1. *What if the export has 50,000+ rows?*  
   **Answer:** Stream the export in batches or generate it asynchronously as a background job and notify the admin when ready, avoiding HTTP request timeouts and memory spikes.  
**Common Mistake:**  
Returning an HTML table with a `.xls` file extension—Excel shows a security warning ("file format and extension don't match") to users.

---

## Interviewer Cross-Questions to Verify Resume Claims

> [!WARNING]
> **Why This Section Matters Most:**  
> Experienced interviewers will pick specific bullet points from your resume and grill you with *"Prove it"* follow-ups. If you give vague answers, they assume you exaggerated. Below are the exact cross-questions for every claim on your resume.

---

**Q23. Resume Claim: "Applications serving 3 lakh+ users" — How do you know it's 3 lakh+ users, and what architectural decisions did you make for that scale?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  
**Interview Answer:**  
The 3 lakh+ user base comes from our state-level citizen/student-facing portals at MPOnline, particularly `[Fill in: specify which apps, e.g., RSK / WCDR]` where lakhs of applicants register, upload documents, and check merit results across Madhya Pradesh. At that scale, you cannot rely on default EF Core queries or unindexed tables. We ensured stateless APIs (no in-memory `Session` pinning), added targeted MSSQL indexes on lookup/filter columns, used server-side pagination (never returning all rows), cached static master data, and used connection pooling properly.  
**Detailed Explanation:**  
Interviewers check two things here:
1. **3 lakh total registered users vs. 3 lakh concurrent users:** Be honest! Clarify total registered users vs. peak concurrent users (`[Fill in: e.g., X thousand concurrent users during merit publication or deadline hours]`). Being accurate builds massive credibility.
2. **Database & API discipline:** Server-side pagination (`OFFSET/FETCH` or keyset pagination), `AsNoTracking()`, and avoiding `SELECT *`.  
**Follow-up Questions:**  
1. *What happens if 5,000 users hit the Merit Result page in the same minute?*  
   **Answer:** Merit results are pre-computed and read-only, so we serve them via indexed queries (or cached responses) without running heavy joins on every request.  
**Common Mistake:**  
Confusing "total registered users" with "concurrent requests per second" when asked about load testing.

---

**Q24. Resume Claim: "20% improvement in page load performance through MSSQL tuning" — Walk me through the exact steps you took to measure and achieve that 20%.**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  
**Interview Answer:**  
We noticed specific high-traffic pages—such as `[Fill in: exact page/module, e.g., RSK/WCDR dashboard or search page]`—were taking `[Fill in: e.g., ~2.5s]` to load. Using SQL Server Profiler / Extended Events and SSMS Actual Execution Plans (`SET STATISTICS IO, TIME ON`), I identified table scans, key lookups, and non-SARGable `WHERE` clauses (like wrapping indexed columns in `UPPER()` or `CONVERT()`). By adding covering composite indexes (`INCLUDE` columns), rewriting queries to be SARGable, and projecting only needed columns instead of `SELECT *`, we reduced average page/API response time by ~20% (from `[Fill in: before ms]` to `[Fill in: after ms]`), verified via browser DevTools Network tab and API logs.  
**Detailed Explanation:**  
To sound authentic, always mention **how you measured before and after**:
- **Tools:** SSMS Actual Execution Plan, `SET STATISTICS IO ON` (logical reads), `DMVs` (`sys.dm_exec_query_stats`), browser DevTools / Postman.
- **Concrete Fixes:**
  1. Eliminating `Table Scan` / `Clustered Index Scan` -> `Index Seek`.
  2. Fixing non-SARGable predicates (`WHERE YEAR(CreatedDate) = 2025` -> `WHERE CreatedDate >= '2025-01-01' AND CreatedDate < '2026-01-01'`).
  3. Adding `INCLUDE (ColA, ColB)` to avoid expensive Key Lookups.  
**Code Example:**  
```sql
-- Before: Non-SARGable + SELECT * causing Clustered Index Scan
SELECT * FROM dbo.Applications WHERE YEAR(AppliedDate) = 2025 AND DistrictId = 12;

-- After: SARGable range + specific columns + covering index
CREATE NONCLUSTERED INDEX IX_Applications_District_Date
ON dbo.Applications (DistrictId, AppliedDate)
INCLUDE (ApplicantName, Status);

SELECT Id, ApplicantName, Status
FROM dbo.Applications
WHERE DistrictId = 12
  AND AppliedDate >= '2025-01-01' AND AppliedDate < '2026-01-01';
```
**Follow-up Questions:**  
1. *Why not just add indexes to every column?*  
   **Answer:** Every index slows down `INSERT`/`UPDATE`/`DELETE` operations and consumes disk/buffer pool memory, so we only index high-read query patterns.  
**Common Mistake:**  
Saying "I improved performance by 20%" without being able to name the tool (`Execution Plan` / `STATISTICS IO`) or the exact query bottleneck you fixed.

---

**Q25. Resume Claim: "Resolution of 100+ production issues with < 2 hours average turnaround" — Give me a real example of a critical production issue and how you debugged it under pressure.**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  
**Interview Answer:**  
Working on live government and enterprise portals means issues like failed payments/submissions, timeout spikes, or data mismatches need immediate triage. My <2-hour turnaround comes from a structured debugging playbook: first, reproduce or isolate the exact failing request using correlation IDs and application/IIS logs; second, check recent deployments or SQL locks/blocking (`sp_who2` / `sys.dm_exec_requests`); third, apply a safe, minimal fix or rollback, verify in staging, and deploy. `[Fill in: Add one real production bug you fixed—what broke, root cause, and fix]`.  
**Detailed Explanation:**  
Prepare **two real production stories** in STAR format (Situation, Task, Action, Result):
1. **A Backend/SQL Issue:** e.g., deadlock, SQL timeout, null reference on edge-case data, or stored proc parameter mismatch.
2. **A Frontend/Auth Issue:** e.g., CORS/cookie issue, token expiry loop, or UI state bug on specific browser/data.  
**Follow-up Questions:**  
1. *How do you prevent the same production issue from happening again?*  
   **Answer:** Add a regression unit/integration test, improve validation or logging around that edge case, and document it in our team runbook.  
**Common Mistake:**  
Debugging directly in production by editing database rows manually without root-cause analysis or audit trails.

---

**Q26. Resume Claim: "Leading the development of PACE" — What does "leading" mean with 2 years of experience? Were you a tech lead or a module lead?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  
**Interview Answer:**  
I want to be completely transparent: with 2+ years of experience, I wasn't an enterprise architect managing 20 people—I was the primary full-stack developer driving PACE's technical implementation from scratch. That meant setting up the Clean Architecture and CQRS solution structure, designing the SPA-BFF-Gateway-API integration with OIDC/PKCE, breaking down features into tasks for `[Fill in: team size, e.g., 2–3 developers]`, reviewing pull requests, and coordinating directly with HR stakeholders to clarify appraisal rules.  
**Detailed Explanation:**  
Senior interviewers respect honesty and hate title inflation. Framing "leading" as **end-to-end technical ownership + mentoring junior/peer developers + stakeholder alignment** is 100% believable and impressive for a 2–3 year developer.  
**Follow-up Questions:**  
1. *How did you handle a technical disagreement with a teammate during PACE?*  
   **Answer:** `[Fill in: e.g., We compared pros/cons using a quick prototype or team guidelines—for instance, keeping business logic in Domain vs. Services—and agreed on the more maintainable approach]`.  
**Common Mistake:**  
Over-claiming ("I managed a 10-person team") and getting caught when asked about sprint planning or appraisal management.

---

**Q27. Resume Claim: "Web Forms to Angular and .NET 10 migration" — What was the hardest part of migrating Web Forms, and why .NET 10?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  
**Interview Answer:**  
The hardest part wasn't writing Angular or .NET 10 syntax—it was untangling hidden state and business logic tightly coupled to Web Forms `Page_Load`, `IsPostBack`, `ViewState`, and `Session` objects. Often, a single button click handler did UI manipulation, session mutation, and direct SQL calls all in one method. We chose .NET 10 (the latest LTS release) for long-term support, high performance (Kestrel, Minimal/Controller APIs, improved EF Core), and modern C# features, paired with Angular for a structured, component-based SPA.  
**Detailed Explanation:**  
- **Why .NET 10?** LTS (Long-Term Support) stability for government/enterprise apps, massive throughput improvements over legacy .NET Framework 4.x, cross-platform hosting, and native OpenAPI/performance enhancements.
- **Angular Advantage:** Built-in TypeScript, Reactive Forms, Router, and HttpClient make large form-heavy admission portals much easier to maintain than scattered `.aspx` pages.  
**Follow-up Questions:**  
1. *How did you handle `Session` variables during the migration?*  
   **Answer:** Replaced server-side `Session` with stateless JWT claims for user identity/roles, and moved multi-step form state to Angular services/draft APIs persisted in the database.  
**Common Mistake:**  
Thinking `.NET 10` is just a minor patch over `.NET Framework 4.8` rather than understanding the complete architectural shift to `.NET` (Core) cross-platform, middleware-based pipelines.

---

**Q28. Resume Claim: "ADO.NET to EF Core migration" — Doesn't EF Core generate slow SQL compared to ADO.NET? How did you avoid performance regression?**  
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  
**Interview Answer:**  
EF Core is only slow when misused—like loading entire entities for read-only lists, triggering N+1 queries, or forgetting `.AsNoTracking()`. In our migration, we avoided regression by using `.Select()` projections so EF Core only fetches required columns, using `AsNoTracking()` on all read queries, using `SplitQuery` where needed to avoid Cartesian explosions on multiple `.Include()`s, and retaining stored procedures via `ExecuteSqlInterpolatedAsync` / `FromSqlInterpolated` for heavy set-based batch jobs like merit generation.  
**Detailed Explanation:**  
Compare the two honestly:
- **ADO.NET:** Zero ORM overhead, full SQL control, but verbose boilerplate (`SqlConnection`, `SqlCommand`, manual `SqlDataReader` mapping) and error-prone string-based column names.
- **EF Core 9/10:** Compiled queries, batching of `INSERT`/`UPDATE` statements, type-safe LINQ, and automated migrations—with near-ADO.NET speed when projected properly.  
**Follow-up Questions:**  
1. *What is a Cartesian explosion in EF Core, and how do you fix it?*  
   **Answer:** When `.Include()` is used on two or more collection navigations in a single query, SQL `JOIN` multiplies rows (`M × N`). Fixing it with `.AsSplitQuery()` or projecting separate queries eliminates duplicate data transfer.  
**Common Mistake:**  
Saying "EF Core is always faster than ADO.NET" (false) or "EF Core can't run raw SQL" (false).

---

**Q29. Resume Claim: "Clean Architecture and CQRS implementation" — Isn't Clean Architecture + CQRS overkill for a 2-year developer's project? Why use it in PACE?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  
**Interview Answer:**  
It *would* be overkill for a simple 3-table CRUD app, and I wouldn't force it there. However, PACE has complex, evolving HR domain rules—goals, multi-level ratings, calibration, promotions, and disputes—where multiple developers work in parallel. Clean Architecture isolated our domain rules from UI and database changes, and CQRS with MediatR gave every feature a predictable, self-contained slice (`Command` + `Validator` + `Handler`), making code reviews, unit testing, and onboarding teammates much easier.  
**Detailed Explanation:**  
This is a classic senior-level trap question. Interviewers want to see **pragmatism**, not buzzword worship. Acknowledge the trade-off (more files/boilerplate upfront) and justify why PACE's domain complexity earned it.  
**Follow-up Questions:**  
1. *If you use MediatR `IRequest`, aren't you coupling your Application layer to a third-party library?*  
   **Answer:** Yes, mildly, though MediatR is lightweight and stays inside the Application layer (never in Domain). Alternatively, in .NET 9/10, simple custom handler interfaces (`ICommandHandler<T>`) can achieve the same decoupling without MediatR if desired.  
**Common Mistake:**  
Adding a generic `IRepository<T>` + `UnitOfWork` wrapper on top of EF Core `DbContext` (which is *already* a Repository + Unit of Work), creating unnecessary abstraction layers.

---

**Q30. Resume Claim: "OIDC/PKCE-based SSO implementation" — Walk me through every HTTP redirect and token in OIDC/PKCE. Why use PKCE if you already have a BFF with a ClientSecret?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  
**Interview Answer:**  
Here is the exact sequence:
1. Browser hits BFF -> BFF generates `code_verifier` (random string), hashes it to `code_challenge` (`SHA256`), and returns `302 Redirect` to the IdP's `/authorize` endpoint with `client_id`, `redirect_uri`, `response_type=code`, `scope=openid profile`, `code_challenge`, `code_challenge_method=S256`, and `state`/`nonce`.
2. User authenticates at IdP -> IdP redirects browser back to BFF's `/signin-oidc` with `code` and `state`.
3. BFF sends a server-to-server `POST /token` to the IdP with `code`, `client_id`, `client_secret`, and `code_verifier`.
4. IdP verifies `SHA256(code_verifier) == code_challenge` and `client_secret`, then returns `id_token`, `access_token`, and `refresh_token`.
5. BFF validates `id_token` signature and `nonce`, creates an encrypted `HttpOnly` cookie, and redirects to the React SPA.

We still use PKCE alongside `client_secret` because OAuth 2.1 recommends PKCE for **all** clients (even confidential ones) as defense-in-depth against authorization code injection/interception attacks.  
**Detailed Explanation:**  
Mentioning `state` (CSRF protection on the redirect) and `nonce` (replay protection on the `id_token`) shows deep, genuine OIDC mastery rather than surface-level library usage.  
**Follow-up Questions:**  
1. *What is the difference between `id_token` and `access_token`?*  
   **Answer:** `id_token` is a JWT meant for the **client/BFF** to prove the user authenticated (contains user identity claims). `access_token` is meant for the **API** to authorize resource access.  
**Common Mistake:**  
Sending the `id_token` as a `Bearer` token to backend APIs instead of the `access_token`.

---

**Q31. Resume Claim: "SPA, BFF, API Gateway and API architecture" — How does the API know who the user is if the React SPA only has a cookie?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  
**Interview Answer:**  
The React SPA only sends the `HttpOnly` session cookie to the **BFF**. The BFF decrypts/looks up the server-side session, retrieves the user's OAuth `access_token` (JWT), and attaches it as `Authorization: Bearer <access_token>` on the outgoing request to the **API Gateway**, which forwards it to the **.NET 9 API**. The .NET 9 API uses `AddJwtBearer()` middleware to validate the JWT signature (against the IdP's JWKS public keys), issuer, audience, and expiry, and populates `HttpContext.User` claims.  
**Detailed Explanation:**  
This tests whether you truly built the flow or just drew boxes on a diagram. Remember the golden rule:
- **Browser <-> BFF:** Cookie authentication.
- **BFF <-> Gateway <-> Downstream API:** JWT Bearer authentication.  
**Follow-up Questions:**  
1. *Does the downstream .NET 9 API need to call the IdP on every single request to validate the JWT?*  
   **Answer:** No. The API fetches and caches the IdP's public signing keys (JWKS endpoint) and validates the JWT signature locally in memory.  
**Common Mistake:**  
Saying the React SPA reads the JWT from the cookie in JavaScript (which is impossible if the cookie is `HttpOnly`, and defeats the purpose of BFF!).

---

**Q32. Resume Claim: "AI-assisted application development (Google Antigravity)" — If AI wrote the code, how do I know you actually understand .NET, React, and SQL?**  
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  
**Interview Answer:**  
AI is a force multiplier for typing speed, not a replacement for engineering judgment. I use Google Antigravity to scaffold repetitive code—like DTOs, MediatR boilerplate, or React form markup—but **I** define the Clean Architecture boundaries, **I** design the database schema and indexes, **I** debug production issues with execution plans and logs, and **I** review every line of generated code for security flaws, N+1 queries, and edge cases. You can test me right now by asking me to trace any request through PACE or write a LINQ/SQL query on a whiteboard without AI.  
**Detailed Explanation:**  
Confident, direct, and grounded. Inviting the interviewer to test your fundamentals immediately disarms any skepticism about AI-assisted coding.  
**Follow-up Questions:**  
1. *Would you ever paste production database credentials or proprietary PII into an AI prompt?*  
   **Answer:** Never. I only share sanitized schemas, interfaces, or abstract logic—never secrets, connection strings, or citizen/employee PII.  
**Common Mistake:**  
Getting defensive or pretending you didn't use AI when it's literally on your resume, or claiming AI "never makes mistakes."

---

## Comparison Tables (Quick Reference)

### Legacy vs. Modern Stack (RSK & MPOnline Context)

| Dimension | Legacy (.NET Framework / Web Forms / ADO.NET) | Modern (.NET 9–10 / Angular or React / EF Core) |
| :--- | :--- | :--- |
| **UI & Rendering** | Server-rendered `.aspx` + heavy `ViewState` | Client-side SPA (React/Angular) + JSON APIs |
| **State Management** | Server `Session` + `PostBack` lifecycle | Stateless JWTs / BFF Cookies + Client State/Signals |
| **Data Access** | Manual `SqlConnection`, `SqlCommand`, `DataReader` | EF Core LINQ (`AsNoTracking`, Projections) + SPs for batch |
| **Architecture** | Code-behind coupled to UI & SQL | Clean Architecture + CQRS/MediatR |
| **Hosting** | Windows / IIS only | Cross-platform Kestrel, Docker, Linux/Windows IIS |

### All 6 Projects at a Glance

| Project | Domain | Stack Highlights | Key Interview Angle |
| :--- | :--- | :--- | :--- |
| **PACE** | HR Appraisal (Goals, Ratings, Promotions, Disputes) | React/TS, .NET 9, SPA->BFF->Gateway->API, OIDC/PKCE, Clean Arch, CQRS, EF Core, Antigravity | Leading end-to-end, BFF security, Clean Arch, AI-assisted dev |
| **RSK** | Admissions (D.Ed, B.Ed, M.Ed, PG Diploma) | Web Forms/ADO.NET -> Angular + .NET 10 + EF Core + MSSQL | Legacy modernization, hybrid EF Core + SP merit automation, scale |
| **WCDR** | Anganwadi Recruitment | Web/API + MSSQL | Multi-stage doc verification, localized merit lists, IDOR security |
| **OSMS** | School Management | Flutter + REST APIs + MSSQL | Mobile-friendly lean DTOs, dashboards, FCM/in-app notifications |
| **MPSS** | Field Survey App | Flutter + REST APIs + MSSQL | Idempotent submissions on flaky networks, supervisor dashboards |
| **MPBA** | Badminton Association | Web/API + MSSQL + Print/Excel | Category/age cut-off rules, `.xlsx` generation, formula injection defense |

---

## Quick Revision Cheat Sheet (Read 15 Minutes Before Interview)

1. **Before Anything Else:** Fill in all `[Fill in: ...]` placeholders with your exact team sizes, module names, and before/after metrics. Never guess numbers live.
2. **PACE Architecture Mantra:** `React SPA (HttpOnly Cookie)` -> `BFF (Token Exchange + Forwarding)` -> `API Gateway (Routing/Rate Limit)` -> `.NET 9 API (JWT Bearer + Clean Arch + CQRS/MediatR + EF Core)`.
3. **OIDC/PKCE 3-Line Summary:** Authorization Code Flow + `code_verifier`/`code_challenge` (SHA-256) + `state` (CSRF) + `nonce` (replay). BFF keeps tokens out of browser `localStorage`.
4. **RSK Migration Mantra:** Incremental (Strangler Fig) migration. Stateless REST APIs replace Web Forms `Session`/`ViewState`. Hybrid data access: EF Core (`AsNoTracking` + `.Select()`) for CRUD/reads, set-based Stored Procedures for heavy merit runs.
5. **MSSQL Tuning Mantra (20% Claim):** Measure with SSMS Execution Plans + `SET STATISTICS IO ON`. Fix Table Scans & Key Lookups with covering composite indexes (`INCLUDE`), make `WHERE` clauses SARGable, and drop `SELECT *`.
6. **Production Debugging Mantra (100+ Issues / <2h):** Correlation ID + logs -> isolate SQL locks/blocking (`sys.dm_exec_requests`) or recent deploy -> minimal verified fix/rollback -> regression test.
7. **Mobile (OSMS/MPSS) & Exports (MPBA):** Lean paginated DTOs, idempotency keys (`ClientSubmissionId`), FCM device token cleanup on logout, and Excel formula injection sanitization (`=`, `+`, `-`, `@`).
8. **AI-Assisted Coding (Antigravity):** AI scaffolds boilerplate; **you** own architecture, security, SQL tuning, and line-by-line review.
