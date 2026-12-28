# 19. Cross-Cutting Scenario-Based Interview Questions (.NET Full-Stack — 2–3 YOE)

> **Target Audience:** .NET Full-Stack Developers (2–3 Years Experience)  
> **Tech Stack Baseline:** .NET 9 / .NET 10 (C# 13/14), Entity Framework Core (EF Core) 9/10, MS SQL Server, Angular (Standalone / Signals), React 18/19 (Hooks, Redux Toolkit, TanStack Query), Flutter, and legacy contrast (.NET Framework 4.x, ASP.NET Web Forms, ADO.NET).  
> **Purpose:** Real-world, cross-cutting production scenarios spanning backend, database, caching, security, frontend, mobile offline sync, and legacy migration.

---

## Table of Contents

- [Level 1 – Beginner (Foundational Troubleshooting & Debugging Scenarios)](#level-1--beginner-foundational-troubleshooting--debugging-scenarios)
- [Level 2 – Intermediate (Performance, Concurrency, Security & Resource Management)](#level-2--intermediate-performance-concurrency-security--resource-management)
- [Level 3 – Experienced (2–3 Years) (Architecture, Scale, Migrations & Distributed Reliability)](#level-3--experienced-23-years-architecture-scale-migrations--distributed-reliability)
- [Level 4 – Tricky and Follow-up Questions (Edge Cases & Interviewer Traps)](#level-4--tricky-and-follow-up-questions-edge-cases--interviewer-traps)
- [Comparison Tables](#comparison-tables)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner (Foundational Troubleshooting & Debugging Scenarios)

### Q1. Your ASP.NET Core API returns a `500 Internal Server Error` with a full C# stack trace and SQL connection details in production, and QA flags missing security headers. How do you fix this?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
"In production, stack trace leakage happens when `UseDeveloperExceptionPage()` is left enabled outside Development or `ASPNETCORE_ENVIRONMENT` isn't set to `Production`. I fix this by registering a global exception handler via `IExceptionHandler` and `UseExceptionHandler()`, returning RFC 9457 `ProblemDetails` with a `traceId` instead of raw exceptions. For missing security headers—like `X-Content-Type-Options`, `X-Frame-Options`, `Strict-Transport-Security` (HSTS), and `Content-Security-Policy` (CSP)—I add `UseHsts()` and a lightweight custom security-headers middleware early in the request pipeline."

**Detailed Explanation:**  
- **Stack Trace Leakage:** Exposing internal file paths, library versions, or SQL error messages gives attackers a blueprint for SQL Injection (SQLi) or dependency exploits. In .NET 8/9/10, `IExceptionHandler` provides a clean, centralized way to log the full exception internally (with Serilog/OpenTelemetry) while returning a sanitized `ProblemDetails` JSON response to the client.
- **Security Headers:** Browsers rely on HTTP response headers to enforce security boundaries:
  - `X-Content-Type-Options: nosniff` prevents MIME-type sniffing.
  - `X-Frame-Options: DENY` (or CSP `frame-ancestors 'none'`) prevents Clickjacking.
  - `Strict-Transport-Security` (HSTS) forces HTTPS.
  - `Content-Security-Policy` (CSP) restricts which scripts/styles/origins can execute, mitigating Cross-Site Scripting (XSS).
- **Legacy Contrast:** In legacy ASP.NET Web Forms / MVC 5 (`.NET Framework`), this was configured via `<customErrors mode="On" />` and `<httpProtocol><customHeaders>` inside `Web.config`. In modern ASP.NET Core, it is code-first in `Program.cs`.

**Practical Example:**  
During a pre-deployment VAPT (Vulnerability Assessment and Penetration Testing) check on a portal API, a malformed query parameter triggered an unhandled `FormatException` that exposed the internal `SqlException` and server path. Adding `GlobalExceptionHandler` + security headers middleware resolved both findings immediately.

**Code Example:**
```csharp
// 1. Global Exception Handler (.NET 8/9/10)
public sealed class GlobalExceptionHandler(ILogger<GlobalExceptionHandler> logger) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(
        HttpContext context, Exception exception, CancellationToken ct)
    {
        logger.LogError(exception, "Unhandled error. TraceId: {TraceId}", context.TraceIdentifier);

        var problem = new ProblemDetails
        {
            Status = StatusCodes.Status500InternalServerError,
            Title = "An unexpected error occurred.",
            Extensions = { ["traceId"] = context.TraceIdentifier }
        };

        context.Response.StatusCode = problem.Status.Value;
        await context.Response.WriteAsJsonAsync(problem, ct);
        return true;
    }
}

// 2. Program.cs registration
builder.Services.AddExceptionHandler<GlobalExceptionHandler>();
builder.Services.AddProblemDetails();

var app = builder.Build();
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler(); // Never expose DeveloperExceptionPage in Prod
    app.UseHsts();
}

app.Use(async (ctx, next) =>
{
    ctx.Response.Headers["X-Content-Type-Options"] = "nosniff";
    ctx.Response.Headers["X-Frame-Options"] = "DENY";
    ctx.Response.Headers["Referrer-Policy"] = "strict-origin-when-cross-origin";
    ctx.Response.Headers["Content-Security-Policy"] = "default-src 'self'; frame-ancestors 'none';";
    await next();
});
```

**Follow-up Questions:**  
1. *Why include `traceId` in `ProblemDetails`?*  
   So support/QA can share the `traceId` from the UI error toast, allowing developers to correlate and find the exact stack trace in centralized logs (Serilog/Seq/App Insights) without exposing sensitive details to the user.
2. *Does `UseHsts()` work on `localhost`?*  
   By default, ASP.NET Core skips `Strict-Transport-Security` on `localhost` / loopback addresses so local development isn't locked into HTTPS.
3. *What happens if `UseExceptionHandler()` is placed after `MapControllers()`?*  
   Exceptions thrown in controllers won't be caught by it; exception-handling middleware must be registered near the very top of the pipeline.

**Common Mistake:**  
Returning `ex.Message` or `ex.InnerException?.Message` in production JSON responses—even without a stack trace, SQL constraint names or table names in `ex.Message` leak database schema details.

---

### Q2. A React or Angular dashboard feels sluggish when typing in a search box over a 500-row table, and every keystroke fires an API call. How do you fix this?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
"Firing an API call on every keystroke floods the backend and causes out-of-order responses, while re-filtering/re-rendering 500 rows synchronously blocks the main UI thread. I fix this by debouncing the search input (300–400 ms), cancelling in-flight requests using `AbortSignal` (in TanStack Query / `fetch`) or `switchMap` (in Angular RxJS), and memoizing derived/filtered data (`useMemo` in React or `computed()` signals in Angular) while moving heavy pagination/filtering to the server."

**Detailed Explanation:**  
- **Debouncing:** Waits until the user stops typing for e.g. 350 ms before updating the query key or triggering the HTTP request.
- **Race Condition Prevention:** Even with debouncing, if request A (`"ram"`) takes 800 ms and request B (`"ramesh"`) takes 150 ms, request A can overwrite request B's UI state. Using `AbortController` (`signal` in TanStack Query) or RxJS `switchMap` automatically cancels stale requests.
- **Rendering Cost:** Passing a new filtered array reference on every keystroke causes all 500 row components to re-render. Server-side pagination (e.g., 25 rows/page) + memoization keeps the DOM light.

**Practical Example:**  
In an internal admin portal (e.g., employee or applicant search), typing `"Sharma"` fired 6 sequential API calls, freezing the input box on lower-end office laptops. Adding a 350 ms debounce + TanStack Query `placeholderData: keepPreviousData` made typing instantaneous and kept the previous table visible while loading.

**Code Example:**
```tsx
// React 18/19 + TanStack Query v5
function ApplicantSearch() {
  const [input, setInput] = useState('');
  const debouncedTerm = useDebouncedValue(input, 350);

  const { data, isFetching } = useQuery({
    queryKey: ['applicants', debouncedTerm],
    queryFn: ({ signal }) => fetchApplicants(debouncedTerm, signal), // auto-cancels stale calls
    placeholderData: (prev) => prev, // keeps old rows visible, avoids layout flicker
    staleTime: 30_000,
  });

  return <input value={input} onChange={(e) => setInput(e.target.value)} />;
}
```
```typescript
// Angular (RxJS + Signals)
searchControl.valueChanges.pipe(
  debounceTime(350),
  distinctUntilChanged(),
  switchMap(term => this.api.searchApplicants(term)), // cancels previous HTTP Observable
  takeUntilDestroyed()
).subscribe(rows => this.applicants.set(rows));
```

**Follow-up Questions:**  
1. *What is the difference between Debounce and Throttle?*  
   Debounce waits for a pause in events (ideal for search inputs); Throttle executes at most once every N milliseconds (ideal for scroll/resize events).
2. *Why use `distinctUntilChanged()`?*  
   If a user types `"a"`, types `"b"`, and immediately presses backspace back to `"a"` within the debounce window, it avoids firing a duplicate request for `"a"`.

**Common Mistake:**  
Using `setTimeout` inside `onChange` without clearing the previous timer (`clearTimeout`), which doesn't actually debounce—it just delays every single keystroke by 350 ms!

---

### Q3. An EF Core `GET` endpoint is unexpectedly slow and consumes high memory when returning 5,000 read-only records. What is the root cause and fix?

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
"By default, EF Core tracks every entity returned by a query in its `ChangeTracker` so it can detect updates later. For 5,000 read-only records, EF Core allocates snapshot copies of every entity and fixes up navigation properties, wasting CPU and memory. I fix this by adding `.AsNoTracking()`, projecting only the needed columns into a DTO (Data Transfer Object) with `.Select()`, and enforcing server-side pagination (`Skip`/`Take` or keyset pagination) instead of returning 5,000 rows at once."

**Detailed Explanation:**  
- **Change Tracking Overhead:** When `DbContext` materializes tracked entities, it stores original property values in a snapshot dictionary for `DetectChanges()`. For read-only `GET` endpoints, `SaveChanges()` is never called, so tracking is pure overhead.
- **Over-fetching (`SELECT *`):** Fetching full entities pulls large unused columns (like `NVARCHAR(MAX)` remarks or audit columns). Using `.Select(x => new SummaryDto(...))` translates directly to `SELECT Id, Name ...` in SQL Server and automatically bypasses change tracking even without `.AsNoTracking()` (when no entity types are projected).
- **Legacy Contrast:** In ADO.NET (`SqlDataReader`), there was no change tracker, which is why legacy developers often thought EF was "always slow." With `AsNoTracking()` + DTO projection, EF Core 9/10 performance is nearly identical to Dapper/ADO.NET.

**Practical Example:**  
A reporting dropdown endpoint in a portal loaded full `Department` and `District` entities (`ToListAsync()`), pulling 18 columns per row. Switching to `.AsNoTracking().Select(...)` and adding pagination cut response payload size by 80% and memory allocation by ~70%.

**Code Example:**
```csharp
[HttpGet]
public async Task<ActionResult<PagedResult<ApplicationDto>>> GetApplications(
    int page = 1, int pageSize = 25, CancellationToken ct = default)
{
    pageSize = Math.Clamp(pageSize, 1, 100); // Guard against ?pageSize=100000

    var query = _db.Applications
        .AsNoTracking()
        .Where(a => a.IsActive);

    var total = await query.CountAsync(ct);
    var items = await query
        .OrderByDescending(a => a.CreatedAt)
        .Skip((page - 1) * pageSize)
        .Take(pageSize)
        .Select(a => new ApplicationDto(a.Id, a.ApplicantName, a.Status))
        .ToListAsync(ct);

    return Ok(new PagedResult<ApplicationDto>(items, total, page, pageSize));
}
```

**Follow-up Questions:**  
1. *When should you use `AsNoTrackingWithIdentityResolution()` instead of `AsNoTracking()`?*  
   When projecting entities with shared parent references (e.g., 1,000 orders sharing 5 customers) and you want EF Core to reuse the same in-memory `Customer` instance without tracking changes.
2. *Why is `Skip/Take` slow on deep pages (e.g., page 5,000)?*  
   SQL Server still scans and discards `(page - 1) * pageSize` rows. Keyset (cursor) pagination (`WHERE Id < @lastId ORDER BY Id DESC`) stays $O(\log N)$ with an index.

**Common Mistake:**  
Applying `.ToListAsync()` *before* `.Select()` or `.Skip().Take()`, which pulls all 5,000+ rows from SQL Server into .NET memory and performs filtering/paging in C# instead of SQL.

---

## Level 2 – Intermediate (Performance, Concurrency, Security & Resource Management)

### Q4. Your EF Core query loads an `Exam` with its `Subjects` and `ExamCenters`, and suddenly SQL Server CPU spikes and the API takes 8 seconds. How do you diagnose and fix N+1 queries and Cartesian Explosion?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
"This is usually either an **N+1 query problem**—looping over parent records and triggering a separate SQL query per child (e.g., lazy loading)—or **Cartesian Explosion**, where multiple `.Include()` calls on collection navigations generate a massive `LEFT JOIN` that multiplies rows (`1 × 20 × 50 = 1,000` duplicate parent columns per row). I diagnose it by inspecting EF Core SQL logs or SQL Profiler, and fix it either by projecting only required fields into a DTO with `.Select()`, or by using `.AsSplitQuery()` when full entity graphs are genuinely needed."

**Detailed Explanation:**  
- **N+1 Problem:** Occurs when you load 100 `Exams` (1 query) and then inside a `foreach`, access `exam.Subjects` with lazy loading enabled (100 extra queries).
- **Cartesian Explosion:** In a single SQL query (`AsSingleQuery()`, the default), joining `Exams` -> `Subjects` (10) and `Exams` -> `Centers` (20) produces `10 × 20 = 200` rows *per exam*, duplicating all `Exam` columns 200 times over the network.
- **`.AsSplitQuery()`:** Tells EF Core to execute 3 clean, small SQL queries (`SELECT * FROM Exams`, `SELECT * FROM Subjects WHERE ExamId IN (...)`, `SELECT * FROM Centers WHERE ExamId IN (...)`) and stitch them in memory.
- **Caveat:** Split queries execute multiple round-trips and are not atomically consistent across queries unless wrapped in a `REPEATABLE READ` or `SNAPSHOT` transaction.

**Practical Example:**  
In a counseling/examination portal, loading 500 `Application` records with `.Include(a => a.Documents).Include(a => a.Choices)` caused SQL Server to return 45,000 rows over the wire. Switching the read endpoint to a `.Select()` DTO projection (or `.AsSplitQuery()` where entities were required) dropped query time from 6.5 s to 90 ms.

**Code Example:**
```csharp
// BAD: Cartesian Explosion (multiplies Documents * Choices per Application)
var slowData = await _db.Applications
    .Include(a => a.Documents)
    .Include(a => a.Choices)
    .ToListAsync(ct);

// GOOD Option 1: Split Query (separate clean SQL queries, no row multiplication)
var splitData = await _db.Applications
    .AsNoTracking()
    .AsSplitQuery()
    .Include(a => a.Documents)
    .Include(a => a.Choices)
    .ToListAsync(ct);

// BEST Option 2: Projection (fetches only needed columns, zero tracking overhead)
var dtoData = await _db.Applications
    .AsNoTracking()
    .Select(a => new ApplicationDetailDto(
        a.Id,
        a.ApplicantName,
        a.Documents.Select(d => d.DocumentType).ToList(),
        a.Choices.Select(c => c.CollegeCode).ToList()
    ))
    .ToListAsync(ct);
```

**Follow-up Questions:**  
1. *What is the downside of `.AsSplitQuery()`?*  
   If another transaction modifies `Choices` between the 1st and 2nd SQL query, you can get slightly inconsistent data unless wrapped in a transaction. Also, multiple round-trips add latency if network RTT is high.
2. *How do you catch N+1 queries automatically in development?*  
   Disable Lazy Loading proxies by default, inspect `DbContext` logs (`LogTo(Console.WriteLine)`), or use tools like MiniProfiler / OpenTelemetry EF Core instrumentation.

**Common Mistake:**  
Enabling `UseLazyLoadingProxies()` globally to "avoid writing `.Include()`," which silently introduces N+1 queries across loops and JSON serialization.

---

### Q5. Your application failed a VAPT (Vulnerability Assessment and Penetration Testing) audit due to IDOR, CORS misconfiguration, and missing anti-CSRF/input protections. How do you remediate each?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
"For **IDOR (Insecure Direct Object Reference)**, I never trust a route/body `id` alone; I enforce resource-based authorization by filtering queries against the authenticated user's `NameIdentifier` claim from the JWT/session (`Where(x => x.Id == id && x.UserId == currentUserId)`). For **CORS (Cross-Origin Resource Sharing)**, I replace `AllowAnyOrigin()` with an explicit `WithOrigins(...)` allowlist from `appsettings.json`—especially because `AllowAnyOrigin()` cannot be combined with `AllowCredentials()`. I also ensure strict `[Authorize]` policies, model validation, and proper HTTP status codes (`403`/`404`) so attackers cannot enumerate IDs."

**Detailed Explanation:**  
- **IDOR:** Occurs when `/api/applications/1045` returns user B's data when user A changes `1044` to `1045` in the URL. Authentication (`[Authorize]`) only proves *who* you are, not *what* you own. Resource ownership must be verified in the query or via `IAuthorizationService` (`AuthorizationHandler`).
- **CORS Misconfiguration:** Returning `Access-Control-Allow-Origin: *` with `Access-Control-Allow-Credentials: true` is invalid per spec, and dynamically echoing the `Origin` header without allowlist validation lets any malicious site read authenticated responses.
- **Returning `404` vs `403`:** Returning `403 Forbidden` for an existing ID belonging to another user confirms the ID exists (enumeration). For sensitive resources, returning `404 Not Found` when `Id == id && UserId == currentUserId` fails is safer.

**Practical Example:**  
In a citizen/applicant portal, a VAPT tester logged in as User A and changed `?applicationId=501` to `502` on the receipt download endpoint, successfully downloading User B's PDF. Adding `&& a.CreatedByUserId == userId` in the EF Core query and tightening CORS origins fixed the critical VAPT finding.

**Code Example:**
```csharp
// 1. CORS Fix in Program.cs
var allowedOrigins = builder.Configuration.GetSection("Cors:AllowedOrigins").Get<string[]>() ?? [];
builder.Services.AddCors(options =>
{
    options.AddPolicy("StrictFrontend", policy =>
        policy.WithOrigins(allowedOrigins)
              .WithMethods("GET", "POST", "PUT", "DELETE")
              .WithHeaders("Authorization", "Content-Type", "X-CSRF-TOKEN")
              .AllowCredentials());
});

// 2. IDOR Fix in Endpoint/Controller
[Authorize]
[HttpGet("applications/{id:int}/receipt")]
public async Task<IActionResult> DownloadReceipt(int id, CancellationToken ct)
{
    var currentUserId = User.FindFirstValue(ClaimTypes.NameIdentifier);
    if (string.IsNullOrEmpty(currentUserId)) return Unauthorized();

    // Ownership enforced directly in the DB query
    var appRecord = await _db.Applications
        .AsNoTracking()
        .FirstOrDefaultAsync(a => a.Id == id && a.UserId == currentUserId, ct);

    if (appRecord is null) return NotFound(); // Prevents ID enumeration
    return File(appRecord.ReceiptBytes, "application/pdf", $"receipt-{id}.pdf");
}
```

**Follow-up Questions:**  
1. *How can you prevent IDOR even further when sequential integer IDs (`101, 102, 103`) are exposed?*  
   Use `Guid` / UUIDv7 or Hashids in public APIs so IDs aren't guessable—while **still** enforcing server-side ownership checks (UUIDs alone are security-by-obscurity, not authorization).
2. *Does CORS protect against Postman or `curl` requests?*  
   No. CORS is enforced only by web browsers. Server-side authentication, authorization, and rate limiting are what protect APIs from direct HTTP clients.

**Common Mistake:**  
Checking `User.Identity.IsAuthenticated` (or `[Authorize]`) and assuming the endpoint is secure—without checking whether the authenticated user actually owns the requested record ID.

---

### Q6. Two reviewers or users submit an update to the same record simultaneously (e.g., appraisal rating or last available seat), causing a silent "lost update" or double-booking. How do you handle concurrent updates?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
"When two requests read the same state (`AvailableSeats = 1` or `Rating = 3`) and both write back, the second write silently overwrites the first—a classic Lost Update race condition. For typical business edits like appraisal ratings, I use **Optimistic Concurrency** in EF Core via a `[Timestamp]` (`rowversion`) column so the second save throws `DbUpdateConcurrencyException` (`409 Conflict`). For high-contention inventory like the last seat or wallet balance, I use an **atomic conditional `UPDATE`** (`WHERE AvailableSeats > 0`) or **Pessimistic Locking** (`UPDLOCK, ROWLOCK` inside a SQL transaction)."

**Detailed Explanation:**  
- **Optimistic Concurrency (`[Timestamp]`):** SQL Server auto-increments a `rowversion` (8-byte binary) on every update. EF Core appends `AND [RowVersion] = @originalValue` to the `UPDATE` statement. If another user modified the row in between, `0` rows are affected and EF Core throws `DbUpdateConcurrencyException`.
- **Atomic Conditional `UPDATE`:** Best for counters/seats: `UPDATE Seats SET Available = Available - 1 WHERE Id = @id AND Available > 0`. SQL Server acquires an exclusive lock on that row during the update, guaranteeing two concurrent requests cannot both decrement from 1 to 0.
- **Pessimistic Locking:** Useful when complex multi-table validation is needed before writing. Using `SELECT ... WITH (UPDLOCK, ROWLOCK)` inside a transaction blocks the second reader from acquiring an update lock until the first commits.

**Practical Example:**  
In an appraisal system or seat-allotment workflow, two approvers opened the same candidate record; Approver A updated the status and saved, then Approver B clicked Save with stale data, wiping out Approver A's remarks. Adding `[Timestamp] public byte[] RowVersion { get; set; }` and returning `409 Conflict` forced Approver B's UI to refresh and merge/confirm.

**Code Example:**
```csharp
// Option 1: Optimistic Concurrency with EF Core [Timestamp]
public class AppraisalRecord
{
    public int Id { get; set; }
    public int Rating { get; set; }
    public string Remarks { get; set; } = string.Empty;

    [Timestamp] // Maps to SQL Server rowversion
    public byte[] RowVersion { get; set; } = [];
}

// In Service/Controller:
_db.Entry(entity).Property(x => x.RowVersion).OriginalValue = dto.RowVersion;
try
{
    await _db.SaveChangesAsync(ct);
}
catch (DbUpdateConcurrencyException)
{
    return Conflict(new { message = "Record was modified by another user. Please refresh." });
}

// Option 2: Atomic Seat Allocation (Zero race condition)
int rowsAffected = await _db.Seats
    .Where(s => s.Id == seatId && s.AvailableCount > 0)
    .ExecuteUpdateAsync(s => s.SetProperty(x => x.AvailableCount, x => x.AvailableCount - 1), ct);

if (rowsAffected == 0) return Conflict(new { message = "No seats remaining." });
```

**Follow-up Questions:**  
1. *Why not wrap everything in `IsolationLevel.Serializable`?*  
   `Serializable` places range locks that dramatically increase deadlocks and block concurrent traffic under load. Atomic updates or `rowversion` scale much better.
2. *In Option 2, why is `ExecuteUpdateAsync` safe without a `DbContext` entity load?*  
   It translates directly to a single atomic `UPDATE ... WHERE AvailableCount > 0` in SQL Server, avoiding the read-modify-write race window in C#.

**Common Mistake:**  
Checking `if (seat.AvailableCount > 0)` in C# and then calling `seat.AvailableCount--; await _db.SaveChangesAsync();` without a concurrency token or lock—two threads will both pass the `if` check before either saves.

---

### Q7. In a React (e.g., PACE) or Angular (e.g., RSK) application, users complain about UI lag, excessive re-renders, and redundant API calls when switching tabs. How do you optimize frontend performance?

**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
"I tackle frontend bottlenecks in three layers: **Data/Network**, **State/Re-renders**, and **DOM size**. For redundant API calls on tab switches, I use **TanStack Query** (`staleTime` + `gcTime`) in React or a shared Signal/RxJS `shareReplay(1)` cache in Angular so cached data renders immediately. For excessive re-renders, I colocate state closer to where it's used, use `React.memo`/`useCallback` (or Angular `OnPush` + Signals) for heavy child trees. For large lists (1,000+ rows), I use **list virtualization** (`@tanstack/react-virtual` or Angular CDK Virtual Scroll) so only visible DOM nodes are rendered."

**Detailed Explanation:**  
- **Tab-Switch Refetching:** Without a server-state cache, unmounting and remounting a tab component triggers `useEffect` / `ngOnInit` every time. TanStack Query serves cached data instantly if within `staleTime` (e.g., 2 minutes) and refetches silently in the background only when stale.
- **Unnecessary Re-renders:** Storing rapidly changing UI state (like a modal toggle or search text) in a top-level Context/Redux store forces every consumer to re-render. In React, colocating state and using `React.memo` for expensive table rows isolates updates. In Angular, Signals give fine-grained reactivity without dirty-checking the whole component tree (`Zone.js` overhead).
- **Virtualization:** Rendering 2,000 `<tr>` elements creates 20,000+ DOM nodes, slowing layout and paint. Virtualization renders only the ~20 rows visible in the viewport.

**Practical Example:**  
In a multi-tab dashboard (like PACE or RSK), switching between "Overview", "Pending Tasks", and "Reports" re-fetched the same master-data APIs every time, and rendering 1,500 rows froze the browser for 1.5 seconds. Introducing TanStack Query with `staleTime: 5 * 60 * 1000` and virtualizing the table reduced tab-switch latency to `<16 ms`.

**Code Example:**
```tsx
// React: TanStack Query caching + memoized row
const { data: reports = [] } = useQuery({
  queryKey: ['reports', departmentId],
  queryFn: () => api.getReports(departmentId),
  staleTime: 5 * 60 * 1000, // No refetch on tab switch for 5 mins
  refetchOnWindowFocus: false,
});

const ReportRow = React.memo(({ item, onSelect }: RowProps) => (
  <div onClick={() => onSelect(item.id)}>{item.title}</div>
));
```
```typescript
// Angular 18/19: OnPush + Signals (fine-grained updates, minimal change detection)
@Component({
  selector: 'app-report-list',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  template: `
    @for (item of filteredReports(); track item.id) {
      <app-report-row [item]="item" />
    }
  `
})
export class ReportListComponent {
  reports = input.required<Report[]>();
  filter = signal('');
  filteredReports = computed(() =>
    this.reports().filter(r => r.title.toLowerCase().includes(this.filter().toLowerCase()))
  );
}
```

**Follow-up Questions:**  
1. *Why is `track item.id` in Angular `@for` (or `key={item.id}` in React) critical for performance?*  
   Using array index (`$index`) causes the framework to destroy and recreate DOM nodes when items are inserted, sorted, or filtered. Tracking by unique `id` reuses existing DOM elements.
2. *When does `React.memo` actually hurt performance?*  
   When applied to trivial/fast components or when parent components pass new inline object/function references (`style={{}}` or `() => {}`) on every render, causing the shallow prop comparison to fail anyway.

**Common Mistake:**  
Putting server-fetched API data into Redux/Context manually with `useEffect` and forgetting caching, deduplication, and background invalidation—reinventing a buggy version of TanStack Query.

---

### Q8. Your .NET Web API starts throwing `SocketException: Only one usage of each socket address is normally permitted` and memory climbs steadily under load. What is happening?

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
"This is classic **Socket Exhaustion** caused by instantiating `new HttpClient()` per request (even inside a `using` block). Disposing `HttpClient` closes the connection, leaving the OS TCP socket stuck in `TIME_WAIT` for ~120–240 seconds until ephemeral ports run out. Meanwhile, un-disposed `Stream`s, `MemoryStream`s, or `FileStream`s hold onto unmanaged handles and large byte buffers, pushing them into **Gen 2 / Large Object Heap (LOH)** and causing a memory leak. The fix is using `IHttpClientFactory` (or `SocketsHttpHandler` with `PooledConnectionLifetime`) and `await using` for all streams."

**Detailed Explanation:**  
- **Why `using (var client = new HttpClient())` fails:** Each instance opens a new TCP connection. Under 200 req/sec, thousands of sockets pile up in `TIME_WAIT`, exhausting the OS port pool.
- **Why a `static HttpClient` has a DNS trap:** A single static `HttpClient` never refreshes DNS if the downstream service IP changes (e.g., Azure App Service/Kubernetes pod restart).
- **`IHttpClientFactory`:** Pools the underlying `HttpMessageHandler` instances and rotates them every 2 minutes (`HandlerLifetime`), solving both socket exhaustion and DNS staleness.
- **Un-disposed Streams:** Forgetting `using` on `HttpResponseMessage`, `StreamReader`, or `MemoryStream` delays cleanup until the Finalizer thread runs, causing memory pressure and file-lock errors.

**Practical Example:**  
An integration service calling an external SMS/Payment gateway created `new HttpClient()` inside a helper method. During a peak notification burst, outbound SMS calls failed with `SocketException`. Switching to a typed client registered via `builder.Services.AddHttpClient<ISmsGateway, SmsGateway>()` immediately stabilized open sockets.

**Code Example:**
```csharp
// Program.cs: Register Typed HttpClient (managed handler pool + DNS rotation)
builder.Services.AddHttpClient<IPaymentGateway, PaymentGateway>(client =>
{
    client.BaseAddress = new Uri("https://api.gateway.example.com/");
    client.Timeout = TimeSpan.FromSeconds(15);
});

// Service: Proper disposal of HttpResponseMessage & Stream
public async Task<string> FetchReportAsync(string id, CancellationToken ct)
{
    using var response = await _httpClient.GetAsync($"reports/{id}", HttpCompletionOption.ResponseHeadersRead, ct);
    response.EnsureSuccessStatusCode();

    await using var stream = await response.Content.ReadAsStreamAsync(ct);
    using var reader = new StreamReader(stream);
    return await reader.ReadToEndAsync(ct);
}
```

**Follow-up Questions:**  
1. *What does `HttpCompletionOption.ResponseHeadersRead` do?*  
   It prevents `HttpClient` from buffering the entire response body into a `MemoryStream` before returning, allowing you to stream large payloads with minimal memory.
2. *What is the Large Object Heap (LOH) threshold in .NET?*  
   Objects $\ge 85,000$ bytes go directly to the LOH (collected only during expensive Gen 2 GCs). Streaming or `ArrayPool<byte>.Shared` avoids LOH fragmentation.

**Common Mistake:**  
Wrapping `new HttpClient()` in a `using` statement thinking it's just like `SqlConnection`—unlike `SqlConnection` (which returns connections to an ADO.NET pool on `Dispose`), `HttpClient.Dispose()` tears down the underlying TCP socket.

---

## Level 3 – Experienced (2–3 Years) (Architecture, Scale, Migrations & Distributed Reliability)

### Q9. A high-traffic government/public portal (3 lac+ concurrent/daily users) slows to a crawl during result announcements or deadline days. Walk through your end-to-end diagnosis and fix across SQL Server, EF Core, and Caching.

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
"During peak portal events (3 lac+ users), bottlenecks usually cascade: unindexed SQL queries cause table scans and lock contention, which holds up EF Core connections, exhausting the connection pool and thread pool. I diagnose in three layers:
1. **Database:** Check `sys.dm_exec_requests` / Query Store for blocking chains and missing indexes; add covering indexes (`INCLUDE`), enable `READ_COMMITTED_SNAPSHOT` (RCSI) so readers don't block writers, and eliminate `SELECT *`.
2. **EF Core:** Add `.AsNoTracking()`, DTO projections, and `DbContext` pooling (`AddDbContextPool`).
3. **Caching:** Offload 90%+ of identical read traffic (e.g., merit lists, notifications, master data) using **Output Caching** (`[OutputCache]`) for public HTTP responses and **`HybridCache`** (.NET 9/10) for application-level caching with built-in stampede protection."

**Detailed Explanation:**  
- **SQL Server Blocking & Indexing:** Under default `READ COMMITTED`, a writer holds an Exclusive (`X`) lock that blocks readers waiting for Shared (`S`) locks. Enabling `ALTER DATABASE ... SET READ_COMMITTED_SNAPSHOT ON` uses row versioning in `tempdb` so readers see the last committed snapshot without blocking. Adding composite + covering indexes (`CREATE INDEX IX_App_Status ON Applications(Status) INCLUDE (Name, RollNo)`) avoids expensive Key Lookups.
- **EF Core Optimization:** `AddDbContextPool` reuses `DbContext` instances instead of allocating new ones per request.
- **Caching Strategy:**
  - **`OutputCache`:** Caches the entire HTTP response in memory or Redis, bypassing controller execution and JSON serialization completely for public endpoints.
  - **`HybridCache` (.NET 9+):** Combines L1 (in-process `IMemoryCache`) and L2 (distributed Redis) automatically, and uses **single-flight locking** so if 5,000 users hit an expired cache key simultaneously, only **1** request queries SQL Server while the other 4,999 await the same result.

**Practical Example:**  
On a result-declaration or deadline day, thousands of students repeatedly hit `/api/merit-list/{examId}` and `/api/dashboard/stats`. Before optimization, every hit ran a 4-table SQL join. Adding a covering index, enabling RCSI, and wrapping the endpoint in `[OutputCache(Duration = 60)]` + `HybridCache` reduced SQL Server CPU from 98% to <15% and kept p95 latency under 40 ms.

**Code Example:**
```csharp
// 1. Program.cs: DbContext Pooling + OutputCache + HybridCache (.NET 9/10)
builder.Services.AddDbContextPool<PortalDbContext>(opt =>
    opt.UseSqlServer(connString));

builder.Services.AddOutputCache(opt =>
    opt.AddPolicy("PublicList", p => p.Expire(TimeSpan.FromSeconds(60)).SetVaryByRouteValue("examId")));

builder.Services.AddHybridCache(opt =>
{
    opt.DefaultEntryOptions = new HybridCacheEntryOptions
    {
        Expiration = TimeSpan.FromMinutes(10),
        LocalCacheExpiration = TimeSpan.FromMinutes(2)
    };
});

// 2. Endpoint using HybridCache (automatic stampede protection)
app.MapGet("/api/exams/{examId:int}/summary", async (
    int examId, HybridCache cache, PortalDbContext db, CancellationToken ct) =>
{
    var summary = await cache.GetOrCreateAsync(
        $"exam-summary:{examId}",
        async token => await db.Exams
            .AsNoTracking()
            .Where(e => e.Id == examId)
            .Select(e => new ExamSummaryDto(e.Id, e.Title, e.TotalApplicants))
            .FirstOrDefaultAsync(token),
        cancellationToken: ct);

    return summary is null ? Results.NotFound() : Results.Ok(summary);
}).CacheOutput("PublicList");
```

**Follow-up Questions:**  
1. *Why use `HybridCache` over `IDistributedCache` directly?*  
   `IDistributedCache` requires manual JSON serialization/deserialization, has no L1 in-memory layer, and has no built-in cache-stampede protection. `HybridCache` handles all three out of the box.
2. *What is the risk of `OutputCache` on authenticated endpoints?*  
   By default, `OutputCache` refuses to cache responses when `Authorization` or `Set-Cookie` headers are present to prevent leaking User A's response to User B. Never override this for user-specific data without `VaryByHeader` or user-scoped keys.

**Common Mistake:**  
Adding `IMemoryCache` in a multi-instance load-balanced environment for mutable data—each server ends up with stale, inconsistent caches, and without locking, a cache miss still triggers a stampede to SQL Server.

---

### Q10. Your ASP.NET Core service becomes completely unresponsive (requests hang with 504 Gateway Timeout) even though CPU is only at 20%. How do you diagnose and fix Thread Pool Starvation?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
"Low CPU with hanging requests is the hallmark of **Thread Pool Starvation**. It happens when `async` code is blocked synchronously using `.Result`, `.Wait()`, or `.GetAwaiter().GetResult()` (sync-over-async), or when synchronous I/O (like legacy ADO.NET `ExecuteReader()` instead of `ExecuteReaderAsync()`) ties up worker threads. As threads block, the .NET ThreadPool injects new threads slowly (only ~1–2 per second), causing incoming requests to queue until the load balancer times out. I diagnose it with `dotnet-counters` (watching `ThreadPool Queue Length` and `ThreadPool Thread Count`) and `dotnet-dump`, and fix it by making the call chain `async` all the way down."

**Detailed Explanation:**  
- **Why Sync-over-Async Starves the Pool:** An `async/await` call releases the worker thread while waiting on SQL/HTTP I/O. Calling `.Result` forces that worker thread to sit idle, waiting for a callback that itself needs a ThreadPool thread to complete—causing both starvation and potential deadlocks (in UI/legacy ASP.NET `SynchronizationContext`).
- **Diagnostic Tools (.NET CLI):**
  - `dotnet-counters monitor -p <pid> --counters System.Runtime` -> If `ThreadPool Queue Length` spikes into the hundreds/thousands while CPU is low, it's starvation.
  - `dotnet-dump collect -p <pid>` + `dotnet-dump analyze` (`clrthreads` / `parallelstacks`) -> Shows dozens of threads stuck at `Monitor.Wait` / `Task.Wait` inside the exact offending method.
- **`async void` Danger:** Unhandled exceptions in `async void` crash the entire process instead of being captured on a `Task`.

**Practical Example:**  
A developer called `_tokenService.GetTokenAsync().Result` inside a synchronous `DelegatingHandler` or controller helper. Under 5 req/sec it worked fine; at 100 req/sec, all ThreadPool threads blocked waiting on HTTP calls, bringing down the entire API. Converting the method to `async Task` and using `await` eliminated the hangs.

**Code Example:**
```csharp
// BAD: Blocks a ThreadPool thread while waiting for I/O -> Starvation under load
public IActionResult GetProfile(int id)
{
    var profile = _service.GetProfileAsync(id).Result; // Sync-over-async!
    return Ok(profile);
}

// GOOD: Async all the way down; frees thread during DB/HTTP I/O
public async Task<IActionResult> GetProfile(int id, CancellationToken ct)
{
    var profile = await _service.GetProfileAsync(id, ct);
    return Ok(profile);
}
```
```powershell
# Live production diagnosis commands
dotnet-counters monitor --process-id 1234 --counters System.Runtime
dotnet-dump collect --process-id 1234 -o prod-hang.dmp
```

**Follow-up Questions:**  
1. *Why doesn't ASP.NET Core deadlock on `.Result` like legacy ASP.NET Framework (`System.Web`) did?*  
   ASP.NET Core removed `AspNetSynchronizationContext`, so continuations run on any ThreadPool thread instead of trying to re-enter the blocked request context. However, it still causes **Thread Pool Starvation**, which is just as fatal under load.
2. *What if you must call a truly synchronous third-party library?*  
   Keep it synchronous (don't wrap it in `Task.Run()` inside ASP.NET Core, because `Task.Run()` just moves the work from one ThreadPool thread to another ThreadPool thread, adding overhead).

**Common Mistake:**  
Increasing `ThreadPool.SetMinThreads` as a permanent fix—it only masks the symptom briefly and wastes memory on thread stacks (1 MB per thread) instead of removing the blocking `.Result`/`.Wait()` calls.

---

### Q11. You need to migrate a large legacy ASP.NET Web Forms (.NET Framework 4.8) portal to Angular + .NET 10 Web API without downtime or a risky "Big Bang" rewrite. How do you architect this?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
"I use the **Strangler Fig Pattern** with **YARP (Yet Another Reverse Proxy)** sitting in front of both applications. All traffic hits the YARP gateway first: new/migrated routes (e.g., `/api/v2/*` and the new Angular SPA) route to the .NET 10 Web API, while unmigrated `.aspx` routes fall back to the legacy Web Forms app. Both apps share the same SQL Server database during transition (with strict schema compatibility rules), and we bridge authentication so users log in once and seamlessly navigate between legacy and modern modules."

**Detailed Explanation:**  
- **Step 1: Place YARP Reverse Proxy in Front:** Zero DNS/URL changes for users. Route rules in `appsettings.json` incrementally shift paths from `legacy-cluster` to `modern-api-cluster`.
- **Step 2: Shared Authentication Bridge:** Legacy Web Forms uses FormsAuthentication / `System.Web` Session cookies. Using **`Microsoft.AspNetCore.SystemWebAdapters`**, the .NET 10 API can decrypt the legacy auth cookie or query a shared session endpoint, OR we issue a shared JWT/cookie from a unified Login page so users aren't forced to log in twice.
- **Step 3: Shared Database Rules:** Both `.NET Framework` (ADO.NET / EDMX) and `.NET 10` (EF Core) point to the same SQL Server. During migration, never rename or drop existing columns—only add nullable columns or new tables, and use database views/stored procedures if needed until the legacy app is retired.
- **Step 4: Decommission Module by Module:** Migrate high-pain/high-traffic modules first (e.g., Dashboard, Search, Application Form), leaving low-traffic admin `.aspx` pages for last.

**Practical Example:**  
Migrating a multi-module government/enterprise portal where rewriting 80 `.aspx` pages at once would take 12+ months. Placing YARP at the edge allowed the team to ship the new Angular + .NET 10 Applicant Dashboard in 6 weeks while keeping legacy payment reconciliation `.aspx` pages running untouched.

**Code Example:**
```json
// YARP appsettings.json: Incremental Strangler Fig Routing
{
  "ReverseProxy": {
    "Routes": {
      "modern-api": {
        "ClusterId": "dotnet10-api",
        "Match": { "Path": "/api/v2/{**catch-all}" }
      },
      "legacy-webforms": {
        "ClusterId": "webforms-legacy",
        "Match": { "Path": "{**catch-all}" } // Fallback for .aspx pages
      }
    },
    "Clusters": {
      "dotnet10-api": { "Destinations": { "d1": { "Address": "https://localhost:7001/" } } },
      "webforms-legacy": { "Destinations": { "d1": { "Address": "https://localhost:44310/" } } }
    }
  }
}
```

**Follow-up Questions:**  
1. *How do you handle `Session["UserId"]` stored in-memory (`InProc`) in legacy Web Forms?*  
   `InProc` session cannot be shared. First switch legacy Web Forms to SQL Server/Redis session state (or use `SystemWebAdapters` remote app session), or move auth claims into encrypted cookies/JWT.
2. *Why not just embed the Angular app inside an `<iframe>` in Web Forms?*  
   Iframes cause cookie `SameSite` issues, double scrollbars, broken browser history/URLs, and CSP headaches. Reverse-proxy routing via YARP is cleaner and production-grade.

**Common Mistake:**  
Trying to migrate the database schema (renaming tables/columns) at the same time as rewriting the UI—if a rollback is needed, breaking changes in SQL Server make rolling back impossible.

---

### Q12. Design a secure authentication flow for a SPA (React/Angular) + BFF (Backend-for-Frontend) + API Gateway + Downstream .NET APIs. How do you prevent XSS token theft, CSRF, and Refresh Token replay?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
"Storing JWTs in `localStorage` exposes them to XSS attacks. Instead, I use the **BFF (Backend-for-Frontend)** pattern: the BFF (an ASP.NET Core YARP/API layer) handles the OAuth2/OIDC flow and stores the Access Token and Refresh Token securely on the server (or encrypted in a session), issuing only an **`HttpOnly`, `Secure`, `SameSite=Strict` (or `Lax`) cookie** to the SPA. Because JavaScript cannot read `HttpOnly` cookies, XSS cannot steal tokens. To prevent **CSRF (Cross-Site Request Forgery)**, I combine `SameSite` cookies with an anti-forgery token (`X-CSRF-TOKEN` header) or custom header check. For **Refresh Token Rotation**, every refresh issues a new refresh token and invalidates the old one; if an old token is ever reused, the server revokes the entire token family immediately."

**Detailed Explanation:**  
- **SPA + BFF + Gateway + API Flow:**
  1. SPA calls BFF (`/bff/login`).
  2. BFF authenticates user, receives short-lived Access Token (5–15 min) + Refresh Token, stores them in Redis/encrypted cookie, and sets an `HttpOnly` session cookie for the SPA.
  3. On API calls (`/api/orders`), BFF/Gateway intercepts the cookie, validates it, attaches `Authorization: Bearer <access_token>`, and forwards to downstream .NET APIs.
- **Why Refresh Token Rotation + Reuse Detection?** If an attacker somehow steals a refresh token and uses it after the legitimate user already rotated it, the server sees a *previously used* token ID (`IsUsed = true`). It immediately revokes all active tokens for that user session, forcing re-login.

**Practical Example:**  
A VAPT audit flagged `localStorage.getItem('jwt')` as a High risk because a third-party chart script could exfiltrate the token if compromised. Moving token storage to an ASP.NET Core BFF with `HttpOnly` cookies and `Antiforgery` headers eliminated token exposure in the browser.

**Code Example:**
```csharp
// Refresh Token Rotation with Reuse Detection
public async Task<AuthResult> RefreshAsync(string incomingToken, CancellationToken ct)
{
    var stored = await _db.RefreshTokens.FirstOrDefaultAsync(t => t.TokenHash == Hash(incomingToken), ct);

    if (stored is null) return AuthResult.Invalid();

    // Reuse Detection: Token was already rotated! Possible theft -> revoke entire family
    if (stored.IsUsed)
    {
        await _db.RefreshTokens
            .Where(t => t.FamilyId == stored.FamilyId)
            .ExecuteUpdateAsync(s => s.SetProperty(x => x.IsRevoked, true), ct);
        return AuthResult.Compromised();
    }

    if (stored.IsRevoked || stored.ExpiresAt < DateTime.UtcNow)
        return AuthResult.Expired();

    stored.IsUsed = true;
    var nextRefresh = CreateRefreshToken(stored.UserId, stored.FamilyId);
    _db.RefreshTokens.Add(nextRefresh);
    await _db.SaveChangesAsync(ct);

    return AuthResult.Success(GenerateJwt(stored.UserId), nextRefresh.RawToken);
}
```

**Follow-up Questions:**  
1. *Does `HttpOnly` prevent XSS completely?*  
   No. XSS can still make authenticated API calls *from the victim's browser* while the session is active, which is why CSP and output encoding are still mandatory. However, `HttpOnly` prevents silent *token exfiltration* to an attacker's server.
2. *Why `SameSite=Lax` vs `SameSite=Strict`?*  
   `Strict` blocks the cookie even when clicking a legitimate external link to your portal (e.g., from an email). `Lax` allows top-level `GET` navigations while blocking cross-site `POST` requests.

**Common Mistake:**  
Storing Refresh Tokens in `localStorage` or `sessionStorage` alongside the Access Token—if XSS occurs, the attacker gets a long-lived refresh token and maintains access even after the user closes the tab.

---

### Q13. A multi-step checkout/submission workflow must: (1) deduct wallet/payment, (2) update application status in SQL Server, and (3) publish an event to send an SMS/email or notify another service. How do you handle partial failures?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
"You cannot wrap a SQL Server transaction and an external HTTP/RabbitMQ call in one atomic ACID transaction (dual-write problem). If SQL commits and the message broker is down, the SMS/downstream update is lost; if the message publishes and SQL rolls back, a ghost notification goes out. I solve this using the **Transactional Outbox Pattern** for reliable event publishing, combined with **Idempotency Keys** and **Compensating Actions (Saga)** when external steps like payment gateways fail."

**Detailed Explanation:**  
- **Transactional Outbox Pattern:** Inside the **same** SQL Server `DbContext` transaction that updates the `Application` status, we insert a row into an `OutboxMessages` table (`Id`, `EventType`, `Payload`, `ProcessedAt`). A background worker (`BackgroundService` / Hangfire / MassTransit) polls `OutboxMessages` and publishes to the email/SMS service or message broker, marking `ProcessedAt` only on success.
- **Idempotency Keys:** If the network drops right after the payment gateway charges the user, retrying the request with the same `Idempotency-Key` header ensures the user isn't double-charged.
- **Compensating Actions (Saga):** If step 1 (Payment) succeeded, and step 2 (Seat Lock) fails permanently, you cannot "rollback" a committed payment API call—you execute a **compensating action** (initiate automated refund).

**Practical Example:**  
In an exam fee submission flow, users paid via payment gateway, but a transient SQL timeout caused the application status to remain `Pending`. By recording the webhook/payment confirmation with an idempotency key and using an Outbox table to drive downstream receipt generation and SMS alerts, zero submissions were lost even during downstream SMTP/SMS outages.

**Code Example:**
```csharp
// Transactional Outbox: Atomic DB state change + Event persistence
await using var tx = await _db.Database.BeginTransactionAsync(ct);

application.Status = ApplicationStatus.Submitted;
application.SubmittedAt = DateTime.UtcNow;

_db.OutboxMessages.Add(new OutboxMessage
{
    Id = Guid.NewGuid(),
    Type = "ApplicationSubmitted",
    Payload = JsonSerializer.Serialize(new { application.Id, application.MobileNumber }),
    CreatedAt = DateTime.UtcNow
});

await _db.SaveChangesAsync(ct); // Both Application and OutboxMessage commit together!
await tx.CommitAsync(ct);
```

**Follow-up Questions:**  
1. *What if the Outbox worker publishes the SMS/message, then crashes before updating `ProcessedAt`?*  
   The worker will retry it (At-Least-Once delivery). Therefore, the downstream consumer must be **idempotent** (e.g., track processed `MessageId`s so it doesn't send duplicate SMS/emails).
2. *Why not use Distributed Transactions (`TransactionScope` / MSDTC)?*  
   MSDTC is slow, doesn't work across HTTP APIs or cloud message brokers (Kafka/RabbitMQ), and isn't supported across most cloud-native Linux containers.

**Common Mistake:**  
Calling `await _emailService.SendAsync(...)` directly inside the HTTP request after `SaveChangesAsync()`—if the SMTP server is slow or down, the user gets a 500 error even though their application was already saved in SQL Server.

---

### Q14. In a Flutter field-survey app (e.g., MPSS), surveyors work in rural areas with zero or flaky 2G/3G connectivity. How do you design offline storage, reliable sync, and conflict handling?

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
"I design the Flutter app as **Offline-First** using a local relational store (**SQLite via `drift`** or `sqflite`) as the single source of truth for the UI. Every survey submission is saved locally with a client-generated **UUIDv4/v7**, a `syncStatus` (`Pending`, `Syncing`, `Synced`, `Failed`), and a `localUpdatedAt` timestamp. A background sync manager listens to connectivity changes (`connectivity_plus`) and processes the pending queue sequentially with **exponential backoff** against an **idempotent .NET Web API** (`POST /api/surveys/sync`) that deduplicates by the client's `SurveyUuid`."

**Detailed Explanation:**  
- **Client-Generated UUID (Idempotency):** On flaky 2G networks, the .NET API might save the survey, but the `200 OK` response drops before reaching the phone. When Flutter retries, sending the same `SurveyUuid` lets SQL Server (`UNIQUE` constraint on `SurveyUuid`) recognize it's already saved and return `200 OK` instead of creating a duplicate survey!
- **Media/Photo Handling:** Never store Base64 photos inside the JSON survey payload—on 2G, a 3 MB payload will constantly time out. Compress images (`flutter_image_compress`) and upload photos separately via multipart/chunked upload, linking them by `SurveyUuid`.
- **Conflict Resolution:** For field surveys, data is mostly append-only (new surveys). If two surveyors *can* edit the same master record, send `RowVersion` / `UpdatedAt` and flag conflicts (`409`) for manual supervisor review rather than silently overwriting.

**Practical Example:**  
In a field survey app like MPSS, surveyors collected household/beneficiary data in offline villages. Storing drafts in `drift` (SQLite) with a `SyncQueue` and using `SurveyUuid` for idempotent batch sync to .NET API prevented both data loss when the app closed and duplicate entries when 2G dropped mid-request.

**Code Example:**
```dart
// Flutter: Idempotent Sync Worker with Exponential Backoff
Future<void> syncPendingSurveys() async {
  final pending = await localDb.getPendingSurveys();
  for (final survey in pending) {
    try {
      await localDb.markSyncing(survey.uuid);
      final response = await dio.post('/api/surveys/sync', data: survey.toJson());
      if (response.statusCode == 200 || response.statusCode == 201) {
        await localDb.markSynced(survey.uuid);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        await localDb.markConflict(survey.uuid); // Needs user/supervisor resolution
      } else {
        await localDb.incrementRetryAndScheduleBackoff(survey.uuid);
        break; // Stop queue on network drop; wait for next connectivity event
      }
    }
  }
}
```
```csharp
// .NET API: Idempotent Sync Endpoint
[HttpPost("sync")]
public async Task<IActionResult> SyncSurvey(SurveySyncDto dto, CancellationToken ct)
{
    var existing = await _db.Surveys
        .AsNoTracking()
        .AnyAsync(s => s.SurveyUuid == dto.SurveyUuid, ct);

    if (existing) return Ok(new { status = "AlreadySynced", dto.SurveyUuid });

    _db.Surveys.Add(dto.ToEntity());
    await _db.SaveChangesAsync(ct);
    return CreatedAtAction(nameof(SyncSurvey), new { uuid = dto.SurveyUuid });
}
```

**Follow-up Questions:**  
1. *Why use `connectivity_plus` carefully?*  
   `connectivity_plus` only tells you if Wi-Fi/Cellular radio is on, **not** if actual internet/API reachability exists (e.g., captive portal or dead tower). Always treat network exceptions gracefully with timeouts and retries.
2. *How do you handle JWT expiration if a surveyor is offline for 3 days?*  
   Don't wipe local unsynced SQLite data on `401 Unauthorized`! Pause the sync queue, prompt the surveyor to re-authenticate when online, and then resume syncing the preserved local queue.

**Common Mistake:**  
Deleting local draft data on `401` or `500` errors, or using auto-incrementing local SQLite integer IDs (`1, 2, 3`) as server primary keys—causing collisions across multiple field devices.

---

## Level 4 – Tricky and Follow-up Questions (Edge Cases & Interviewer Traps)

### Q15. "We added `IMemoryCache` and `.AsNoTracking()`, so why did our portal STILL crash with high SQL CPU and Out-Of-Memory (OOM) errors at 3 lac users?"

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
"Three common traps cause this:
1. **Cache Stampede (Thundering Herd):** `IMemoryCache.GetOrCreateAsync` does **not** lock! When a hot cache key expires, 2,000 concurrent requests all see a cache miss and hit SQL Server simultaneously.
2. **Unbounded `IMemoryCache` Growth:** Caching per-user or per-search-query keys without `SizeLimit` and `SetSize()` fills up RAM until the container OOM-kills.
3. **`OutputCache` Key Explosion:** Using `VaryByQuery("*")` allows bots or users with random query parameters (`?utm_source=123`) to generate millions of unique cached responses in memory."

**Detailed Explanation:**  
- **Stampede:** `IMemoryCache` is a concurrent dictionary wrapper—it does not deduplicate concurrent factory delegates. Moving to **`HybridCache`** (.NET 9/10) solves this natively with per-key async locking.
- **OOM from `IMemoryCache`:** Unlike Redis, `IMemoryCache` shares the .NET process heap. If you cache 500,000 search results without `SizeLimit`, `GC` cannot collect them until expiration. Always set `SizeLimit` in `AddMemoryCache(o => o.SizeLimit = 1024)` and specify `.SetSize(1)` on entries, or offload large caches to Redis.

**Practical Example:**  
A portal cached `/api/results?rollNo=12345` in `IMemoryCache` with a 30-minute sliding expiration for 3 lac students. Within 10 minutes, caching 200,000+ distinct student DTOs inside in-process RAM caused Gen 2 GC pauses and an OOM crash. Moving per-user data out of `IMemoryCache` (caching only shared/hot master data, or using Redis with eviction) fixed the crash.

**Code Example:**
```csharp
// Trap: IMemoryCache.GetOrCreateAsync allows stampede & unbounded growth
// Fix: Configure SizeLimit on IMemoryCache OR use HybridCache for stampede protection
builder.Services.AddMemoryCache(options =>
{
    options.SizeLimit = 5000; // Mandatory if caching dynamic keys
});

// With HybridCache (.NET 9/10): Single-flight factory execution (1 DB call per miss)
var data = await _hybridCache.GetOrCreateAsync(
    $"notice:{noticeId}",
    async ct => await _db.Notices.AsNoTracking().FirstOrDefaultAsync(n => n.Id == noticeId, ct));
```

**Follow-up Questions:**  
1. *Does `SlidingExpiration` alone ever cause stale data?*  
   Yes—if a key is accessed every 4 minutes with a 5-minute sliding expiration, it **never** expires. Always pair `SlidingExpiration` with `AbsoluteExpirationRelativeToNow`.

**Common Mistake:**  
Assuming `IMemoryCache.GetOrCreateAsync` prevents concurrent callers from executing the factory lambda at the same time—it does not.

---

### Q16. "Our `DbContext` is registered as `Scoped` (the default). Why are we getting `InvalidOperationException: A second operation was started on this context instance before a previous operation completed`?"

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
"`DbContext` is **not thread-safe**, even within a single HTTP request. This exception happens when two async EF Core queries run concurrently on the *same* `DbContext` instance—most commonly via `Task.WhenAll(query1Task, query2Task)`, or by forgetting `await` on a query, or by kicking off a background `Task.Run()` that tries to use the request's `Scoped` `DbContext` (which also throws `ObjectDisposedException` once the HTTP request ends). The fix is either awaiting queries sequentially, combining them, or injecting `IDbContextFactory<AppDbContext>` when true parallel queries are needed."

**Detailed Explanation:**  
- **Why `Task.WhenAll` fails:** `var t1 = _db.Users.CountAsync(); var t2 = _db.Orders.CountAsync(); await Task.WhenAll(t1, t2);` — both tasks share the single underlying `SqlConnection` and `ChangeTracker` simultaneously, which EF Core explicitly blocks.
- **Why `Task.Run` fails:** If a controller starts `_ = Task.Run(() => _db.AuditLogs.Add(...))` without awaiting, the HTTP request finishes, DI disposes the `Scoped` `DbContext`, and the background thread crashes.

**Practical Example:**  
A dashboard endpoint tried to speed up 3 independent count queries using `Task.WhenAll` on the injected `PortalDbContext`. It worked intermittently in local testing (when one query finished fast) and crashed under load in staging. Injecting `IDbContextFactory<PortalDbContext>` and creating a short-lived context per parallel task fixed it cleanly.

**Code Example:**
```csharp
// BAD: Parallel queries on one Scoped DbContext -> InvalidOperationException
var count1 = _db.Students.CountAsync(ct);
var count2 = _db.Colleges.CountAsync(ct);
await Task.WhenAll(count1, count2);

// GOOD: Use IDbContextFactory for true parallel DB queries
public async Task<DashboardCounts> GetCountsAsync(CancellationToken ct)
{
    await using var db1 = await _dbFactory.CreateDbContextAsync(ct);
    await using var db2 = await _dbFactory.CreateDbContextAsync(ct);

    var t1 = db1.Students.CountAsync(ct);
    var t2 = db2.Colleges.CountAsync(ct);
    await Task.WhenAll(t1, t2);

    return new DashboardCounts(t1.Result, t2.Result);
}
```

**Follow-up Questions:**  
1. *In the `Task.WhenAll` example above, is `t1.Result` safe after `await Task.WhenAll(t1, t2)`?*  
   Yes! Once `await Task.WhenAll(t1, t2)` completes, both tasks are already finished, so `.Result` (or `await t1`) does not block.
2. *What should you use instead of `Task.Run` for fire-and-forget audit logging?*  
   Push the audit event to a `Channel<T>` (in-memory queue) consumed by a `BackgroundService` that creates its own `IServiceScope` (`IServiceScopeFactory.CreateScope()`).

**Common Mistake:**  
Changing `AddDbContext` lifetime to `Transient` to fix concurrency—this breaks Unit-of-Work transactions across repositories within the same request and increases allocations. Use `IDbContextFactory` only where parallelism is needed.

---

### Q17. "We enabled `READ_COMMITTED_SNAPSHOT` (RCSI) in SQL Server to stop readers from blocking writers. Why did our double-booking / balance deduction bug suddenly start happening?"

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
"RCSI stops readers from taking Shared (`S`) locks—instead, readers see the **last committed snapshot** of a row. That means if Transaction A and Transaction B both read `Balance = 1000` at the same time before either commits, **neither blocks the other**, and both see `1000`! If your code deducts in memory (`1000 - 800 = 200`) and writes `200`, both succeed and the user gets ₹1,600 worth of value for ₹800. RCSI does *not* make read-modify-write atomic. You still need an atomic conditional `UPDATE`, `[Timestamp]` optimistic concurrency, or `WITH (UPDLOCK)` inside the transaction."

**Detailed Explanation:**  
- **Snapshot vs Locking:** Under pessimistic `READ COMMITTED`, Transaction B's `SELECT` would wait if Transaction A already held an `X` lock, though even pessimistic `READ COMMITTED` is vulnerable to read-modify-write races because `S` locks are released right after the `SELECT`! RCSI makes this race window even more visible under concurrency.
- **How to Fix:** Keep RCSI on for general portal scalability, and protect financial/inventory invariants with atomic `UPDATE ... WHERE Balance >= @amount` or explicit `UPDLOCK, ROWLOCK` hints.

**Practical Example:**  
After enabling RCSI on a portal database to fix reporting slowdowns, two simultaneous refund/withdrawal clicks on the same wallet both read `Balance = 500` and both wrote `Balance = 0`. Changing the deduction to an atomic SQL `UPDATE` (`SET Balance = Balance - @amt WHERE Id = @id AND Balance >= @amt`) fixed the bug while keeping RCSI active.

**Code Example:**
```sql
-- Safe under RCSI: Exclusive lock acquired during UPDATE; second concurrent call sees updated row and fails WHERE clause
UPDATE Wallets
SET Balance = Balance - @Amount
WHERE UserId = @UserId AND Balance >= @Amount;

-- Check @@ROWCOUNT = 1 in application code; if 0 -> Insufficient Balance!
```

**Follow-up Questions:**  
1. *What is the `tempdb` impact of enabling RCSI?*  
   Every `UPDATE` or `DELETE` copies the previous row version into `tempdb`'s version store, so `tempdb` must have fast storage (SSD) and adequate space.

**Common Mistake:**  
Assuming `BEGIN TRANSACTION` in SQL Server automatically prevents two transactions from reading the same value and overwriting each other—default `READ COMMITTED` (with or without RCSI) does **not** prevent lost updates on read-modify-write patterns.

---

### Q18. "Why did our JWT still work for 15 minutes after the user clicked 'Logout' or had their admin role revoked?"

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
"JWTs are **stateless and self-contained**—once signed, any API that validates the signature locally will accept the token until its `exp` claim passes, even if the user logged out or was deactivated. To support immediate revocation, you either: (1) use the **BFF pattern** where the browser only holds a revocable session cookie, (2) keep JWT lifetimes very short (e.g., 5 minutes) and revoke the **Refresh Token** in the DB/Redis, or (3) maintain a lightweight **Redis denylist** (storing the JWT's `jti` claim until `exp`) or check a `SecurityStamp` version on sensitive endpoints."

**Detailed Explanation:**  
- **The Stateless Trade-off:** Checking the database on *every* API request defeats the stateless performance benefit of JWTs.
- **Practical Architecture:**
  - **Normal Logout:** Delete the cookie/token on client + revoke the Refresh Token on the server. A 5-minute access token window is acceptable for most apps.
  - **Critical Security Events (Role Revoked / Account Compromised / Password Reset):** Store a `UserId -> RevokedBeforeTimestamp` or `jti` key in **Redis** (with TTL = remaining token lifetime). An ASP.NET Core `JwtBearerEvents.OnTokenValidated` hook checks Redis in `<1 ms` and rejects the token with `401`.

**Practical Example:**  
When an employee's admin access was revoked in an HR/admin portal, their existing JWT remained valid for 30 minutes. Reducing JWT lifetime to 5 minutes, revoking their Refresh Token immediately, and checking a Redis `revoked-user:{userId}` timestamp in `OnTokenValidated` ensured immediate lockouts.

**Code Example:**
```csharp
// Program.cs: Immediate JWT revocation check via Redis in OnTokenValidated
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.Events = new JwtBearerEvents
        {
            OnTokenValidated = async ctx =>
            {
                var cache = ctx.HttpContext.RequestServices.GetRequiredService<IDistributedCache>();
                var jti = ctx.Principal?.FindFirstValue(JwtRegisteredClaimNames.Jti);

                if (jti is not null && await cache.GetStringAsync($"revoked-jti:{jti}") is not null)
                {
                    ctx.Fail("Token has been revoked.");
                }
            }
        };
    });
```

**Follow-up Questions:**  
1. *Why store `revoked-jti:{jti}` with a TTL matching the JWT's remaining expiration?*  
   So Redis automatically purges the entry once the JWT would have expired anyway, keeping the denylist tiny.

**Common Mistake:**  
Implementing `/api/logout` that only returns `200 OK` and clears `localStorage` on the frontend—if an attacker copied the JWT earlier, they can still replay it until expiration.

---

## Comparison Tables

### 1. Caching Strategies in .NET 9 / .NET 10

| Feature | `IMemoryCache` | `IDistributedCache` (Redis) | `HybridCache` (.NET 9/10) | `OutputCache` |
| :--- | :--- | :--- | :--- | :--- |
| **Storage Location** | In-process RAM | External (Redis / SQL) | L1 (RAM) + L2 (Redis) | In-process RAM or Redis |
| **Multi-Instance Sync** | No (per-server) | Yes | Yes (L2 shared) | Yes (with Redis store) |
| **Stampede Protection** | No | No | **Yes (built-in locking)** | Yes (request coalescing) |
| **Serialization Needed** | No | Manual (`byte[]`/JSON) | Automatic | Automatic (HTTP body) |
| **Best Use Case** | Small static config | Shared session/tokens | Hot app/DB objects | Public GET HTTP responses |

### 2. Concurrency Control in EF Core & SQL Server

| Strategy | Mechanism | Behavior on Conflict | Best For |
| :--- | :--- | :--- | :--- |
| **Optimistic Concurrency** | `[Timestamp]` (`rowversion`) | Throws `DbUpdateConcurrencyException` (`409`) | Forms, appraisals, profile edits |
| **Atomic Conditional `UPDATE`** | `ExecuteUpdateAsync` with `WHERE` | `0` rows affected (no exception) | Seat counts, wallet balances, stock |
| **Pessimistic Locking** | `WITH (UPDLOCK, ROWLOCK)` | Second transaction waits/blocks | Complex multi-table financial rules |

### 3. EF Core Query Loading Patterns

| Pattern | SQL Queries | Memory / Network Cost | When to Use |
| :--- | :--- | :--- | :--- |
| **Lazy Loading** | $1 + N$ | Very High (chatty) | Avoid in Web APIs |
| **`.Include()` (Single Query)** | $1$ | High if multiple collections (Cartesian Explosion) | 1-to-1 or single collection include |
| **`.AsSplitQuery()`** | $1 + \text{Collections}$ | Low (no duplicate parent columns) | Multiple collection includes needing entities |
| **`.Select()` DTO Projection** | $1$ (minimal columns) | **Lowest** (auto-no-tracking) | Almost all read-only `GET` endpoints |

---

## Quick Revision Cheat Sheet

- **Portal Slowdown (3 Lac+ Users):** Check SQL blocking (`sys.dm_exec_requests`), add covering indexes (`INCLUDE`), enable `READ_COMMITTED_SNAPSHOT` (RCSI), use `.AsNoTracking()` + `.Select()` DTOs + `AddDbContextPool`, and cache hot reads with `HybridCache` (stampede-safe) + `[OutputCache]`.
- **Thread Pool Starvation:** Low CPU + 504 timeouts = sync-over-async (`.Result`, `.Wait()`). Diagnose with `dotnet-counters` (`ThreadPool Queue Length`) and `dotnet-dump`. Fix: `async/await` all the way down.
- **Socket & Memory Leaks:** Never `new HttpClient()` per request -> use `IHttpClientFactory`. Always `using` / `await using` on `HttpResponseMessage` and `Stream`s.
- **EF Core Traps:** `Task.WhenAll` on one `Scoped` `DbContext` throws `InvalidOperationException` -> use `IDbContextFactory<T>`. Multiple `.Include()` collections cause Cartesian Explosion -> use `.AsSplitQuery()` or `.Select()`.
- **Concurrency:** Optimistic (`[Timestamp]`) for edits; Atomic `UPDATE ... WHERE` for seats/balances. Remember RCSI does **not** prevent read-modify-write lost updates!
- **Partial Failures:** Never dual-write DB + HTTP/Queue. Use **Transactional Outbox** + **Idempotency Keys** + **Compensating Actions (Saga)**.
- **Legacy Migration:** **Strangler Fig** with **YARP** in front of Web Forms + .NET 10 API, shared DB (additive-only schema changes), and bridged auth (`SystemWebAdapters` / shared cookie).
- **Security & VAPT:** No stack traces in Prod (`IExceptionHandler` + `ProblemDetails`). Explicit CORS `WithOrigins()`. Enforce resource ownership in DB queries to stop **IDOR**. Use **BFF + `HttpOnly` cookies** + **Refresh Token Rotation (with reuse detection)** to defeat XSS/CSRF/replay.
- **Frontend & Mobile:** React/Angular: debounce + `AbortSignal`/`switchMap` + TanStack Query (`staleTime`) + `OnPush`/Signals + virtualization. Flutter Offline: SQLite (`drift`) + client `UUID` + exponential backoff + idempotent `.NET` sync endpoint.
