# Category 13: Software Architecture — .NET Full-Stack Interview Preparation

> **Target Profile:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Baseline Stack:** .NET 9 / .NET 10 (C# 13/14), ASP.NET Core Web API, EF Core 9/10, MediatR, YARP, Angular/React (SPA), MS SQL Server  
> **Legacy Contrast:** .NET Framework 4.x, ASP.NET Web Forms / MVC 5, ADO.NET, WCF  
> **Project Context Anchor:** Modern enterprise architecture (`SPA -> BFF -> API Gateway -> Clean Architecture API -> CQRS/MediatR -> EF Core -> SQL Server`, as used in projects like **PACE**).

---

## Table of Contents
- [Level 1 – Beginner (Q1–Q6)](#level-1--beginner)
- [Level 2 – Intermediate (Q7–Q15)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q16–Q21)](#level-3--experienced-23-years)
- [Level 4 – Tricky and Follow-up Questions (Q22–Q25)](#level-4--tricky-and-follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

### Q1. What is Software Architecture, and what does Separation of Concerns (SoC) mean?
**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**
Software Architecture is the high-level structural design of a system—how components are organized, how they communicate, and the key technical decisions (like database choice, deployment model, and security boundaries) that are hard to change later. **Separation of Concerns (SoC)** is the foundational principle of dividing a system into distinct sections where each section addresses a single responsibility—such as UI rendering, business rules, or data persistence—so changes in one area don't break others.

**Detailed Explanation:**
Think of software architecture as the blueprint of a building (load-bearing walls, plumbing, electrical wiring), whereas clean code is how neatly the bricks are laid. Architecture focuses on non-functional requirements (**"-ilities"**): scalability, maintainability, testability, security, and deployability.

**Separation of Concerns (SoC)** ensures you don't mix HTTP routing, SQL queries, and business validation inside a single 500-line controller method. In .NET:
- **Legacy Contrast:** In ASP.NET Web Forms (`.aspx.cs` code-behind), developers often wrote UI event handlers, business `if/else` logic, and `SqlCommand` queries all inside `btnSubmit_Click`. Changing the database schema meant hunting through UI files.
- **Modern .NET:** Controllers/Minimal APIs handle HTTP, Handlers/Services handle business rules, and EF Core/Repositories handle persistence.

**Practical Example:**
In an appraisal system like **PACE**, validating whether an employee's appraisal weightage totals 100% is a *business concern* (belongs in the Domain/Application layer), whereas returning `HTTP 400 Bad Request` is a *presentation concern* (belongs in the API layer), and saving the row to SQL Server is an *infrastructure concern*.

**Code Example:**
```csharp
// ❌ Violates Separation of Concerns (HTTP + Business Logic + SQL in one place)
[HttpPost("goals")]
public IActionResult CreateGoal(CreateGoalDto dto)
{
    if (dto.Weightage <= 0 || dto.Weightage > 100) return BadRequest("Invalid weightage");
    using var conn = new SqlConnection(_connStr);
    conn.Execute("INSERT INTO Goals ...", dto); // Direct SQL in Controller
    return Ok();
}

// ✅ Applies Separation of Concerns (Controller delegates to Application layer)
[HttpPost("goals")]
public async Task<IActionResult> CreateGoal(CreateAppraisalGoalCommand command, CancellationToken ct)
{
    var goalId = await _sender.Send(command, ct);
    return CreatedAtAction(nameof(GetGoal), new { id = goalId }, new { id = goalId });
}
```

**Follow-up Questions:**
1. *What is the difference between Architecture and Design Patterns?*  
   **Answer:** Architecture is macro-level (e.g., Clean Architecture, Microservices, BFF), whereas Design Patterns are micro-level solutions to recurring code problems (e.g., Strategy, Factory, Repository).
2. *How does SoC relate to the Single Responsibility Principle (SRP)?*  
   **Answer:** SoC is the architectural principle of splitting a system into distinct layers/modules; SRP (from SOLID) applies the same idea at the class/method level ("a class should have only one reason to change").

**Common Mistake:**
Confusing Separation of Concerns with "creating as many projects/folders as possible." Over-splitting a tiny CRUD app into 10 projects adds boilerplate without improving separation.

---

### Q2. What is Monolithic Architecture, and when is it actually the right choice?
**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**
A **Monolithic Architecture** is a single, unified application where all modules—UI/API, business logic, and data access—are packaged and deployed together as one unit (e.g., a single ASP.NET Core deployable). Despite the hype around microservices, a monolith is often the *right* choice for small-to-medium teams, MVPs, and domains with tightly coupled data because it has zero network latency between modules, simple debugging, and easy ACID database transactions.

**Detailed Explanation:**
"Monolith" simply describes the **deployment topology** (one deployable unit), not code quality. A monolith can be a messy "Big Ball of Mud" *or* a well-structured Modular Monolith.
- **Pros:** Simple local development (`F5` in Visual Studio), single CI/CD pipeline, in-process method calls (nanoseconds vs. milliseconds over HTTP), straightforward SQL transactions (`BeginTransactionAsync`).
- **Cons:** Everything scales together (you can't scale only the PDF-export module), a memory leak in one module can crash the whole process, and large teams (50+ devs) may step on each other's toes during deployments.

**Practical Example:**
A startup or an internal HR portal with 5 developers and 10,000 daily active users should start with a well-structured monolith. Splitting it into 8 microservices on day one creates massive DevOps overhead for zero business benefit.

**Follow-up Questions:**
1. *Can a Monolith handle high traffic?*  
   **Answer:** Yes! Stack Overflow famously ran on a monolith handling millions of requests per day. Horizontal scaling (running multiple instances behind a load balancer) scales a stateless monolith very effectively.
2. *What is a "Distributed Monolith"?*  
   **Answer:** The worst of both worlds—services deployed separately like microservices, but tightly coupled so they must all be deployed together and call each other synchronously in long chains.

**Common Mistake:**
Assuming "Monolith = Legacy/Bad" and "Microservices = Modern/Good." Most successful microservices started as monoliths.

---

### Q3. What is Layered (N-Tier) Architecture (`UI -> BLL -> DAL`), and how does it work in .NET?
**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**
**Layered (N-Tier) Architecture** organizes an application into horizontal layers based on technical responsibility—most commonly **Presentation (UI/API) → Business Logic Layer (BLL) → Data Access Layer (DAL) → Database**. Each layer only communicates with the layer directly below it, meaning the Presentation layer calls BLL, and BLL calls DAL.

**Detailed Explanation:**
In a classic 3-tier .NET solution:
1. **Presentation Layer (UI / Web API):** Controllers, Views, DTOs, model binding.
2. **Business Logic Layer (BLL):** Services (`GoalService`), validations, calculations.
3. **Data Access Layer (DAL):** EF Core `DbContext`, Repositories, or ADO.NET/Dapper queries.

```text
+-----------------------------------+
|   Presentation Layer (API / UI)   |  (Depends on BLL)
+-----------------------------------+
                  |
                  v
+-----------------------------------+
|   Business Logic Layer (BLL)      |  (Depends on DAL)
+-----------------------------------+
                  |
                  v
+-----------------------------------+
|   Data Access Layer (DAL)         |  (Depends on SQL Server / EF Core)
+-----------------------------------+
                  |
                  v
+-----------------------------------+
|   Database (MS SQL Server)        |
+-----------------------------------+
```

**Why it became tricky over time:** Notice the arrow direction—**BLL depends on DAL**. That means your core business logic is coupled to your database structure and ORM (EF Core/ADO.NET). If you want to unit-test BLL without a database, or swap EF Core, it's harder unless you introduce interfaces.

**Practical Example:**
In traditional .NET Framework MVC 5 apps, teams created `MyApp.Web`, `MyApp.BLL`, and `MyApp.DAL` class libraries. `HomeController` called `EmployeeManager` (BLL), which called `EmployeeRepository` (DAL) using Entity Framework 6 or `SqlDataAdapter`.

**Code Example:**
```csharp
// Presentation
public class AppraisalController(IAppraisalService service) : ControllerBase
{
    [HttpGet("{id}")]
    public async Task<IActionResult> Get(int id) => Ok(await service.GetByIdAsync(id));
}

// BLL (Depends directly on DAL)
public class AppraisalService(IAppraisalRepository repo) : IAppraisalService
{
    public Task<AppraisalDto?> GetByIdAsync(int id) => repo.FetchAsync(id);
}
```

**Follow-up Questions:**
1. *What is the difference between a "Layer" and a "Tier"?*  
   **Answer:** *Layers* are logical separations in code (e.g., BLL vs. DAL assemblies). *Tiers* are physical separations on hardware/network (e.g., Web Server, App Server, Database Server).
2. *What is a "Closed" vs. "Open" layer?*  
   **Answer:** In a closed layer architecture, UI cannot skip BLL to call DAL directly. In an open layer, shortcuts are allowed (which often leads to messy coupling).

**Common Mistake:**
Letting EF Core entities leak all the way up to the Presentation layer (returning DB entities directly from Controllers), which exposes internal columns and causes circular JSON serialization errors.

---

### Q4. What is a Single Page Application (SPA), and how does it differ from traditional server-rendered apps (ASP.NET MVC / Razor)?
**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**
A **Single Page Application (SPA)** (built with Angular or React) loads a single `index.html` and JavaScript bundle once, and then dynamically updates the DOM in the browser by fetching JSON data from backend APIs—eliminating full-page reloads. In contrast, traditional **Server-Side Rendering (SSR)** apps like ASP.NET MVC Razor or Web Forms generate complete HTML on the server for every navigation click.

**Detailed Explanation:**
- **Traditional ASP.NET MVC / Razor:** User clicks `/Employees` -> Browser sends GET -> Server queries SQL, renders `.cshtml` into full HTML, sends it back -> Browser reloads the entire page.
- **SPA (Angular / React):** Browser loads `index.html` + JS once. Clicking `/Employees` triggers client-side routing (`@angular/router` or `react-router`), calls `GET /api/employees` for JSON, and updates only the table component.
- **Trade-offs:** SPAs give app-like speed, rich interactivity, and clean decoupling from the .NET backend. However, SPAs have larger initial JS downloads, worse out-of-the-box SEO (unless using Angular SSR / Next.js), and browser security challenges around storing auth tokens.

**Practical Example:**
In **PACE**, the frontend is an Angular/React SPA where employees fill out multi-tab appraisal forms, drag/edit goals, and see instant client-side validation without losing state on page refreshes.

**Follow-up Questions:**
1. *Why is storing JWTs in `localStorage` risky in a SPA?*  
   **Answer:** Any JavaScript running on the page (including malicious scripts via XSS attacks) can read `localStorage` and steal the token. That's why modern architectures use a **BFF with `HttpOnly` cookies**.
2. *When would you still choose Razor Pages / Blazor SSR over a SPA?*  
   **Answer:** Content-heavy public websites needing instant first-paint SEO, or simple internal admin tools where maintaining a separate JS/TS build pipeline isn't justified.

**Common Mistake:**
Thinking a SPA eliminates backend validation. Client-side validation in Angular/React is only for UX; attackers can bypass the browser with `curl`/Postman, so the .NET API must always re-validate.

---

### Q5. What is a Reverse Proxy (IIS, Nginx, YARP), and why do we put it in front of Kestrel in .NET?
**Difficulty:** Beginner  
**Priority:** Frequently Asked

**Interview Answer:**
A **Reverse Proxy** is a server that sits in front of one or more backend web servers (like ASP.NET Core's Kestrel), receives all incoming client requests, and forwards them to the appropriate backend server. Even though Kestrel is fast enough to face the internet directly, we put **IIS, Nginx, or YARP** in front of it for **SSL/TLS termination, load balancing, static file caching, DDoS/rate-limiting protection, and port sharing** on a single host.

**Detailed Explanation:**
- **Forward Proxy** protects/represents the *client* (e.g., corporate VPN/proxy hiding client IPs).
- **Reverse Proxy** protects/represents the *server* (clients think they are talking to `api.company.com`, unaware of the Kestrel instances behind it).

**Why Kestrel + Reverse Proxy in .NET:**
- **Legacy Contrast:** In .NET Framework, ASP.NET was tightly coupled to `System.Web` and **IIS** (couldn't run without it). In modern .NET, **Kestrel** is a cross-platform, high-performance web server built into the app, and IIS/Nginx acts purely as a reverse proxy (IIS uses the `AspNetCoreModuleV2` in-process or out-of-process).
- **Key Benefits:** SSL certificate management in one place, Gzip/Brotli compression, buffering slow clients (slowloris protection), and routing `/api` to .NET and `/` to the SPA static files.

**Practical Example:**
In Linux/Docker deployments, Nginx listens on ports `80/443`, terminates HTTPS using Let's Encrypt certificates, and proxies requests to `http://localhost:5000` where the .NET 9 Kestrel container runs.

**Follow-up Questions:**
1. *What header does a Reverse Proxy add so the .NET app knows the real client IP and original scheme (`https`)?*  
   **Answer:** `X-Forwarded-For` (client IP) and `X-Forwarded-Proto` (`https`). In ASP.NET Core, you must configure `app.UseForwardedHeaders()`.
2. *What is the difference between IIS In-Process and Out-of-Process hosting for ASP.NET Core?*  
   **Answer:** In-Process runs Kestrel's logic inside the IIS worker process (`w3wp.exe`) for higher throughput; Out-of-Process runs Kestrel in a separate `dotnet.exe` process with IIS proxying over HTTP.

**Common Mistake:**
Forgetting `app.UseForwardedHeaders()` behind Nginx/IIS/ALB, causing `HttpContext.Connection.RemoteIpAddress` to always show `127.0.0.1` and OIDC redirect URIs to generate `http://` instead of `https://`.

---

### Q6. What is Scalability (Vertical vs. Horizontal) and Statelessness in web applications?
**Difficulty:** Beginner  
**Priority:** Must Know

**Interview Answer:**
**Scalability** is a system's ability to handle increased load without degrading performance. **Vertical Scaling (Scale Up)** means adding more CPU/RAM to a single server, which has a hardware ceiling. **Horizontal Scaling (Scale Out)** means adding more server instances behind a load balancer. Horizontal scaling requires **Statelessness**—meaning the server stores no user session data in its own RAM, so any instance can handle any request.

**Detailed Explanation:**
- **Vertical Scaling:** Upgrade Azure App Service from 2 vCPU / 4 GB RAM to 16 vCPU / 64 GB RAM. Easy (no code changes), but hits a physical/cost limit and leaves a single point of failure.
- **Horizontal Scaling:** Run 5 instances of your .NET Web API behind a Load Balancer. If instance #2 crashes, instances #1, #3, #4, #5 keep serving traffic.
- **Why Statelessness matters:** If you store user data in `HttpContext.Session` (In-Memory) or a static `Dictionary<string, Cart>` on Server 1, and the load balancer sends the user's next request to Server 2, that data is gone! To be stateless, store shared state externally in **Redis** (distributed cache) or **SQL Server**, or pass state in signed **JWTs/cookies**.

**Practical Example:**
In **PACE**, if appraisal submission traffic spikes 10x on the last day of the quarter, Kubernetes/App Service can auto-scale the .NET API pods from 2 to 10 because the APIs are stateless and share Redis + SQL Server.

**Follow-up Questions:**
1. *What are "Sticky Sessions" (Session Affinity), and why are they a last resort?*  
   **Answer:** Sticky sessions force the load balancer to route a user's requests to the same server instance. They hurt even load distribution and break if that instance restarts.
2. *How do you use distributed caching in .NET?*  
   **Answer:** Using `IDistributedCache` or `HybridCache` (.NET 9+) backed by Redis (`AddStackExchangeRedisCache`).

**Common Mistake:**
Using `IMemoryCache` for data that must be consistent across all horizontally scaled instances (e.g., user permissions or feature flags) without cache invalidation (like Redis Pub/Sub), leading to stale data on some instances.

---

## Level 2 – Intermediate

### Q7. What is a Modular Monolith, and why is it often better than Microservices for 2–3 YOE teams and mid-sized systems?
**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**
A **Modular Monolith** is a single deployable application divided internally into strictly isolated, business-aligned modules (e.g., `Appraisals`, `Employees`, `Notifications`), where modules communicate only through well-defined public contracts/interfaces or in-process events—never by directly querying each other's database tables. For 2–3 YOE teams and mid-sized enterprise apps, it delivers the clean boundaries of microservices *without* the distributed systems tax (network latency, eventual consistency, distributed tracing, and complex DevOps).

**Detailed Explanation:**
Teams often jump to microservices to get "clean boundaries," only to discover they traded code-level coupling for network-level chaos. A Modular Monolith gives you:
- **Strong Encapsulation:** Each module is its own class library (or namespace boundary) with `internal` domain entities and EF Core `DbContext` (or separate schemas like `appraisal.Goals`, `hr.Employees` in one SQL Server database).
- **Zero Network Overhead:** Cross-module calls happen in memory (via MediatR notifications or module interfaces) with ACID transactions.
- **Easy Future Extraction:** If one module (e.g., `Reporting`) truly needs independent scaling later, its boundaries are already clean enough to extract into a microservice.

**Practical Example:**
In an HR/Appraisal platform, `AppraisalModule` needs an employee's manager ID. Instead of `AppraisalModule` doing `JOIN hr.Employees` in SQL, it calls `IEmployeeModuleApi.GetManagerIdAsync(empId)`. If `Employees` moves to a separate service later, you only swap the implementation of `IEmployeeModuleApi` to an HTTP client.

**Follow-up Questions:**
1. *How do you enforce module boundaries in .NET so developers don't cheat?*  
   **Answer:** Make domain/EF entities `internal` inside each module assembly, expose only public contracts/DTOs, and write **Architecture Tests** using `NetArchTest` or `ArchUnitNET` in CI.
2. *Should modules share a single `DbContext` or have one `DbContext` per module?*  
   **Answer:** One `DbContext` per module (pointing to separate SQL schemas in the same database) is best—it prevents accidental cross-module joins.

**Common Mistake:**
Creating a "Modular Monolith" where every module references a shared `Core.Entities` project and queries the same tables—that's just a layered monolith in disguise.

---

### Q8. What is Microservices Architecture, and what are its main trade-offs?
**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**
**Microservices Architecture** structures an application as a collection of small, independently deployable services, each aligned to a specific business capability and owning its own private database ("Database per Service"). While it enables independent scaling, independent deployments, and team autonomy at scale, it introduces major trade-offs: network latency, partial failures, eventual consistency, distributed transactions, and heavy DevOps/observability overhead.

**Detailed Explanation:**
Key characteristics of true Microservices:
1. **Single Business Capability (Bounded Context):** e.g., `OrderService`, `PaymentService`, `InventoryService`.
2. **Database per Service:** No shared database! Services communicate via REST/gRPC (sync) or RabbitMQ/Kafka/Azure Service Bus (async).
3. **Independent Deployment:** Deploying `PaymentService` must not require redeploying `OrderService`.

#### Comparison Table: Monolith vs. Modular Monolith vs. Microservices

| Dimension | Traditional Monolith | Modular Monolith | Microservices |
| :--- | :--- | :--- | :--- |
| **Deployment Unit** | Single deployable | Single deployable | Many independent deployables |
| **Database** | Single shared DB | Single DB (separate schemas) | Database per service |
| **Inter-module Calls** | Direct in-memory | In-memory via contracts/events | Network (HTTP/gRPC/Broker) |
| **Transactions** | ACID (SQL Transaction) | ACID (SQL Transaction) | Eventual Consistency (Saga/Outbox) |
| **Scaling** | Whole app scales together | Whole app scales together | Per-service granular scaling |
| **Debugging / Ops** | Simple (`F5`, single log) | Simple (`F5`, single log) | Complex (OpenTelemetry, K8s, Docker) |
| **Best For** | Small apps, MVPs | Mid-to-large apps, 5–30 devs | Large orgs (50+ devs), extreme scale |

**Practical Example:**
An e-commerce giant like Amazon needs `CheckoutService` to scale 50x higher during a sale than `ReviewService`, and has 20 independent teams deploying daily—Microservices make sense there. A 10-person enterprise team building an internal portal does *not* need 12 microservices.

**Follow-up Questions:**
1. *Why can't microservices share a single database?*  
   **Answer:** Sharing a database creates tight schema coupling—one team's column rename breaks three other services, defeating independent deployment.
2. *What is the "Fallacies of Distributed Computing"?*  
   **Answer:** Assuming the network is reliable, latency is zero, and bandwidth is infinite. In microservices, any HTTP call can time out or fail, requiring retries, circuit breakers (Polly), and timeouts.

**Common Mistake:**
Splitting services by *technical layer* ("Auth Service", "Validation Service", "Database Service") instead of *business domain*, which creates chatty network calls for every single request.

---

### Q9. What is Clean Architecture, and what is the Dependency Rule?
**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**
**Clean Architecture** (popularized by Robert C. Martin) is an architectural pattern that puts the **Business Domain** at the center of the system and enforces the **Dependency Rule**: *source code dependencies must only point inward*. Outer layers (Presentation, Infrastructure) depend on inner layers (Application, Domain), but inner layers know **nothing** about databases, frameworks, or UI—achieved through **Dependency Inversion** (interfaces defined inside, implemented outside).

**Detailed Explanation:**
In traditional N-Tier (`UI -> BLL -> DAL -> DB`), business logic depends on the database. Clean Architecture flips that arrow using the **Dependency Inversion Principle (DIP)**:
- `Application` defines `IAppraisalRepository` or `IEmailSender`.
- `Infrastructure` implements `IAppraisalRepository` using EF Core and `IEmailSender` using SMTP/SendGrid.
- At runtime, ASP.NET Core's Dependency Injection (DI) container wires them together.

```text
+-------------------------------------------------------------------+
|  Presentation (Web API / Controllers / BFF)                       |
|    +-----------------------------------------------------------+  |
|    |  Infrastructure (EF Core, SQL Server, Redis, Email, Auth) |  |
|    |    +---------------------------------------------------+  |  |
|    |    |  Application (CQRS Commands/Queries, MediatR,     |  |  |
|    |    |               Interfaces, Validators, DTOs)       |  |  |
|    |    |    +-------------------------------------------+  |  |  |
|    |    |    |  Domain (Entities, Value Objects,         |  |  |  |
|    |    |    |          Domain Events, Enums, Rules)     |  |  |  |
|    |    |    +-------------------------------------------+  |  |  |
|    |    +---------------------------------------------------+  |  |
|    +-----------------------------------------------------------+  |
+-------------------------------------------------------------------+
   Dependencies ALWAYS point INWARD  --->  Domain has ZERO dependencies
```

#### Comparison Table: Layered (N-Tier) vs. Clean Architecture

| Aspect | Layered (N-Tier) Architecture | Clean Architecture |
| :--- | :--- | :--- |
| **Dependency Direction** | Top-down (`UI -> BLL -> DAL -> DB`) | Inward (`Presentation/Infra -> Application -> Domain`) |
| **Center of Gravity** | Database / DAL | Domain Model & Business Rules |
| **Framework Coupling** | BLL often coupled to EF Core / ORM | Domain & Application are ORM-agnostic |
| **Unit Testability** | Harder (mocking concrete DAL/EF) | Easy (mock `IAppDbContext`/Repo interfaces) |
| **Boilerplate / Learning Curve** | Low (fast for simple CRUD) | Medium–High (interfaces, DTOs, MediatR) |

**Practical Example:**
In **PACE**, the `Domain` and `Application` projects have zero NuGet references to `Microsoft.EntityFrameworkCore.SqlServer` or `Microsoft.AspNetCore.Mvc`. You can unit-test `CreateAppraisalGoalHandler` in milliseconds without spinning up SQL Server or IIS/Kestrel.

**Follow-up Questions:**
1. *Does Presentation depend on Infrastructure?*  
   **Answer:** Only at the **Composition Root** (`Program.cs`) to register DI services (`builder.Services.AddInfrastructure()`). Controllers themselves should only depend on Application (e.g., `ISender` from MediatR), never directly on `DbContext`.
2. *What is the Composition Root?*  
   **Answer:** The single entry point (`Program.cs` in .NET) where all concrete implementations from Infrastructure are wired to Application interfaces.

**Common Mistake:**
Putting `[Table("Goals")]` or `[MaxLength(100)]` EF Core Data Annotations inside `Domain` entities if you want a pure Domain—instead, use EF Core Fluent API (`IEntityTypeConfiguration<T>`) inside `Infrastructure`.

---

### Q10. How does Onion Architecture compare to Clean Architecture and Layered Architecture?
**Difficulty:** Intermediate  
**Priority:** Frequently Asked

**Interview Answer:**
**Onion Architecture** (coined by Jeffrey Palermo in 2008) and **Clean Architecture** (2012) share the exact same core idea: concentric rings where dependencies point inward toward the Domain, isolating business logic from databases and UI via Dependency Inversion. The main difference is naming and emphasis—Onion uses *Domain Model -> Domain Services -> Application Services -> Infrastructure/UI*, while Clean Architecture standardizes on *Domain -> Application -> Infrastructure -> Presentation* with explicit Use Cases/Interactors.

**Detailed Explanation:**
- **Layered (N-Tier):** Linear stack (`UI -> BLL -> DAL`). Database sits at the bottom, and everything above depends on it.
- **Onion Architecture:** Concentric circles. Core = Domain Entities + Domain Services; next ring = Application Services & Repository Interfaces; outer ring = UI, Infrastructure, Tests.
- **Clean Architecture:** Synthesizes Onion Architecture and Hexagonal Architecture (Ports & Adapters). It explicitly highlights **Use Cases** (Commands/Queries in `.NET` via MediatR) in the `Application` layer.

In modern .NET interviews, **Clean Architecture** and **Onion Architecture** are practically interchangeable in day-to-day implementation.

**Follow-up Questions:**
1. *What is Hexagonal Architecture (Ports & Adapters)?*  
   **Answer:** Another cousin of Clean/Onion Architecture. "Ports" are interfaces (`IAppraisalRepository`, `INotificationPort`), and "Adapters" are concrete implementations (EF Core SQL adapter, SendGrid adapter, REST Controller adapter).

**Common Mistake:**
Spending 10 minutes arguing about subtle differences between Onion and Clean in an interview—acknowledge they share the same Dependency Inversion core and focus on why inward dependencies matter.

---

### Q11. In a .NET Clean Architecture solution, what goes into the Domain, Application, Infrastructure, and Presentation layers?
**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**
In a standard 4-project .NET Clean Architecture solution:
1. **Domain:** Enterprise-wide business entities, Value Objects, Enums, Domain Exceptions, and Domain Events (zero external dependencies).
2. **Application:** Use cases (CQRS Commands/Queries & Handlers), DTOs, FluentValidation validators, MediatR `IPipelineBehavior`, and interfaces (`IApplicationDbContext`, `ICurrentUserService`).
3. **Infrastructure:** EF Core `DbContext`, entity configurations, migrations, SQL/Dapper queries, Redis, Email/Blob Storage clients, and Identity/JWT services.
4. **Presentation (Web API):** `Program.cs` (Composition Root), Controllers or Minimal APIs, Middleware (global exception handling), Swagger/OpenAPI, and API filters.

**Detailed Explanation:**
Here is a typical `.NET` folder layout:

```text
src/
├── Pace.Domain/                  (No project references)
│   ├── Entities/                 (AppraisalGoal.cs, Employee.cs)
│   ├── ValueObjects/             (Weightage.cs, DateRange.cs)
│   ├── Events/                   (GoalCreatedDomainEvent.cs)
│   └── Exceptions/               (DomainValidationException.cs)
├── Pace.Application/             (References: Domain)
│   ├── Common/Interfaces/        (IApplicationDbContext.cs, ICurrentUser.cs)
│   ├── Common/Behaviors/         (ValidationBehavior.cs, LoggingBehavior.cs)
│   └── Goals/Commands/CreateGoal/
│       ├── CreateAppraisalGoalCommand.cs
│       ├── CreateAppraisalGoalValidator.cs
│       └── CreateAppraisalGoalHandler.cs
├── Pace.Infrastructure/          (References: Application)
│   ├── Persistence/              (AppDbContext.cs, Configurations/, Migrations/)
│   ├── Services/                 (EmailService.cs, CurrentUserService.cs)
│   └── DependencyInjection.cs    (AddInfrastructure())
└── Pace.WebApi/                  (References: Application, Infrastructure [only in Program.cs])
    ├── Controllers/              (GoalsController.cs)
    ├── Middleware/               (ExceptionHandlingMiddleware.cs)
    └── Program.cs
```

**Code Example:**
```csharp
// Domain Layer: Rich Entity encapsulating business invariants
public class AppraisalGoal
{
    public Guid Id { get; private set; }
    public string Title { get; private set; } = string.Empty;
    public int Weightage { get; private set; }

    private AppraisalGoal() { } // For EF Core

    public static AppraisalGoal Create(string title, int weightage)
    {
        if (weightage is <= 0 or > 100)
            throw new DomainException("Weightage must be between 1 and 100.");
        return new AppraisalGoal { Id = Guid.NewGuid(), Title = title, Weightage = weightage };
    }
}
```

**Follow-up Questions:**
1. *Where should DTOs (Request/Response models) live?*  
   **Answer:** Use-case DTOs live in `Application` (e.g., `GoalSummaryDto`). If the API needs a specific HTTP wrapper or route-binding model, that can live in `Presentation`.
2. *Where does `GlobalExceptionHandler` (`IExceptionHandler` in .NET 8/9) live?*  
   **Answer:** In `Presentation` (Web API), because translating a `NotFoundException` or `ValidationException` into `HTTP 404` or `HTTP 400 ProblemDetails` is an HTTP concern.

**Common Mistake:**
Creating **Anemic Domain Models**—entities with only public `{ get; set; }` properties and zero behavior—while dumping all business rules into huge Application service classes.

---

### Q12. What is CQRS (Command Query Responsibility Segregation), and how does it differ from traditional CRUD?
**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**
**CQRS** is a pattern that separates **Reads (Queries)** from **Writes (Commands)** into distinct models and code paths. A **Command** mutates state and returns nothing (or just an ID/success result), whereas a **Query** returns data and never mutates state. Unlike traditional **CRUD**, where one `Service` and one `Entity` model handle both reads and writes, CQRS lets you optimize reads (e.g., lightweight SQL/Dapper projections with `AsNoTracking()`) independently from writes (rich Domain entities with validation and transactions).

**Detailed Explanation:**
In typical enterprise apps, reads and writes are asymmetrical:
- Reads are frequent, need flattened DTOs joining 5 tables, and require no domain logic.
- Writes are less frequent, complex, and need strict validation, domain invariants, and auditing.

#### Comparison Table: CQRS vs. Traditional CRUD

| Aspect | Traditional CRUD | CQRS |
| :--- | :--- | :--- |
| **Model** | Single model for both reads & writes | Separate Command (write) & Query (read) models |
| **Service Structure** | `IGoalService` (Get, Create, Update, Delete) | Focused `CreateGoalHandler`, `GetGoalsQueryHandler` |
| **Read Optimization** | Often loads full EF entities + tracking | Can use `AsNoTracking()`, Dapper, or SQL Views |
| **Complexity** | Low (great for simple tables) | Medium (more files/classes per feature) |
| **Scalability** | Read/Write share same DB path | Can scale reads & writes independently |

**Practical Example:**
In **PACE**, `GetAppraisalDashboardQuery` joins Employee, Manager, and Goal tables into a read-only summary DTO using `AsNoTracking()` (or Dapper) for sub-50ms speed, while `CreateAppraisalGoalCommand` loads the `AppraisalCycle` aggregate with EF Core change tracking to enforce weightage rules.

**Follow-up Questions:**
1. *Do you need two separate databases to use CQRS?*  
   **Answer:** No! Most .NET apps start with **CQRS over a single SQL Server database** (logical separation in code), and only add a read replica or separate read store if read traffic demands it.
2. *What is CQS (Command Query Separation)?*  
   **Answer:** Coined by Bertrand Meyer—at the *method* level, a method should either change state or return data, not both. CQRS scales that idea to *models/architecture*.

**Common Mistake:**
Thinking `CreateGoalCommand` cannot return the newly created `Guid` ID. Returning an identifier or `Result<Guid>` from a Command is completely practical and standard in REST APIs (`201 Created`).

---

### Q13. How does MediatR implement CQRS in .NET, and what is `IPipelineBehavior`?
**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**
**MediatR** is an in-process Mediator library for .NET that decouples the sender of a request (Controller) from its handler (`IRequestHandler<TRequest, TResponse>`). Controllers simply call `_sender.Send(command)` without injecting 10 different services. **`IPipelineBehavior<TRequest, TResponse>`** acts like middleware *around* MediatR handlers, allowing you to cleanly implement cross-cutting concerns—such as FluentValidation, structured logging, performance timing, and caching—in one place.

**Detailed Explanation:**
How MediatR executes a request:
`Controller -> ISender.Send(Command) -> LoggingBehavior -> ValidationBehavior -> CreateAppraisalGoalHandler`

**Code Example:**
```csharp
// 1. Command & Handler
public record CreateAppraisalGoalCommand(Guid EmployeeId, string Title, int Weightage) 
    : IRequest<Guid>;

public class CreateAppraisalGoalHandler(IApplicationDbContext db) 
    : IRequestHandler<CreateAppraisalGoalCommand, Guid>
{
    public async Task<Guid> Handle(CreateAppraisalGoalCommand req, CancellationToken ct)
    {
        var goal = AppraisalGoal.Create(req.Title, req.Weightage);
        db.AppraisalGoals.Add(goal);
        await db.SaveChangesAsync(ct);
        return goal.Id;
    }
}

// 2. IPipelineBehavior for Automatic Validation
public class ValidationBehavior<TRequest, TResponse>(
    IEnumerable<IValidator<TRequest>> validators)
    : IPipelineBehavior<TRequest, TResponse> where TRequest : notnull
{
    public async Task<TResponse> Handle(
        TRequest request, RequestHandlerDelegate<TResponse> next, CancellationToken ct)
    {
        if (validators.Any())
        {
            var context = new ValidationContext<TRequest>(request);
            var failures = (await Task.WhenAll(validators.Select(v => v.ValidateAsync(context, ct))))
                .SelectMany(r => r.Errors).Where(f => f != null).ToList();

            if (failures.Count != 0) throw new ValidationException(failures);
        }
        return await next(); // Proceed to next behavior or Handler
    }
}
```

**Follow-up Questions:**
1. *What is the difference between `ISender.Send()` and `IPublisher.Publish()` in MediatR?*  
   **Answer:** `Send()` dispatches a `IRequest` to **exactly one** handler (1-to-1). `Publish()` broadcasts an `INotification` to **zero or more** handlers (1-to-many, great for Domain Events).
2. *In what order do `IPipelineBehavior`s execute?*  
   **Answer:** In the order they are registered in DI (`Program.cs` / `DependencyInjection.cs`). Register `LoggingBehavior` first so it wraps `ValidationBehavior`, which wraps the Handler.

**Common Mistake:**
Calling `mediator.Send()` from *inside* another MediatR handler. That creates hidden nested pipelines and confuses transactions—instead, extract shared logic into a Domain Service or helper class.

---

### Q14. What is a Backend for Frontend (BFF), and why does it exist for SPAs?
**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**
A **Backend for Frontend (BFF)** is a dedicated server-side layer tailored specifically for a single frontend client (like an Angular/React SPA or a Mobile App). In modern **SPA + OIDC (OAuth 2.0)** architectures, the BFF exists primarily for two reasons: **1) Security**—it keeps OAuth access/refresh tokens safely on the server and issues an `HttpOnly, Secure, SameSite` cookie to the browser so JavaScript can never steal tokens via XSS; and **2) Payload Aggregation/Shaping**—it combines multiple downstream API calls into one tailored response for the UI.

**Detailed Explanation:**
Why browsers shouldn't hold JWTs directly:
- Historically, SPAs used OAuth Implicit Flow or stored JWTs in `localStorage`/`sessionStorage`. Any XSS vulnerability or compromised third-party npm package could read `localStorage` and exfiltrate the user's token.
- With the **BFF Pattern** (recommended by the IETF OAuth 2.0 for Browser-Based Apps spec):
  1. User logs in via OIDC (Keycloak / Azure Entra ID / Auth0).
  2. The **BFF** completes the Authorization Code + PKCE exchange and stores `access_token` + `refresh_token` in server-side session/Redis (or encrypted cookie).
  3. The browser only receives an encrypted **`HttpOnly` cookie** (inaccessible to `document.cookie` / JS).
  4. When the SPA calls `/bff/api/goals`, the BFF validates the cookie, attaches `Authorization: Bearer <access_token>`, and forwards the request to the API Gateway / Backend API.

**Practical Example:**
In **PACE**, the Angular/React SPA talks *only* to the .NET BFF on the same origin. When the dashboard loads, instead of the browser making 4 separate calls (user profile, appraisal cycle, goals, notifications), the BFF can aggregate them and handle token refresh silently without exposing tokens to the browser.

**Follow-up Questions:**
1. *If the BFF uses cookies, isn't it vulnerable to CSRF (Cross-Site Request Forgery)?*  
   **Answer:** Yes, cookies are sent automatically by browsers. You mitigate CSRF by setting `SameSite=Lax` (or `Strict`) on the cookie and requiring an anti-forgery header (e.g., `X-CSRF: 1` or Antiforgery token) on state-changing requests.
2. *Can YARP be used to build a BFF in .NET?*  
   **Answer:** Yes! ASP.NET Core + YARP + `Microsoft.AspNetCore.Authentication.OpenIdConnect` (or Duende.BFF) is the standard way to build a lightweight .NET BFF.

**Common Mistake:**
Thinking a BFF is just another name for an API Gateway. A BFF is *client-specific* and handles browser cookie/OIDC sessions; an API Gateway is *backend-facing* and routes traffic across services.

---

### Q15. What is an API Gateway (YARP, Ocelot), and how does it differ from a BFF and a Reverse Proxy?
**Difficulty:** Intermediate  
**Priority:** Must Know

**Interview Answer:**
An **API Gateway** is a single entry point for backend APIs that handles cross-cutting infrastructure concerns—**routing, rate limiting, JWT authentication offloading, SSL termination, and request/response transformation**—before forwarding requests to downstream services. In .NET, **YARP** (Yet Another Reverse Proxy, built by Microsoft) and **Ocelot** are the two most common API Gateways. Unlike a BFF (which is tailored to one UI and manages browser cookies/OIDC), an API Gateway serves *all* clients/BFFs and sits in front of backend APIs.

**Detailed Explanation:**
- **Reverse Proxy (Nginx/IIS):** Low-level HTTP forwarding, TLS termination, static caching.
- **API Gateway (YARP/Ocelot):** A reverse proxy *plus* API-aware features: route-based rate limiting, JWT validation, claims transformation, API versioning, circuit breaking.
- **BFF:** Client-specific layer sitting *in front* of the API Gateway (or directly in front of APIs) to handle browser security (OIDC + `HttpOnly` cookies) and UI-specific payload aggregation.

#### Comparison Table: BFF vs. API Gateway

| Feature | Backend for Frontend (BFF) | API Gateway (YARP / Ocelot) |
| :--- | :--- | :--- |
| **Primary Audience** | One specific frontend (e.g., Web SPA) | All consumers (BFFs, Mobile, 3rd-party) |
| **Auth Mechanism** | OIDC login flow + `HttpOnly` Cookies | Validates Bearer JWTs / API Keys |
| **Payload Shaping** | Yes (aggregates/shapes for UI screens) | Minimal (mostly pass-through / headers) |
| **Statefulness** | Often stores session/tokens (Cookie/Redis) | Stateless |
| **Example in .NET** | ASP.NET Core + OIDC + YARP/Duende.BFF | YARP, Ocelot, Azure APIM, Kong |

**Practical Example:**
In **PACE**, the flow is `SPA -> BFF -> API Gateway -> Backend APIs`. The BFF converts the browser's cookie into a Bearer JWT; the **API Gateway (YARP/Ocelot)** validates the JWT signature, enforces rate limiting (`100 req/min`), and routes `/api/appraisals/**` to the Appraisal API.

**Follow-up Questions:**
1. *Why do teams prefer YARP over Ocelot in .NET 8/9/10?*  
   **Answer:** YARP is officially maintained by Microsoft, built natively on ASP.NET Core's middleware pipeline, significantly faster, and supports .NET's built-in `RateLimiter` and `HttpClientFactory` out of the box. Ocelot has slower release cycles and older architecture.

**Common Mistake:**
Putting heavy business logic or database queries inside the API Gateway. An API Gateway should stay thin—routing, auth, and rate limiting only—otherwise it becomes a single bottleneck.

---

## Level 3 – Experienced (2–3 Years)

### Q16. Trace an end-to-end `CreateAppraisalGoal` request through `SPA -> BFF -> API Gateway -> API Controller -> MediatR -> Handler -> Domain/EF Core -> SQL Server`.
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know

**Interview Answer:**
When a user submits a new appraisal goal in the **SPA**, the browser sends a `POST` with an `HttpOnly` session cookie to the **BFF**. The BFF validates the cookie/CSRF header, retrieves the user's OIDC Bearer token, and forwards the request to the **API Gateway**. The Gateway applies rate limiting, validates the JWT, and routes to the **API Controller**, which dispatches a `CreateAppraisalGoalCommand` via **MediatR**. MediatR runs logging/validation **PipelineBehaviors**, invokes the **Handler**, which creates a **Domain** entity, persists it via **EF Core** to **SQL Server**, and returns `201 Created`.

**Detailed Explanation & Flow Diagram:**

```mermaid
sequenceDiagram
    autonumber
    participant SPA as SPA (Angular/React)
    participant BFF as BFF (.NET + OIDC Cookie)
    participant GW as API Gateway (YARP/Ocelot)
    participant API as Web API (Controller)
    participant MED as MediatR Pipeline
    participant DOM as Handler & Domain
    participant DB as EF Core + SQL Server

    SPA->>BFF: POST /bff/api/goals (HttpOnly Cookie + X-CSRF)
    BFF->>BFF: Validate Cookie, attach Bearer JWT
    BFF->>GW: POST /api/goals (Authorization: Bearer JWT)
    GW->>GW: Rate Limit + Validate JWT Signature
    GW->>API: Forward POST /api/goals
    API->>MED: _sender.Send(CreateAppraisalGoalCommand)
    MED->>MED: LoggingBehavior -> ValidationBehavior (FluentValidation)
    MED->>DOM: CreateAppraisalGoalHandler.Handle()
    DOM->>DOM: AppraisalGoal.Create() (Enforce Domain Rules)
    DOM->>DB: db.Goals.Add(goal) + SaveChangesAsync()
    DB-->>DOM: Committed (1 row inserted)
    DOM-->>API: Return Guid goalId
    API-->>GW: 201 Created
    GW-->>BFF: 201 Created
    BFF-->>SPA: 201 Created (No tokens exposed to browser)
```

**Step-by-Step Breakdown:**
1. **SPA:** Form submits `{ title: "Learn .NET 9", weightage: 25 }` via `fetch`/`HttpClient` with `withCredentials: true`.
2. **BFF:** Authenticates the `HttpOnly` cookie, checks `X-CSRF` header, refreshes the OIDC access token if expired, and proxies to the Gateway with `Authorization: Bearer <token>`.
3. **API Gateway:** Checks IP/User rate limit, validates JWT signature/issuer/audience, and routes `/api/goals` to the Appraisal API cluster.
4. **API Controller:** Model-binds JSON to `CreateAppraisalGoalCommand`, enriches `EmployeeId` from `HttpContext.User` claims (never trust client-sent `EmployeeId`!), and calls `await _sender.Send(command, ct)`.
5. **MediatR Pipeline:** `LoggingBehavior` logs request start; `ValidationBehavior` runs `CreateAppraisalGoalValidator` (throws `ValidationException` -> `400 ProblemDetails` if invalid).
6. **Handler & Domain:** `CreateAppraisalGoalHandler` calls `AppraisalGoal.Create(...)` which enforces domain invariants (e.g., weightage > 0 and <= 100).
7. **EF Core & SQL Server:** `db.AppraisalGoals.Add(goal)` + `await db.SaveChangesAsync(ct)` generates parameterized `INSERT INTO AppraisalGoals ...` and commits.

**Common Mistake:**
Trusting `EmployeeId` from the JSON request body instead of reading the authenticated user's `sub` / `emp_id` claim from the validated JWT on the server (an IDOR security vulnerability).

---

### Q17. How do you implement CQRS with a Single Database vs. Separate Read/Write Databases (and Read Replicas) in .NET and EF Core?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know

**Interview Answer:**
In 90% of enterprise .NET systems, you implement **CQRS with a Single SQL Server Database**: Commands use EF Core with change tracking and Domain entities, while Queries use `AsNoTracking()` projections (`Select`) or **Dapper** for fast, flat reads against the same DB. When read traffic scales heavily, you evolve to **Separate Read/Write Databases**—either using **SQL Server Read Replicas** (routing Query handlers to a read-only connection string) or **Eventual Consistency** (publishing events via Outbox to sync a denormalized read store like Elasticsearch or Redis).

**Detailed Explanation:**
- **Stage 1 — Single DB (Logical CQRS):**
  - **Write side:** `IApplicationDbContext` (EF Core with tracking, Rich Domain Entities, `SaveChangesAsync`).
  - **Read side:** `IReadDbConnection` (Dapper SQL or EF Core `AsNoTracking().Select(x => new GoalDto(...))`). Zero sync lag, strong consistency.
- **Stage 2 — Read Replica (Physical Separation, Same Schema):**
  - Register two connection strings: `WriteConnection` and `ReadOnlyConnection` (`ApplicationIntent=ReadOnly` in SQL Server AlwaysOn).
  - Query handlers inject `IReadOnlyDbContext` or `IDbConnection` pointing to the replica. Minor replication lag (milliseconds).
- **Stage 3 — Separate Read Store (Polyglot CQRS):**
  - Write DB = SQL Server (normalized). Read DB = MongoDB / Elasticsearch / Redis (denormalized views).
  - Synced asynchronously via Domain Events + Transactional Outbox + Message Broker.

**Code Example:**
```csharp
// Query Handler optimized with EF Core AsNoTracking + Projection (Single or Read-Replica DB)
public class GetMyGoalsHandler(IReadOnlyDbContext readDb) 
    : IRequestHandler<GetMyGoalsQuery, List<GoalSummaryDto>>
{
    public async Task<List<GoalSummaryDto>> Handle(GetMyGoalsQuery req, CancellationToken ct)
    {
        return await readDb.AppraisalGoals
            .AsNoTracking()
            .Where(g => g.EmployeeId == req.EmployeeId && g.CycleYear == req.Year)
            .Select(g => new GoalSummaryDto(g.Id, g.Title, g.Weightage, g.Status))
            .ToListAsync(ct);
    }
}
```

**Follow-up Questions:**
1. *What happens if a user creates a goal and immediately redirects to the list page when using a Read Replica?*  
   **Answer:** Due to replication lag (e.g., 50ms), the new goal might not appear yet ("read-your-own-writes" issue). You can return the created DTO directly from the Command/UI state, or temporarily route that user's read to the primary DB.

**Common Mistake:**
Jumping straight to MongoDB/Kafka for a separate read database on a small CRUD app, creating eventual consistency bugs and operational nightmares when `AsNoTracking()` + SQL indexes would have solved it in 5 minutes.

---

### Q18. How do you handle Distributed Transactions in Microservices using the Saga Pattern and Transactional Outbox Pattern?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked

**Interview Answer:**
Because microservices each own their own database, you cannot use a traditional SQL `BEGIN TRANSACTION` across two services (and Two-Phase Commit / 2PC doesn't scale). Instead, you use the **Saga Pattern**—a sequence of local transactions where each step publishes an event to trigger the next, and if a step fails, **compensating transactions** undo previous steps. To guarantee a service doesn't crash between saving to its DB and publishing to RabbitMQ/Kafka, you use the **Transactional Outbox Pattern**.

**Detailed Explanation:**
1. **The Dual-Write Problem:** If `OrderService` saves an order to SQL Server and then crashes *before* calling `bus.Publish(OrderCreated)`, `InventoryService` never knows!
2. **Transactional Outbox Pattern:**
   - Inside **one local SQL transaction**, `OrderService` inserts into `Orders` **AND** inserts the event JSON into an `OutboxMessages` table.
   - A background worker (`IHostedService` / Quartz / Debezium) polls `OutboxMessages` (where `ProcessedAt IS NULL`), publishes the message to the broker (at-least-once delivery), and marks it processed.
   - Consumers must be **idempotent** (handling duplicate messages safely using an `Inbox` / `ProcessedMessageId` table).
3. **Saga Pattern (Choreography vs. Orchestration):**
   - **Choreography:** Services react to each other's events (`OrderCreated` -> `InventoryReserved` -> `PaymentCharged`). Simple for 2–3 steps, hard to trace for 10 steps.
   - **Orchestration:** A central coordinator (e.g., MassTransit State Machine) tells each service what to do and triggers compensating actions (e.g., `ReleaseInventory`, `CancelOrder`) on failure.

**Practical Example:**
When an employee's final appraisal is approved in a distributed HR system: `AppraisalService` saves the approval + writes `AppraisalApproved` to its `OutboxMessages` table atomically. A background worker publishes it to RabbitMQ, and `PayrollService` calculates the bonus idempotently.

**Follow-up Questions:**
1. *Why do consumers need to be idempotent with the Outbox pattern?*  
   **Answer:** Outbox guarantees **at-least-once** delivery—if the worker publishes to RabbitMQ and crashes before updating `ProcessedAt`, it will publish the same event again on restart.

**Common Mistake:**
Wrapping `SaveChangesAsync()` and `await _publishEndpoint.Publish()` in a `TransactionScope` expecting SQL Server and RabbitMQ to participate in an atomic distributed transaction—they don't!

---

### Q19. How do you use YARP (Yet Another Reverse Proxy) in .NET 9/10 for routing, rate limiting, and auth offloading?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked

**Interview Answer:**
**YARP** is a customizable, high-performance reverse proxy library built by Microsoft directly on ASP.NET Core. You install `Yarp.ReverseProxy`, define `Routes` and `Clusters` in `appsettings.json` (or code), and plug standard ASP.NET Core middleware—like `UseRateLimiter()`, `UseAuthentication()`, and `UseAuthorization()`—right into the proxy pipeline. This lets the gateway offload JWT validation and rate limiting before requests ever hit downstream microservices.

**Detailed Explanation:**
Because YARP *is* an ASP.NET Core app, you don't learn a proprietary config language like Nginx/Kong. You can attach `.NET 8/9` built-in Fixed Window / Token Bucket rate limiters per route, validate Entra ID / Keycloak JWTs, and even strip or add headers (`Transforms`) before forwarding.

**Code Example:**
```csharp
// Program.cs of the API Gateway
var builder = WebApplication.CreateBuilder(args);

builder.Services.AddAuthentication().AddJwtBearer();
builder.Services.AddAuthorization(o => 
    o.AddPolicy("Authenticated", p => p.RequireAuthenticatedUser()));

builder.Services.AddRateLimiter(o => o.AddFixedWindowLimiter("api-limit", opt =>
{
    opt.PermitLimit = 100;
    opt.Window = TimeSpan.FromMinutes(1);
}));

builder.Services.AddReverseProxy()
    .LoadFromConfig(builder.Configuration.GetSection("ReverseProxy"));

var app = builder.Build();
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();
app.MapReverseProxy();
app.Run();
```
```json
// appsettings.json (Routes & Clusters)
"ReverseProxy": {
  "Routes": {
    "appraisals-route": {
      "ClusterId": "appraisals-cluster",
      "AuthorizationPolicy": "Authenticated",
      "RateLimiterPolicy": "api-limit",
      "Match": { "Path": "/api/appraisals/{**catch-all}" }
    }
  },
  "Clusters": {
    "appraisals-cluster": {
      "Destinations": {
        "d1": { "Address": "https://appraisals-api:5001/" }
      }
    }
  }
}
```

**Follow-up Questions:**
1. *How does YARP handle load balancing across multiple destination instances?*  
   **Answer:** Configure `LoadBalancingPolicy` on the cluster (`RoundRobin`, `LeastRequests`, `PowerOfTwoChoices`, or `Random`) plus active/passive health checks.

**Common Mistake:**
Registering `app.MapReverseProxy()` *before* `app.UseAuthentication()` and `app.UseRateLimiter()`, which bypasses security and rate limiting completely.

---

### Q20. How do you design for Maintainability and Testability in Clean Architecture without over-engineering?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know

**Interview Answer:**
Maintainability means a new developer can understand and safely modify a feature in minutes; testability means business rules can be verified with fast unit tests and realistic integration tests. To avoid over-engineering in .NET Clean Architecture, **organize by Feature (Vertical Slices)** inside the `Application` layer rather than giant `Services/` folders, **skip generic `IRepository<T>` wrappers** around `DbContext` when `IApplicationDbContext` suffices, and **keep mapping simple** (explicit `Select` projections or Mapperly instead of complex AutoMapper profiles).

**Detailed Explanation:**
Practical rules for 2–3 YOE teams:
1. **Feature Folders (Vertical Slice inside Clean Architecture):** Put `CreateGoalCommand`, `CreateGoalValidator`, and `CreateGoalHandler` in `Goals/Commands/CreateGoal/` so you don't jump across 5 folders to change one feature.
2. **Test Pyramid:**
   - **Unit Tests (xUnit/NUnit):** Test Domain entities (`AppraisalGoal.Create`) and Validators with zero mocks.
   - **Integration Tests (`WebApplicationFactory<Program>` + Testcontainers):** Spin up real SQL Server in Docker to test the full `HTTP -> MediatR -> EF Core -> SQL` pipeline.
3. **Avoid Unnecessary Abstractions:** Don't create `IAppraisalService` if MediatR `IRequestHandler` already decouples the controller.

**Practical Example:**
In **PACE**, using `WebApplicationFactory` with **Testcontainers (MSSQL)** catches real EF Core LINQ translation errors and SQL constraint bugs that in-memory EF Core (`UseInMemoryDatabase`) completely misses.

**Follow-up Questions:**
1. *Why is EF Core's `UseInMemoryDatabase()` discouraged for integration testing?*  
   **Answer:** It doesn't enforce foreign keys, unique indexes, SQL transactions, or raw SQL/Dapper queries—giving false confidence. Use **Testcontainers** with real SQL Server instead.

**Common Mistake:**
Creating 15 interfaces that each have only one implementation and will never be swapped (e.g., `IDateTimeProvider` when .NET 8+ has built-in `TimeProvider.System`).

---

### Q21. How do you evaluate Architecture Trade-offs (CAP Theorem, Latency vs. Consistency, Coupling vs. Duplication) in system design interviews?
**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked

**Interview Answer:**
Every architectural decision is a trade-off, not a "best practice." In interviews, I evaluate trade-offs along three axes: **1) Consistency vs. Availability/Latency** (CAP Theorem—financial/appraisal submissions need strong consistency, whereas dashboards/notifications can tolerate eventual consistency), **2) Coupling vs. Duplication** (microservices duplicate some DTOs/data to avoid tight coupling), and **3) Simplicity vs. Scale** (start with Modular Monolith + CQRS, extract services only when team size or scaling bottlenecks justify the operational cost).

**Detailed Explanation:**
- **CAP Theorem:** During a network **Partition (P)**, a distributed data store must choose between **Consistency (C)** (every read gets the latest write, or errors) and **Availability (A)** (every request gets a non-error response, possibly slightly stale).
- **PACELC Extension:** Even when there is *no* network partition (`Else`), you trade off **Latency (L)** vs. **Consistency (C)** (e.g., synchronous replication to a secondary DB adds latency; async replication risks brief staleness).
- **Coupling vs. Duplication:** Sharing a common library of 20 models across 5 microservices creates "release coupling." Duplicating a small 3-field `EmployeeSummaryDto` in each service keeps them independent.

**Practical Example:**
When designing a notification feed vs. a payment/appraisal lock: for notifications, **Availability + Low Latency** wins (Redis cache, eventual consistency). For locking final appraisal ratings, **Consistency** wins (SQL Server ACID transaction with optimistic concurrency `RowVersion`).

**Follow-up Questions:**
1. *How do you handle concurrent updates to the same record in EF Core?*  
   **Answer:** **Optimistic Concurrency** using a `[Timestamp]` (`byte[] RowVersion`) column in SQL Server; EF Core includes `WHERE RowVersion = @p` and throws `DbUpdateConcurrencyException` if someone else modified it first.

**Common Mistake:**
Giving absolute answers like "Always use Microservices" or "Never duplicate code." Senior interviewers look for *"It depends on X, and here is the trade-off..."*

---

## Level 4 – Tricky and Follow-up Questions

### Q22. If Clean Architecture uses Dependency Inversion so `Application` defines `IRepository` and `Infrastructure` implements it, why do people say EF Core's `DbContext` is already a Unit of Work & Repository—should you wrap it or use `IAppDbContext` directly?
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know

**Interview Answer:**
EF Core's `DbContext` *is* already an implementation of the **Unit of Work** pattern, and each `DbSet<T>` *is* a **Repository**. Wrapping `DbContext` in a generic `IRepository<T>` (with `GetAll()`, `Add()`, `Update()`) is usually an **anti-pattern** because it hides EF Core's best features (like `.Select()` projections, `Include()`, `AsNoTracking()`, and `ExecuteUpdateAsync()`). Instead, in .NET Clean Architecture, define a lightweight **`IApplicationDbContext`** interface in `Application` exposing `DbSet<T>` properties and `SaveChangesAsync()`, and implement it with `AppDbContext` in `Infrastructure`.

**Detailed Explanation:**
- **Why `IRepository<T>` hurts:** Developers either expose `IQueryable<T>` from `IRepository<T>` (which leaks EF Core specifics anyway!) or return `IEnumerable<T>` (which loads entire tables into memory before filtering!).
- **Why `IApplicationDbContext` works:** `Application` only depends on `Microsoft.EntityFrameworkCore` abstractions (`DbSet<T>`), while `Infrastructure` holds the SQL Server provider, migrations, and connection strings. If you have complex domain-specific queries, use **Specification Pattern** or focused query handlers (Dapper).

**Code Example:**
```csharp
// Application Layer
public interface IApplicationDbContext
{
    DbSet<AppraisalGoal> AppraisalGoals { get; }
    Task<int> SaveChangesAsync(CancellationToken ct = default);
}

// Infrastructure Layer
public class AppDbContext(DbContextOptions<AppDbContext> options) 
    : DbContext(options), IApplicationDbContext
{
    public DbSet<AppraisalGoal> AppraisalGoals => Set<AppraisalGoal>();
}
```

**Follow-up Questions:**
1. *Wait—doesn't referencing `DbSet<T>` in `Application` violate "zero EF Core in Application"?*  
   **Answer:** Purists say yes; pragmatists in .NET recognize `Microsoft.EntityFrameworkCore` (the abstraction package, not `SqlServer`) is as standard as `System.Linq`. If strict persistence ignorance is required, use **Domain-specific Repositories** (`IAppraisalRepository` with methods like `GetByCycleAsync`) rather than generic `IRepository<T>`.

**Common Mistake:**
Writing `IRepository<T>` with `Task<IEnumerable<T>> GetAllAsync()` and then calling `.Where(...)` in the handler—accidentally pulling 100,000 rows from SQL Server into C# memory!

---

### Q23. Can MediatR become an anti-pattern? When does MediatR hurt readability or performance, and what are the alternatives?
**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked

**Interview Answer:**
Yes, **MediatR** can become an anti-pattern when overused. Its biggest drawbacks are **indirection** (pressing `F12` "Go to Definition" on `_sender.Send(cmd)` takes you to MediatR's interface, not the handler), **hidden execution order** when chaining `INotification` events, and **slight reflection/DI overhead** on ultra-high-throughput endpoints. For simple CRUD endpoints, **Minimal APIs + direct Handler/Service injection** (or **Wolverine** / **Vertical Slice Endpoints** like FastEndpoints) are cleaner and faster.

**Detailed Explanation:**
- **When MediatR shines:** Complex enterprise apps with 50+ use cases that heavily benefit from `IPipelineBehavior` (centralized validation, logging, authorization, caching) and decoupled Domain Events.
- **When MediatR hurts:**
  - Small 5-endpoint APIs where it's pure boilerplate.
  - Developers calling `_sender.Send()` inside handlers (nested Mediator calls).
  - Relying on `INotification` when you actually need guaranteed transactional/background execution (MediatR notifications run in-process and synchronously/sequentially by default; if the HTTP request aborts, handlers may fail mid-way).

**Follow-up Questions:**
1. *What happens if one `INotificationHandler` throws an exception?*  
   **Answer:** By default, MediatR stops and bubbles the exception up, meaning subsequent notification handlers won't run—unless you configure a custom `INotificationPublisher` (like `TaskWhenAllPublisher`).

**Common Mistake:**
Assuming `await _mediator.Publish(new GoalCreatedEvent())` runs in a background queue like RabbitMQ. It runs **in-memory in the same HTTP request**!

---

### Q24. In a `SPA -> BFF -> API Gateway` setup, if the BFF already holds the OIDC tokens in an `HttpOnly` cookie, how does authentication/authorization work between BFF, Gateway, and downstream Microservices/APIs?
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know

**Interview Answer:**
The **BFF** acts as the **Token Bridge** (Confidential OAuth Client). Between the **Browser (SPA) and BFF**, authentication uses an **`HttpOnly, Secure, SameSite` Cookie**. The BFF decrypts/looks up the user's OIDC `access_token` (JWT) and attaches it as an `Authorization: Bearer <jwt>` header when calling the **API Gateway**. The Gateway validates the JWT signature and forwards it (or exchanges it via OAuth Token Exchange) to downstream **APIs**, which enforce fine-grained `[Authorize]` policies/claims.

**Detailed Explanation:**
Why keep JWTs between BFF -> Gateway -> APIs?
- **Zero Trust / Defense in Depth:** Even if an internal service is reached directly inside the cluster, it still requires a valid signed JWT—not just trusting a custom `X-User-Id` header that could be spoofed.
- **Gateway vs. Downstream API Auth:**
  - **Gateway** checks: Is the JWT valid, unexpired, and issued by our OIDC provider (Keycloak/Entra ID)? (Fast rejection at the edge).
  - **Downstream API** checks: Does this user have the `Appraisal.Write` role/scope, and do they own this specific resource?

**Follow-up Questions:**
1. *What if the `access_token` expires while the user is actively using the SPA?*  
   **Answer:** Because the BFF also holds the `refresh_token` safely on the server, the BFF intercepts the `401` (or checks expiry beforehand), silently refreshes the `access_token` with the OIDC provider, updates the session, and retries the API call—the SPA never even notices!

**Common Mistake:**
Passing the `HttpOnly` cookie all the way to downstream microservices. Downstream APIs should be stateless Bearer-JWT consumers, decoupled from browser cookies.

---

### Q25. You have a Monolith hitting database CPU limits at peak hours. Your manager says "Let's rewrite it into Microservices." How do you respond?
**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know

**Interview Answer:**
I would push back respectfully with data: **rewriting into Microservices will not fix a database CPU bottleneck**—if anything, distributed calls and eventual consistency will add latency while the same heavy SQL queries still run. First, I'd profile SQL Server (Query Store / Execution Plans) to fix missing indexes, N+1 EF Core queries, and `AsNoTracking()` gaps; second, I'd add **Redis caching** and **CQRS Read Replicas**; and only if a specific heavy module (like Reporting/PDF generation) needs independent compute scaling would I extract *just that module* using the **Strangler Fig Pattern**.

**Detailed Explanation:**
Why "rewrite to Microservices" is a classic trap here:
1. **80% of DB CPU issues** in .NET apps come from missing SQL indexes, N+1 queries in EF Core, loading full entities instead of projections, or lack of caching.
2. **Read Replicas + Redis** solve read scaling in days, whereas a microservices rewrite takes 6–18 months.
3. **Strangler Fig Pattern:** If extraction *is* needed later, route one specific path (e.g., `/api/reports/*`) at the **YARP API Gateway** to a new standalone service while the rest of the monolith keeps running uninterrupted.

**Follow-up Questions:**
1. *What is the Strangler Fig Pattern?*  
   **Answer:** Incrementally migrating a legacy/monolithic system by putting an API Gateway/Reverse Proxy in front and routing one feature at a time to new services until the old monolith can be retired.

**Common Mistake:**
Agreeing to a "Big Bang Rewrite" into microservices—big bang rewrites almost always run over budget and recreate the same database bottlenecks in a distributed form.

---

## Quick Revision Cheat Sheet

### 1. Architecture Styles at a Glance
- **Monolith:** 1 deployable, 1 DB. Best for small teams/MVPs. Simple ACID transactions.
- **Modular Monolith:** 1 deployable, strict internal module boundaries (separate schemas/contracts). **Best sweet spot for 2–3 YOE teams.**
- **Microservices:** Many independent deployables, **Database per Service**, async messaging (Saga + Outbox). Use only when team autonomy or independent scaling justifies the Ops tax.
- **Layered (N-Tier):** `UI -> BLL -> DAL -> DB`. Business logic depends on DB.
- **Clean / Onion Architecture:** Dependencies point **INWARD** (`Presentation/Infra -> Application -> Domain`). `Domain` has zero dependencies.

### 2. .NET Clean Architecture Layer Mapping
- **Domain:** Entities (rich behavior), Value Objects, Domain Events, Enums, Domain Exceptions.
- **Application:** CQRS Commands/Queries, MediatR Handlers, `IPipelineBehavior`, FluentValidation, Interfaces (`IApplicationDbContext`).
- **Infrastructure:** EF Core `AppDbContext`, Migrations, Dapper, Redis, Email/Auth services.
- **Presentation:** `Program.cs` (Composition Root), Controllers / Minimal APIs, Middleware, `IExceptionHandler`.

### 3. Edge & Gateway Stack (`SPA -> BFF -> Gateway -> API`)
- **SPA (Angular/React):** Client-side routing, JSON over HTTP. Never store JWTs in `localStorage`.
- **BFF (.NET + OIDC):** Handles OAuth login, stores tokens server-side, issues **`HttpOnly` + `SameSite` Cookie** to browser, aggregates UI payloads.
- **API Gateway (YARP / Ocelot):** Validates Bearer JWTs, enforces Rate Limiting, routes `/api/*` to backend services.
- **Reverse Proxy (Nginx / IIS / YARP):** Sits in front of Kestrel for TLS termination, compression, and forwarded headers (`UseForwardedHeaders()`).

### 4. CQRS & MediatR Key Rules
- **Commands:** Mutate state (`CreateGoalCommand`), use EF Core tracking + Domain invariants.
- **Queries:** Read-only (`GetGoalsQuery`), use `AsNoTracking().Select(...)` or Dapper.
- **IPipelineBehavior:** Middleware around MediatR handlers (Logging -> Validation -> Handler).
- **Avoid:** Generic `IRepository<T>` wrapping `DbContext`; nested `_sender.Send()` inside handlers; assuming `INotification` is a background queue.

### 5. Distributed Systems Survival Kit
- **Statelessness:** No in-memory `HttpContext.Session` when horizontally scaling; use Redis.
- **Outbox Pattern:** Save business data + `OutboxMessage` in the **same SQL transaction**; worker publishes to broker (at-least-once).
- **Saga Pattern:** Sequence of local transactions + compensating actions on failure.
- **Strangler Fig:** Gradually peel features off a monolith behind an API Gateway.
