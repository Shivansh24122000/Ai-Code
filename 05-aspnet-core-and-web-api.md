# Category 5: ASP.NET Core and Web API — Interview Preparation Guide

> **Target Audience:** 2–3 Years Experienced .NET Full-Stack Developer  
> **Baseline:** .NET 9 / .NET 10 (C# 13 / 14), EF Core 9 / 10, MS SQL Server (with explicit contrasts to legacy .NET Framework 4.x, Web Forms, and ASP.NET MVC 5 / Web API 2)

---

## Table of Contents

1. [Level 1 – Beginner](#level-1--beginner) (Q1–Q7)
2. [Level 2 – Intermediate](#level-2--intermediate) (Q8–Q20)
3. [Level 3 – Experienced (2–3 Years)](#level-3--experienced-23-years) (Q21–Q28)
4. [Level 4 – Tricky and Follow-up Questions](#level-4--tricky-and-follow-up-questions) (Q29–Q32)
5. [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

**Q1. What is ASP.NET Core, and how does it differ from legacy ASP.NET (.NET Framework)?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
ASP.NET Core is Microsoft's modern, open-source, cross-platform, high-performance web framework for building RESTful APIs, web apps, and microservices. Unlike legacy ASP.NET on .NET Framework 4.x—which was Windows-only, tightly coupled to IIS (Internet Information Services) via `System.Web.dll`, and split MVC and Web API into separate pipelines—ASP.NET Core runs on Windows, Linux, and macOS, uses the lightweight Kestrel web server by default, and unifies MVC and Web API into a single programming model with built-in Dependency Injection (DI).

**Detailed Explanation:**
- **Cross-Platform & Modular:** Legacy ASP.NET relied on `System.Web.dll`, a massive Windows-only assembly tied to IIS. ASP.NET Core is modular (NuGet-based), runs on the unified .NET runtime (.NET 9 / .NET 10), and deploys easily in Linux Docker containers.
- **Kestrel Web Server:** Kestrel is a cross-platform, event-driven, asynchronous web server built on .NET sockets. In production, Kestrel can run directly on the edge or behind a reverse proxy like IIS, Nginx, or YARP (Yet Another Reverse Proxy).
- **Unified MVC + Web API:** In .NET Framework, `System.Web.Mvc.Controller` and `System.Web.Http.ApiController` were completely different classes with separate filters, model binders, and DI setups. In ASP.NET Core, both inherit from `ControllerBase` (or `Controller` if views are needed), sharing one pipeline, one routing engine, and one filter system—and Minimal APIs go even further by removing controller overhead entirely.

**Practical Example:**
At MPOnline or in any enterprise microservice architecture, migrating a legacy .NET Framework 4.8 Web API to .NET 9 allows deploying the service on lightweight Linux containers in Kubernetes instead of expensive Windows Server VMs, cutting memory footprint and licensing costs significantly.

**Code Example:**
```csharp
// Modern ASP.NET Core Web API Controller (Unified model)
[ApiController]
[Route("api/[controller]")]
public class OrdersController : ControllerBase
{
    [HttpGet("{id:int}")]
    public IActionResult GetById(int id) => Ok(new { Id = id, Status = "Confirmed" });
}
```

**Follow-up Questions:**
- *Q: Can ASP.NET Core run without IIS?*  
  **A:** Yes, Kestrel is a full-fledged web server and can host the app standalone or behind Nginx/Apache/Envoy on Linux.
- *Q: Why is ASP.NET Core faster than legacy ASP.NET?*  
  **A:** It avoids `System.Web` overhead, uses `Span<T>`/`Memory<T>` for zero-allocation parsing, and runs on Kestrel's async I/O pipeline.

**Common Mistake:**
Thinking Kestrel is only for local development. In modern .NET, Kestrel is production-ready and often runs behind a reverse proxy (IIS/Nginx) primarily for TLS termination, static caching, or multi-app port sharing.

---

**Q2. Explain the project structure of an ASP.NET Core Web API (.csproj, appsettings.json, launchSettings.json, Properties).**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
An ASP.NET Core project uses a clean SDK-style `.csproj` file instead of the verbose XML of legacy `.NET Framework`. Key files include `Program.cs` (entry point and pipeline), `appsettings.json` and `appsettings.{Environment}.json` (hierarchical configuration), and `Properties/launchSettings.json` (local development profiles, ports, and environment variables). There is no `Global.asax` or `Web.config` required for application logic.

**Detailed Explanation:**
- **`.csproj` (SDK-style):** Starts with `<Project Sdk="Microsoft.NET.Sdk.Web">`. Automatically includes `.cs` files in the directory (no manual file listing), specifies `<TargetFramework>net9.0</TargetFramework>`, enables `<Nullable>enable</Nullable>` and `<ImplicitUsings>enable</ImplicitUsings>`, and lists `<PackageReference>` NuGet dependencies.
- **`appsettings.json` & `appsettings.Development.json`:** JSON configuration files for connection strings, logging levels, and app settings. Environment-specific files override base values.
- **`Properties/launchSettings.json`:** Used **only** during local development (`dotnet run`, Visual Studio, Rider). Defines launch profiles (Kestrel HTTP/HTTPS, IIS Express), `applicationUrl` ports, and `ASPNETCORE_ENVIRONMENT`. It is **not** deployed to production.

**Practical Example:**
When a developer accidentally puts a production database password or `ASPNETCORE_ENVIRONMENT=Development` in `launchSettings.json` expecting it to affect IIS/Docker, it has zero effect in production—production environments must use environment variables, Azure Key Vault, or `appsettings.Production.json`.

**Code Example:**
```xml
<!-- OrderApi.csproj -->
<Project Sdk="Microsoft.NET.Sdk.Web">
  <PropertyGroup>
    <TargetFramework>net9.0</TargetFramework>
    <Nullable>enable</Nullable>
    <ImplicitUsings>enable</ImplicitUsings>
  </PropertyGroup>
  <ItemGroup>
    <PackageReference Include="Microsoft.AspNetCore.OpenApi" Version="9.0.0" />
  </ItemGroup>
</Project>
```

**Follow-up Questions:**
- *Q: Is `launchSettings.json` published when you run `dotnet publish`?*  
  **A:** No, it is excluded by default because it is strictly for local tooling.
- *Q: Where did `Global.asax` go in ASP.NET Core?*  
  **A:** Its startup responsibilities (`Application_Start`) are now handled in `Program.cs`.

**Common Mistake:**
Deploying `appsettings.Development.json` with sensitive local secrets or expecting `launchSettings.json` to control production port bindings.

---

**Q3. Explain `Program.cs` and the Minimal Hosting Model (`WebApplication.CreateBuilder`) in .NET 9 / .NET 10.**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
Since .NET 6 (and continuing through .NET 9/10), ASP.NET Core uses the Minimal Hosting Model in `Program.cs`, eliminating the separate `Startup.cs` class. `WebApplication.CreateBuilder(args)` sets up configuration, logging, Kestrel, and the DI container. We register services on `builder.Services`, call `builder.Build()` to get the `WebApplication` instance, configure the HTTP middleware pipeline on `app`, and start listening with `app.Run()`.

**Detailed Explanation:**
There are two distinct phases in `Program.cs`:
1. **Service Registration Phase (`builder.Services`):** Equivalent to the old `ConfigureServices()`. You register dependencies (`AddControllers`, `AddDbContext`, `AddScoped`, `AddAuthentication`, `AddOpenApi`). You cannot resolve scoped services safely here before `Build()`.
2. **Middleware Pipeline Phase (`app.Use...` / `app.Map...`):** Equivalent to the old `Configure()`. `builder.Build()` locks the service collection and creates the `WebApplication` (which implements `IApplicationBuilder`, `IEndpointRouteBuilder`, and `IHost`). You then wire up middleware and map endpoints.

**Practical Example:**
In a Web API, `builder.Services.AddControllers()` registers MVC/API services, while `app.MapControllers()` adds the endpoint routing execution for those controllers to the HTTP pipeline. Forgetting either one breaks requests (missing service exception vs. 404 Not Found).

**Code Example:**
```csharp
var builder = WebApplication.CreateBuilder(args);

// 1. Register Services (DI Container)
builder.Services.AddControllers();
builder.Services.AddOpenApi();
builder.Services.AddScoped<IOrderService, OrderService>();

var app = builder.Build();

// 2. Configure Middleware Pipeline
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseHttpsRedirection();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();

app.Run();
```

**Follow-up Questions:**
- *Q: Can you still use a `Startup.cs`-style separation if a project is large?*  
  **A:** Yes, by creating extension methods on `IServiceCollection` and `WebApplication` (e.g., `builder.Services.AddApplicationServices()`).
- *Q: What does `WebApplication.CreateBuilder(args)` configure out of the box?*  
  **A:** Kestrel, IIS integration, `appsettings.json`, environment variables, command-line args, User Secrets (in Development), and Console/Debug logging.

**Common Mistake:**
Trying to register services on `builder.Services` *after* calling `builder.Build()`. Once `Build()` is called, the `IServiceCollection` is read-only and throws an `InvalidOperationException`.

---

**Q4. How does the ASP.NET Core request processing pipeline work?**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
The ASP.NET Core request processing pipeline is a chain of middleware components that handle every incoming HTTP request and outgoing response. When a request arrives at Kestrel, it passes sequentially through each registered middleware—each component can inspect or modify the `HttpContext`, short-circuit the request (e.g., return 401 Unauthorized), or call `await next(context)` to pass control to the next middleware. On the way back, the response unwinds in reverse order through the same middleware chain.

**Detailed Explanation:**
Think of the pipeline as nested Russian dolls:
1. Kestrel receives raw bytes from the network, parses the HTTP request, and constructs an `HttpContext`.
2. `HttpContext` enters Middleware 1 (e.g., Exception Handler) -> Middleware 2 (e.g., HTTPS Redirection) -> Middleware 3 (e.g., Routing) -> Middleware 4 (e.g., Auth) -> Endpoint (Controller / Minimal API).
3. The Endpoint executes and writes the response to `HttpContext.Response`.
4. Control returns back up through Middleware 4 -> 3 -> 2 -> 1 (allowing post-processing like logging response status codes or adding response headers) before Kestrel sends the bytes back to the client.

**Practical Example:**
A global exception-handling middleware sits at the very top of the pipeline. Because it wraps `await next(context)` in a `try/catch`, any unhandled exception thrown deep inside a controller or database call bubbles back up to it, allowing it to return a clean JSON `ProblemDetails` 500 response.

**Code Example:**
```csharp
// Conceptual flow of two middlewares around an endpoint
app.Use(async (context, next) =>
{
    Console.WriteLine("1. Before next()");
    await next(context); // Passes to next middleware
    Console.WriteLine($"4. After next() - Status: {context.Response.StatusCode}");
});

app.MapGet("/ping", () =>
{
    Console.WriteLine("2/3. Endpoint executed");
    return Results.Ok("pong");
});
```

**Follow-up Questions:**
- *Q: What does "short-circuiting" the pipeline mean?*  
  **A:** A middleware handles the request and returns a response without calling `next(context)`—for example, Static Files middleware serving an image or Rate Limiter returning `429 Too Many Requests`.
- *Q: Is `HttpContext` thread-safe?*  
  **A:** No, `HttpContext` is not thread-safe and must not be accessed concurrently across multiple background threads or stored beyond the lifetime of the request.

**Common Mistake:**
Modifying `HttpContext.Response.Headers` *after* `await next(context)` when the response body has already started streaming to the client—this throws an `InvalidOperationException: Headers are read-only, response has already started`.

---

**Q5. What is REST architecture? Explain statelessness, resource-based URIs, and HATEOAS.**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
REST (Representational State Transfer) is an architectural style for designing networked APIs over HTTP. Its core principles are a uniform interface, client-server separation, cacheability, and **statelessness**—meaning every request from a client must contain all the information needed to understand and process it (e.g., JWT token), without relying on server-side session state. URIs represent **resources** (nouns like `/api/orders/42`), and HTTP verbs define the actions.

**Detailed Explanation:**
- **Statelessness:** The server does not store client session state in memory between requests. Any horizontal scaling (multiple API instances behind a load balancer) works seamlessly because any instance can serve any request.
- **Resource-Based URIs:** Use plural nouns, not verbs. Good: `GET /api/customers/10/orders`. Bad: `GET /api/getCustomerOrders?id=10`.
- **HATEOAS (Hypermedia as the Engine of Application State):** The highest maturity level (Level 3 of the Richardson Maturity Model) of REST, where API responses include hypermedia links telling the client what actions are available next (e.g., `"links": [{ "rel": "cancel", "href": "/api/orders/42/cancel", "method": "POST" }]`). In practice, most enterprise APIs implement Level 2 (Resources + HTTP verbs + Status codes) and skip full HATEOAS unless building public/hypermedia-driven APIs.

**Practical Example:**
In an e-commerce API, instead of storing the user's shopping cart authentication state in IIS `Session[]` (which breaks when load-balanced without sticky sessions), the client sends an `Authorization: Bearer <jwt>` header on every call, keeping the API stateless.

**Follow-up Questions:**
- *Q: Why does REST prefer plural nouns in URIs?*  
  **A:** Consistency—`/api/products` represents the collection, and `/api/products/5` represents a specific item in that collection.
- *Q: Is an API using ASP.NET Core Sessions still RESTful?*  
  **A:** Strictly speaking, no, because server-side session state violates the statelessness constraint.

**Common Mistake:**
Creating RPC-style endpoints like `POST /api/createUser` or `POST /api/deleteOrder/5` instead of `POST /api/users` and `DELETE /api/orders/5`.

---

**Q6. Explain HTTP methods (GET, POST, PUT, PATCH, DELETE), idempotency, and key HTTP status codes.**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
HTTP methods define the intent of a request: `GET` reads, `POST` creates, `PUT` replaces an entire resource, `PATCH` partially updates it, and `DELETE` removes it. **Idempotency** means calling the same operation multiple times produces the same server state as calling it once—`GET`, `PUT`, and `DELETE` are idempotent, whereas `POST` is not (retrying `POST /orders` creates duplicate orders). Status codes communicate the outcome: `2xx` for success, `4xx` for client errors, and `5xx` for server errors.

**Detailed Explanation:**
- **Idempotency vs. Safety:**
  - *Safe* (`GET`, `HEAD`, `OPTIONS`): Does not modify server state. All safe methods are idempotent.
  - *Idempotent* (`PUT`, `DELETE`): Modifies state, but repeating the exact same request leaves the resource in the same final state.
  - *Non-idempotent* (`POST`, typically `PATCH`): Repeating creates multiple resources or different results.
- **Essential Status Codes:**
  - `200 OK`: Standard success (GET, PUT, PATCH).
  - `201 Created`: Resource created (POST); should include a `Location` header.
  - `204 No Content`: Success with no response body (DELETE, or PUT/PATCH).
  - `400 Bad Request`: Malformed syntax or basic validation failure.
  - `401 Unauthorized`: Missing or invalid authentication (who are you?).
  - `403 Forbidden`: Authenticated, but lacks permission (you can't do this).
  - `404 Not Found`: Resource does not exist.
  - `409 Conflict`: State conflict (e.g., duplicate email, optimistic concurrency mismatch).
  - `422 Unprocessable Entity`: Well-formed JSON, but fails semantic/business validation rules.
  - `429 Too Many Requests`: Rate limit exceeded.
  - `500 Internal Server Error`: Unhandled server exception.
  - `503 Service Unavailable`: Server overloaded or dependency down (health check failing).

**Practical Example:**
When a payment gateway retries a webhook or a mobile client retries a flaky network request, making `PUT /api/payments/{idempotencyKey}` idempotent ensures the customer isn't charged twice.

**Code Example:**
```csharp
[HttpPost]
public IActionResult Create(CreateProductDto dto)
{
    var created = _service.Create(dto);
    // Returns 201 Created + Location: /api/products/101
    return CreatedAtAction(nameof(GetById), new { id = created.Id }, created);
}

[HttpDelete("{id:int}")]
public IActionResult Delete(int id)
{
    if (!_service.Delete(id)) return NotFound(); // 404
    return NoContent(); // 204
}
```

**Follow-up Questions:**
- *Q: What is the difference between `401 Unauthorized` and `403 Forbidden`?*  
  **A:** `401` means unauthenticated (invalid/missing token); `403` means authenticated, but unauthorized for that specific resource/role.
- *Q: When would you return `422` instead of `400`?*  
  **A:** `400` for malformed JSON/missing required types; `422` when syntax is valid JSON but domain rules fail (e.g., `EndDate < StartDate`).

**Common Mistake:**
Returning `200 OK` with `{ "success": false, "error": "Not found" }` instead of proper HTTP status codes like `404 Not Found` or `400 Bad Request`.

---

**Q7. Explain Dependency Injection (DI) and service lifetimes in ASP.NET Core (Transient, Scoped, Singleton).**
**Difficulty:** Beginner
**Priority:** Must Know

**Interview Answer:**
ASP.NET Core has a built-in Inversion of Control (IoC) container that manages object creation and disposal via constructor injection. Every service is registered with one of three lifetimes: **Transient** (new instance every time it's requested), **Scoped** (one instance per HTTP request, shared across the request), and **Singleton** (one instance for the entire application lifetime). Choosing the right lifetime is critical for memory efficiency and thread safety.

**Detailed Explanation:**

| Lifetime | Created | Shared Across | Ideal For | Thread-Safety Requirement |
| :--- | :--- | :--- | :--- | :--- |
| **Transient** | Every time it is injected/resolved | Nowhere (always new) | Lightweight, stateless services (mappers, validators, small helpers) | Not required (unless sharing static state) |
| **Scoped** | Once per HTTP request (or explicit `IServiceScope`) | All classes within the same HTTP request | EF Core `DbContext`, Unit of Work, Repositories, per-request user context | Not required per request (unless spawning parallel tasks) |
| **Singleton** | Once on first resolution (or at startup) | Every request and every thread across the app | Caches (`IMemoryCache`), configuration, logging, `HttpClientFactory`, stateless heavy services | **Strictly required** (must be thread-safe) |

**Practical Example:**
EF Core's `DbContext` is registered as **Scoped** by default (`AddDbContext`). This ensures that a Controller, an OrderService, and an AuditService handling the same HTTP request all share the exact same `DbContext` instance and database transaction, and it gets disposed automatically when the request ends.

**Code Example:**
```csharp
builder.Services.AddTransient<IEmailValidator, EmailValidator>();
builder.Services.AddScoped<IOrderRepository, OrderRepository>();
builder.Services.AddSingleton<ICacheService, MemoryCacheService>();
```

**Follow-up Questions:**
- *Q: What happens if a `Singleton` or `Scoped` service implements `IDisposable`?*  
  **A:** The DI container automatically calls `Dispose()` (or `DisposeAsync()`). Scoped services are disposed at the end of the HTTP request; Singletons are disposed when the application shuts down.
- *Q: What about `Transient` services that implement `IDisposable`?*  
  **A:** The DI container tracks them and disposes them at the end of the scope (HTTP request), which can cause memory bloat if you resolve thousands of disposable transients in a single request!

**Common Mistake:**
Registering `DbContext` as `Singleton` (causes concurrency crashes because `DbContext` is not thread-safe) or registering a `MemoryCache` wrapper as `Transient` (defeats caching because a new empty cache is created every time).

---

## Level 2 – Intermediate

**Q8. How does Middleware work in ASP.NET Core? Compare `Use`, `Run`, and `Map`, and explain why ordering matters.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
Middleware components are delegates assembled into the request pipeline. `app.Use()` executes logic and can call `next()` to pass control down the pipeline; `app.Run()` is a **terminal** middleware that never calls `next()` and always short-circuits; `app.Map()` branches the pipeline based on a URL path prefix. Ordering is critical because middlewares execute in the exact order they are registered—for example, `UseAuthentication()` must come before `UseAuthorization()`, and `UseExceptionHandler()` must be at the top.

**Detailed Explanation:**
- **`app.Use(async (context, next) => ...)`:** Standard inline middleware. Can run code before and after `await next(context)`.
- **`app.Run(async context => ...)`:** Terminal middleware. Any middleware registered *after* `app.Run()` will never execute.
- **`app.Map("/admin", adminApp => ...)`:** Branches the pipeline for matching paths (note: `MapWhen` branches on any predicate like headers or query strings).
- **Recommended Middleware Order (Microsoft Standard):**
  1. Exception / Error Handling (`UseExceptionHandler`, `UseHsts`)
  2. HTTPS Redirection (`UseHttpsRedirection`)
  3. Static Files (`UseStaticFiles` / `MapStaticAssets` in .NET 9+)
  4. Routing (`UseRouting`)
  5. CORS (`UseCors`) — *must be after `UseRouting` and before Auth/Endpoints*
  6. Authentication (`UseAuthentication`)
  7. Authorization (`UseAuthorization`)
  8. Rate Limiting / Output Caching (`UseRateLimiter`, `UseOutputCache`)
  9. Endpoints (`MapControllers`, `MapGet`, etc.)

**Practical Example:**
If `UseAuthorization()` is placed *before* `UseAuthentication()`, `HttpContext.User` won't be populated from the JWT token yet, causing every authorized endpoint to return `401 Unauthorized` even with a valid token.

**Code Example:**
```csharp
app.UseExceptionHandler(); // 1. Catch exceptions from everything below

app.Map("/health-branch", branch =>
{
    branch.Run(async ctx => await ctx.Response.WriteAsync("Branch OK"));
});

app.UseRouting();          // 2. Match route
app.UseCors("AllowWeb");   // 3. Apply CORS policy
app.UseAuthentication();   // 4. Identify user
app.UseAuthorization();    // 5. Check permissions
app.MapControllers();      // 6. Execute endpoint
```

**Follow-up Questions:**
- *Q: In .NET 6+, do we still need to call `app.UseRouting()` explicitly?*  
  **A:** `WebApplication` automatically adds `UseRouting()` at the start if you don't call it, unless you need it in a specific position (e.g., before `UseCors` or after `UseStaticFiles`).
- *Q: What is the difference between `app.Map()` and `app.MapGet()`?*  
  **A:** `app.Map()` creates a middleware pipeline branch for a path prefix; `app.MapGet()` registers a Minimal API route endpoint for HTTP GET.

**Common Mistake:**
Registering `UseCors()` after `MapControllers()` or before `UseRouting()`, which results in CORS headers not being applied or preflight `OPTIONS` requests failing.

---

**Q9. How do you write Custom Middleware? Compare convention-based middleware vs `IMiddleware`.**
**Difficulty:** Intermediate
**Priority:** Frequently Asked

**Interview Answer:**
There are two ways to build custom middleware in ASP.NET Core: **Convention-based** (a class taking `RequestDelegate next` in its constructor and defining `InvokeAsync(HttpContext)`) and **Factory-based** (implementing the `IMiddleware` interface). Convention-based middleware is instantiated once as a Singleton at startup, so scoped services must be injected into `InvokeAsync`. `IMiddleware` is resolved from DI per request, allowing constructor injection of Scoped services, but it requires registering the middleware in `builder.Services`.

**Detailed Explanation:**
- **Convention-based Middleware:**
  - Constructor: `public TimingMiddleware(RequestDelegate next, ILogger<TimingMiddleware> logger)`
  - Method: `public async Task InvokeAsync(HttpContext context, IOrderService scopedService)`
  - Lifetime: **Singleton**. Cannot inject `Scoped` services (like `DbContext`) in the constructor—doing so causes a Captive Dependency error.
  - Registration: `app.UseMiddleware<TimingMiddleware>();` (no `builder.Services` registration needed).
- **Factory-based (`IMiddleware`):**
  - Implements `Task InvokeAsync(HttpContext context, RequestDelegate next)`.
  - Lifetime: **Scoped** or **Transient** (must be registered via `builder.Services.AddScoped<CustomMiddleware>()`).
  - Cleaner when middleware needs multiple scoped dependencies or strict DI validation.

**Practical Example:**
A Correlation ID middleware that reads `X-Correlation-Id` from incoming headers (or generates a new GUID) and pushes it into the logging scope and response headers.

**Code Example:**
```csharp
// 1. Convention-based Middleware (Singleton)
public class CorrelationIdMiddleware(RequestDelegate next)
{
    public async Task InvokeAsync(HttpContext context)
    {
        var correlationId = context.Request.Headers["X-Correlation-Id"].FirstOrDefault()
                            ?? Guid.NewGuid().ToString();
        context.Response.OnStarting(() =>
        {
            context.Response.Headers["X-Correlation-Id"] = correlationId;
            return Task.CompletedTask;
        });
        await next(context);
    }
}

// 2. IMiddleware (Resolved per request from DI)
public class AuditMiddleware(IUserContext userContext) : IMiddleware
{
    public async Task InvokeAsync(HttpContext context, RequestDelegate next)
    {
        // Safe to use scoped IUserContext here
        await next(context);
    }
}
// Registration: builder.Services.AddScoped<AuditMiddleware>();
// Pipeline: app.UseMiddleware<AuditMiddleware>();
```

**Follow-up Questions:**
- *Q: Why did we use `context.Response.OnStarting(...)` in the example?*  
  **A:** It ensures the header is written right before the response body starts streaming, avoiding errors if an endpoint writes directly to the stream.
- *Q: What happens if you forget `builder.Services.AddTransient<AuditMiddleware>()` for an `IMiddleware`?*  
  **A:** The app throws an `InvalidOperationException` at runtime when the first request hits `UseMiddleware<AuditMiddleware>()`.

**Common Mistake:**
Injecting a Scoped service (like `AppDbContext`) into the constructor of a convention-based middleware, which crashes in Development due to scope validation or corrupts data in Production.

---

**Q10. Explain Configuration and Environments in ASP.NET Core (`IOptions`, `IOptionsSnapshot`, `IOptionsMonitor`, User Secrets, `ASPNETCORE_ENVIRONMENT`).**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
ASP.NET Core loads configuration from multiple providers in priority order: `appsettings.json`, `appsettings.{Environment}.json`, User Secrets (in Development), Environment Variables, and Command-line arguments—where later providers override earlier ones. `ASPNETCORE_ENVIRONMENT` controls which environment file loads (`Development`, `Staging`, `Production`). To bind configuration sections to strongly-typed C# classes, we use the Options pattern: `IOptions<T>` (Singleton, reads once at startup), `IOptionsSnapshot<T>` (Scoped, reloads per request), and `IOptionsMonitor<T>` (Singleton, reloads dynamically with change notifications).

**Detailed Explanation:**
- **`IOptions<T>`:** Registered as **Singleton**. Reads config once at startup. Does **not** reflect changes to `appsettings.json` without restarting the app.
- **`IOptionsSnapshot<T>`:** Registered as **Scoped**. Re-computes options once per HTTP request. Reflects `appsettings.json` changes on the next request. Cannot be injected into Singletons.
- **`IOptionsMonitor<T>`:** Registered as **Singleton**. Reflects live changes immediately via `.CurrentValue` and supports `.OnChange(...)` callbacks. Ideal for Singletons and `BackgroundService`.
- **User Secrets:** Stores sensitive dev credentials (API keys, local DB passwords) outside the repo in `%APPDATA%\Microsoft\UserSecrets\<user_secrets_id>\secrets.json` so they are never committed to Git. Managed via `dotnet user-secrets set "Jwt:Key" "secret"`.

**Practical Example:**
For a feature flag or rate-limit threshold stored in `appsettings.json` that ops might tweak without restarting the API, inject `IOptionsMonitor<FeatureSettings>` into a Singleton service or `IOptionsSnapshot<FeatureSettings>` into a Controller.

**Code Example:**
```csharp
// Strongly-typed options class with validation
public class JwtOptions
{
    public const string SectionName = "Jwt";
    [Required] public string Issuer { get; set; } = string.Empty;
    [Required] public string Key { get; set; } = string.Empty;
}

// Program.cs
builder.Services.AddOptions<JwtOptions>()
    .BindConfiguration(JwtOptions.SectionName)
    .ValidateDataAnnotations()
    .ValidateOnStart(); // Fails fast at startup if config is missing!
```

**Follow-up Questions:**
- *Q: What does `.ValidateOnStart()` do?*  
  **A:** It validates the configuration class immediately when the host starts instead of waiting for the first HTTP request that injects `IOptions<T>`.
- *Q: Which provider wins if a key exists in both `appsettings.Production.json` and an Environment Variable?*  
  **A:** Environment Variables win because they are added later in the default configuration builder.

**Common Mistake:**
Committing secrets in `appsettings.Development.json` to Git instead of using User Secrets locally and Environment Variables / Key Vault in production.

---

**Q11. Compare Controllers vs Minimal APIs in .NET 9 / .NET 10. What are `TypedResults` and Endpoint Filters?**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
Controllers use the traditional class-based MVC pattern with attributes, model binding, and filters, making them great for large, complex APIs with many endpoints and team conventions. Minimal APIs define endpoints directly using lambdas or static methods on `app.MapGet/MapPost`, offering lower memory overhead, faster startup, and Native AOT compatibility. In .NET 8/9/10, `TypedResults` gives Minimal APIs compile-time return type safety and automatic OpenAPI metadata, while Endpoint Filters provide cross-cutting interception similar to MVC Action Filters.

**Detailed Explanation:**

| Feature | Controllers (`ControllerBase`) | Minimal APIs (`MapGet`, `MapPost`) |
| :--- | :--- | :--- |
| **Structure** | Class-based, attributes (`[HttpGet]`, `[Route]`) | Functional/Lambda or static handler methods + `MapGroup` |
| **Performance** | Slight overhead (controller activation, filter pipeline) | Faster, lower allocations, supports **Native AOT** |
| **Filters** | `IActionFilter`, `IExceptionFilter`, `IResultFilter` | `IEndpointFilter` (`AddEndpointFilter<T>()`) |
| **Return Types** | `ActionResult<T>`, `IActionResult` | `Results<Ok<T>, NotFound>` with `TypedResults` |
| **Best For** | Large enterprise monoliths, complex model binding, teams used to MVC | Microservices, high-throughput APIs, Serverless/AOT, simple CRUD |

**Practical Example:**
In a microservice with 8 endpoints, using `app.MapGroup("/api/orders")` with `TypedResults` and an `EndpointFilter` for FluentValidation keeps the codebase concise, fast, and self-documenting for OpenAPI without creating 5 controller files.

**Code Example:**
```csharp
var orders = app.MapGroup("/api/orders").WithTags("Orders");

orders.MapGet("/{id:int}", async Task<Results<Ok<OrderDto>, NotFound>> (
    int id, IOrderService service) =>
{
    var order = await service.GetByIdAsync(id);
    return order is not null ? TypedResults.Ok(order) : TypedResults.NotFound();
})
.AddEndpointFilter<ValidationFilter<int>>(); // Minimal API Endpoint Filter
```

**Follow-up Questions:**
- *Q: Why prefer `TypedResults` over `Results` in Minimal APIs?*  
  **A:** `TypedResults` returns concrete types (`Ok<OrderDto>`, `NotFound`), which makes unit testing handlers trivial without needing `HttpContext` and automatically populates OpenAPI response schemas.
- *Q: Can you mix Controllers and Minimal APIs in the same project?*  
  **A:** Yes, both share the same `EndpointRouting` pipeline and DI container.

**Common Mistake:**
Using `Results.Ok(...)` (returns `IResult`) when you want OpenAPI to know the response schema—without `TypedResults` or `.Produces<T>()`, Swagger/OpenAPI won't know the return type.

---

**Q12. How does Endpoint Routing work in ASP.NET Core, and what are Route Constraints?**
**Difficulty:** Intermediate
**Priority:** Frequently Asked

**Interview Answer:**
Endpoint Routing separates route matching from endpoint execution. `UseRouting()` inspects the incoming URL and HTTP method to select the matching endpoint, attaching it to `HttpContext` before authorization or CORS middleware runs. **Route Constraints** restrict what values match a route parameter (e.g., `{id:int}`, `{slug:alpha}`, `{id:guid}`), preventing invalid inputs from reaching the handler and disambiguating conflicting routes.

**Detailed Explanation:**
- **Why Endpoint Routing matters:** Because the matched endpoint (along with its metadata like `[Authorize]`, `[AllowAnonymous]`, or `[EnableCors]`) is known *before* execution, middlewares like `UseAuthorization()` and `UseCors()` can inspect the endpoint's attributes and make decisions early.
- **Common Route Constraints:** `:int`, `:guid`, `:bool`, `:datetime`, `:min(1)`, `:maxlength(50)`, `:regex(...)`, `:required`.
- **Important nuance:** Route constraints are for **routing disambiguation**, not input validation! If a route is `/orders/{id:int}` and the client sends `/orders/abc`, ASP.NET Core returns `404 Not Found` (route didn't match), not `400 Bad Request`.

**Practical Example:**
If you have `GET /api/users/{id:int}` and `GET /api/users/{username:alpha}`, route constraints allow `/api/users/42` to hit the ID endpoint and `/api/users/shivansh` to hit the username endpoint without an `AmbiguousMatchException`.

**Code Example:**
```csharp
[HttpGet("users/{id:int:min(1)}")]
public IActionResult GetById(int id) => Ok(id);

[HttpGet("users/{username:alpha}")]
public IActionResult GetByUsername(string username) => Ok(username);
```

**Follow-up Questions:**
- *Q: What happens if two routes match the same URL without constraints?*  
  **A:** ASP.NET Core throws an `AmbiguousMatchException` at runtime when the request arrives.
- *Q: Can you create a custom route constraint?*  
  **A:** Yes, by implementing `IRouteConstraint` and registering it via `RouteOptions.ConstraintMap`.

**Common Mistake:**
Using route constraints as a replacement for validation—clients expect `400 Bad Request` for invalid IDs in many APIs, whereas a failed route constraint returns `404 Not Found`.

---

**Q13. Explain Model Binding in ASP.NET Core (`[FromBody]`, `[FromQuery]`, `[FromRoute]`, `[FromHeader]`, `[FromForm]`).**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
Model binding maps incoming HTTP request data (JSON body, query strings, route segments, headers, form data) into strongly-typed C# parameters or DTOs. With `[ApiController]`, ASP.NET Core infers binding sources automatically: complex types come from `[FromBody]`, route parameters matching the template come from `[FromRoute]`, and other simple types come from `[FromQuery]`. Explicit attributes like `[FromHeader]` or `[FromForm]` override these defaults.

**Detailed Explanation:**
- **`[FromBody]`:** Deserializes the JSON (or XML) request body using `System.Text.Json`. Only **one** `[FromBody]` parameter is allowed per action because the request stream is read once.
- **`[FromQuery]`:** Binds URL query string values (e.g., `?page=1&sort=asc`).
- **`[FromRoute]`:** Binds values from the URL path template (e.g., `/orders/{id}`).
- **`[FromHeader]`:** Binds values from HTTP headers (e.g., `[FromHeader(Name = "X-Idempotency-Key")] string key`).
- **`[FromForm]`:** Binds `multipart/form-data` (essential for file uploads using `IFormFile`).
- **`[AsParameters]` (Minimal APIs):** Groups multiple `[FromRoute]`, `[FromQuery]`, and `[FromServices]` parameters into a single clean record/struct.

**Practical Example:**
A file upload endpoint uses `[FromForm] IFormFile file` alongside `[FromRoute] int orderId`, while a search endpoint uses `[FromQuery] OrderFilterDto filter` (remember: in `[ApiController]`, complex types default to `[FromBody]`, so a query DTO **must** be marked `[FromQuery]`).

**Code Example:**
```csharp
[HttpPut("{orderId:int}")]
public IActionResult UpdateOrder(
    [FromRoute] int orderId,
    [FromHeader(Name = "X-Correlation-Id")] string? correlationId,
    [FromBody] UpdateOrderDto dto)
{
    return NoContent();
}
```

**Follow-up Questions:**
- *Q: Why can't you have two `[FromBody]` parameters on one action?*  
  **A:** The HTTP request body is a forward-only stream read once by the JSON formatter; combine both into a single wrapper DTO instead.
- *Q: What does `[ApiController]` do for model binding?*  
  **A:** It enables automatic binding source inference, automatic `400 Bad Request` on validation failure, and `ProblemDetails` error responses.

**Common Mistake:**
Creating a `GET` endpoint with a complex `FilterDto` parameter and forgetting `[FromQuery]`—`[ApiController]` assumes complex types are `[FromBody]`, which fails on `GET` requests!

---

**Q14. Compare DataAnnotations vs FluentValidation, and explain `ProblemDetails` (RFC 7807 / RFC 9457).**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
**DataAnnotations** (`[Required]`, `[Range]`, `[EmailAddress]`) are built-in attributes placed directly on DTO properties—great for simple, stateless validation. **FluentValidation** is a popular third-party library that separates validation rules into dedicated `AbstractValidator<T>` classes, supporting complex conditional logic, async DB checks, and easy unit testing. For standardized error responses, ASP.NET Core uses **`ProblemDetails`** (RFC 7807, updated to RFC 9457), which provides a consistent JSON structure (`type`, `title`, `status`, `detail`, `errors`).

**Detailed Explanation:**
- **DataAnnotations:** Zero setup; `[ApiController]` automatically validates and returns a `400 Bad Request` with `ValidationProblemDetails`. Downsides: couples validation to DTOs, hard to inject DI services, awkward for cross-property rules.
- **FluentValidation:** Keeps DTOs clean, supports `When(...)`, `MustAsync(...)`, and rule reuse. Note: FluentValidation deprecated automatic MVC pipeline integration—recommended practice is calling `validator.ValidateAsync(dto)` explicitly in Minimal API Endpoint Filters or service/MediatR pipelines and returning `TypedResults.ValidationProblem(...)`.
- **`ProblemDetails` (RFC 9457):** Standardizes API errors across all endpoints so frontend Angular/React apps can parse errors uniformly. Enabled via `builder.Services.AddProblemDetails()`.

**Practical Example:**
Returning `Results.ValidationProblem(validationResult.ToDictionary())` from a Minimal API endpoint filter produces a standard RFC 9457 JSON payload with HTTP 400.

**Code Example:**
```csharp
// FluentValidation
public class CreateOrderValidator : AbstractValidator<CreateOrderDto>
{
    public CreateOrderValidator()
    {
        RuleFor(x => x.Quantity).GreaterThan(0);
        RuleFor(x => x.PromoCode).NotEmpty().When(x => x.ApplyDiscount);
    }
}

// Program.cs: Enable standardized ProblemDetails
builder.Services.AddProblemDetails();
```

**Follow-up Questions:**
- *Q: How does `ValidationProblemDetails` differ from `ProblemDetails`?*  
  **A:** `ValidationProblemDetails` inherits from `ProblemDetails` and adds an `errors` dictionary mapping field names to arrays of error messages.
- *Q: Do Minimal APIs automatically validate DataAnnotations?*  
  **A:** In .NET 9 and earlier, Minimal APIs do **not** automatically validate DataAnnotations (unlike `[ApiController]`); you use an Endpoint Filter or FluentValidation. (.NET 10 introduces built-in Minimal API validation support via `AddValidation()`).

**Common Mistake:**
Returning custom ad-hoc error objects like `{ "msg": "Invalid input" }` in one controller and `{ "error": "..." }` in another instead of standardizing on `ProblemDetails`.

---

**Q15. Why should you use DTOs instead of exposing EF Core entities directly? Compare Manual Mapping vs Mapster / AutoMapper.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
Exposing EF Core entities directly from API endpoints causes **security vulnerabilities** (over-posting/mass assignment attacks, leaking sensitive columns like `PasswordHash`), **performance issues** (over-fetching columns, circular reference serialization crashes), and **tight coupling** (database schema changes break frontend contracts). **DTOs (Data Transfer Objects)** decouple the API contract from the database model. For mapping, **manual mapping** (or extension methods) is fastest, zero-magic, and compile-time safe; **Mapster** offers high-performance source-generated mapping; **AutoMapper** is feature-rich but relies on runtime reflection and has moved to a commercial license for newer versions.

**Detailed Explanation:**
- **Over-posting attack:** If an entity `User` has `bool IsAdmin` and you bind `[FromBody] User user` directly, an attacker can send `"isAdmin": true` in JSON and escalate privileges.
- **Mapping comparison:**
  - *Manual Mapping (e.g., `order.ToDto()` or LINQ `.Select(o => new OrderDto(...))`):* Best performance, 100% debuggable, refactoring-safe, and translates directly to SQL `SELECT` columns in EF Core.
  - *Mapster:* Very fast, supports compile-time code generation (`[Mapper]`).
  - *AutoMapper:* Popular in legacy/enterprise codebases, but runtime profile misconfigurations only fail at runtime (unless unit-tested with `AssertConfigurationIsValid()`).

**Practical Example:**
In an EF Core query, projecting directly to a DTO (`await db.Orders.Select(o => new OrderSummaryDto(o.Id, o.Total)).ToListAsync()`) tells SQL Server to only select 2 columns instead of 20.

**Code Example:**
```csharp
public record OrderDto(int Id, decimal TotalAmount, string Status);

public static class OrderMappings
{
    public static OrderDto ToDto(this Order entity) =>
        new(entity.Id, entity.TotalAmount, entity.Status.ToString());
}
```

**Follow-up Questions:**
- *Q: What is the difference between `record` and `class` for DTOs?*  
  **A:** C# `record` types are immutable by default, concise (positional syntax), and provide value-based equality, making them ideal for DTOs.
- *Q: Can AutoMapper's `ProjectTo<TDto>()` optimize EF Core SQL queries?*  
  **A:** Yes, `ProjectTo` translates into an `IQueryable.Select()`, fetching only the needed columns, unlike `mapper.Map<TDto>(entities)` which loads entire entities into memory first.

**Common Mistake:**
Calling `await db.Orders.ToListAsync()` (loading all columns into memory) and *then* mapping to DTOs, instead of projecting to the DTO inside the LINQ query before `ToListAsync()`.

---

**Q16. Explain Filters in ASP.NET Core (`IAuthorizationFilter`, `IActionFilter`, `IExceptionFilter`, `IResultFilter`) and compare Middleware vs Filters.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
Filters run inside the **MVC/Controller action invocation pipeline** (after routing and model binding) and allow running code before or after specific stages of controller execution. The main types execute in order: **Authorization** (`IAuthorizationFilter`), **Resource** (`IResourceFilter`), **Action** (`IActionFilter`), **Exception** (`IExceptionFilter`), and **Result** (`IResultFilter`). Unlike **Middleware**, which runs for *all* HTTP requests globally, **Filters** have access to MVC-specific context like `ModelState`, action arguments, and controller metadata.

**Detailed Explanation:**

| Aspect | Middleware | MVC Filters |
| :--- | :--- | :--- |
| **Scope** | Entire HTTP pipeline (static files, Minimal APIs, Health checks, MVC) | Only MVC/API Controller actions (Minimal APIs use `IEndpointFilter` instead) |
| **Execution Point** | Around the whole request | Inside MVC, *after* routing and model binding |
| **Context Available** | Raw `HttpContext` | `ActionExecutingContext`, `ModelState`, action parameters, attributes |
| **Use Cases** | Global exception handling, CORS, Auth, Rate Limiting, Compression | ModelState validation, action-level logging/caching, controller-specific rules |

**Practical Example:**
Use **Middleware** for global correlation IDs or unhandled exceptions across the whole app. Use an **Action Filter** (`IAsyncActionFilter`) to validate `ModelState` or check a custom `[Idempotent]` attribute on specific controller actions.

**Code Example:**
```csharp
public class ExecutionTimeFilter(ILogger<ExecutionTimeFilter> logger) : IAsyncActionFilter
{
    public async Task OnActionExecutionAsync(
        ActionExecutingContext context, ActionExecutionDelegate next)
    {
        var sw = Stopwatch.StartNew();
        var executedContext = await next(); // Executes the controller action
        sw.Stop();
        logger.LogInformation("Action {Action} took {Ms}ms",
            context.ActionDescriptor.DisplayName, sw.ElapsedMilliseconds);
    }
}
```

**Follow-up Questions:**
- *Q: In what order do Filters execute?*  
  **A:** Authorization -> Resource -> Action -> (Action executes) -> Exception (if error) -> Result -> Resource (closing).
- *Q: How do you inject a DI service into a Filter attribute?*  
  **A:** Use `[ServiceFilter(typeof(MyFilter))]` or `[TypeFilter(typeof(MyFilter))]` on the controller/action, because standard C# attributes cannot take DI services in their constructor.

**Common Mistake:**
Using `IExceptionFilter` for global error handling—it only catches exceptions thrown inside MVC controller actions, missing exceptions from Minimal APIs, routing, or authentication middleware. Use `IExceptionHandler` middleware instead.

---

**Q17. How do you handle exceptions globally in ASP.NET Core? Compare `UseExceptionHandler` and `IExceptionHandler` (.NET 8/9/10).**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
Global exception handling should be done at the top of the middleware pipeline using `app.UseExceptionHandler()`. Since .NET 8 (and continuing in .NET 9/10), the cleanest approach is implementing **`IExceptionHandler`** and registering it via `builder.Services.AddExceptionHandler<T>()`. Multiple handlers can be chained—each inspects the exception, logs it, writes a standardized `ProblemDetails` response, and returns `true` if handled or `false` to pass to the next handler.

**Detailed Explanation:**
- **Legacy / Manual approach:** Writing a custom `try/catch` middleware or `app.UseExceptionHandler(appError => appError.Run(...))`.
- **Modern `IExceptionHandler` (.NET 8/9/10):**
  - Registered as a **Singleton** via `AddExceptionHandler<GlobalExceptionHandler>()`.
  - Requires `AddProblemDetails()` and `app.UseExceptionHandler()` in `Program.cs`.
  - Supports **Chain of Responsibility**: e.g., `ValidationExceptionHandler` handles `ValidationException` (400) and returns `true`; `GlobalExceptionHandler` catches everything else (500).

**Practical Example:**
Mapping domain exceptions (`NotFoundException` -> 404, `ConflictException` -> 409, unhandled -> 500) centrally in `IExceptionHandler` keeps controllers completely free of `try/catch` boilerplate.

**Code Example:**
```csharp
public class GlobalExceptionHandler(ILogger<GlobalExceptionHandler> logger) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(
        HttpContext httpContext, Exception exception, CancellationToken ct)
    {
        logger.LogError(exception, "Unhandled exception: {Message}", exception.Message);

        var (status, title) = exception switch
        {
            KeyNotFoundException => (StatusCodes.Status404NotFound, "Resource Not Found"),
            UnauthorizedAccessException => (StatusCodes.Status403Forbidden, "Forbidden"),
            _ => (StatusCodes.Status500InternalServerError, "Server Error")
        };

        httpContext.Response.StatusCode = status;
        await httpContext.Response.WriteAsJsonAsync(new ProblemDetails
        {
            Status = status,
            Title = title,
            Instance = httpContext.Request.Path
        }, ct);

        return true; // Exception is handled
    }
}

// Program.cs
builder.Services.AddExceptionHandler<GlobalExceptionHandler>();
builder.Services.AddProblemDetails();
// ...
app.UseExceptionHandler();
```

**Follow-up Questions:**
- *Q: Does `UseExceptionHandler()` hide stack traces in Production?*  
  **A:** Yes, you should never expose `exception.StackTrace` or inner SQL errors to clients in Production—log them internally and return a safe `ProblemDetails` with a `traceId`.
- *Q: What does `UseDeveloperExceptionPage()` do?*  
  **A:** Shows detailed HTML/JSON stack traces in `Development` only; `WebApplication.CreateBuilder` enables it automatically in Development.

**Common Mistake:**
Wrapping every controller method in `try { ... } catch (Exception ex) { return StatusCode(500, ex.Message); }`, which duplicates code and leaks internal exception messages.

---

**Q18. Explain Logging in ASP.NET Core (`ILogger<T>`, Structured Logging, Serilog, Log Levels).**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
ASP.NET Core provides a built-in logging abstraction via `ILogger<T>`. Instead of plain string concatenation, it supports **Structured Logging**, where message templates preserve property names and values as queryable key-value pairs (e.g., `logger.LogInformation("Order {OrderId} placed by {UserId}", orderId, userId)`). Libraries like **Serilog** plug into `ILogger` to write structured JSON logs to sinks like files, Seq, Elasticsearch, or Application Insights.

**Detailed Explanation:**
- **Log Levels (Lowest to Highest):**
  `Trace` (0) -> `Debug` (1) -> `Information` (2) -> `Warning` (3) -> `Error` (4) -> `Critical` (5) -> `None` (6).
- **Why Structured Logging matters:** With string interpolation (`$"Order {id}"`), log aggregators only see a flat string. With message templates (`"Order {OrderId}"`), tools like Seq or Kibana index `OrderId` as a searchable field.
- **High-Performance Logging:** In hot paths, `[LoggerMessage]` source generators avoid boxing value types and string parsing when the log level is disabled.

**Practical Example:**
In Production, default log level is set to `Warning` for `Microsoft.AspNetCore` (to avoid noisy framework logs) and `Information` for `MyApp.*`, while Serilog enriches every log with `MachineName`, `CorrelationId`, and `RequestPath`.

**Code Example:**
```csharp
// Structured logging (GOOD)
_logger.LogInformation("Processing payment {Amount} for Order {OrderId}", amount, orderId);

// String interpolation (BAD - loses structured fields & allocates even if level disabled)
// _logger.LogInformation($"Processing payment {amount} for Order {orderId}");
```

**Follow-up Questions:**
- *Q: How do you log sensitive data safely?*  
  **A:** Never log passwords, JWTs, PII, or credit card numbers; use destructuring/redaction policies (e.g., `Microsoft.Extensions.Compliance.Redaction` in .NET 8/9).
- *Q: What is `ILoggerFactory` vs `ILogger<T>`?*  
  **A:** `ILogger<T>` is injected into classes for logging with category `T`; `ILoggerFactory` creates loggers dynamically when a generic type isn't known at compile time.

**Common Mistake:**
Using C# string interpolation (`$"..."`) inside `_logger.LogInformation(...)`, which defeats structured logging and causes unnecessary memory allocations even when the log level is turned off.

---

**Q19. What is CORS (Cross-Origin Resource Sharing)? Explain Same-Origin Policy, Preflight `OPTIONS`, and `WithOrigins` vs `AllowAnyOrigin`.**
**Difficulty:** Intermediate
**Priority:** Must Know

**Interview Answer:**
CORS is an HTTP-header-based security mechanism enforced by **web browsers** (not Postman or curl) to relax the **Same-Origin Policy**—which normally blocks a frontend at `https://app.example.com` from calling an API at `https://api.example.com` (different origin = different scheme, host, or port). For non-simple requests (like `PUT`, `DELETE`, or `POST` with `Content-Type: application/json` or `Authorization` headers), the browser first sends a **preflight `OPTIONS`** request to check if the server allows it. In ASP.NET Core, use `WithOrigins("https://app.example.com")` in production instead of `AllowAnyOrigin()`.

**Detailed Explanation:**
- **Origin:** Scheme + Host + Port (`https://localhost:4200` and `https://localhost:7001` are **different** origins).
- **Preflight Request:** Browser sends `OPTIONS` with `Origin`, `Access-Control-Request-Method`, and `Access-Control-Request-Headers`. The API's `UseCors()` middleware intercepts it and responds with `204 No Content` and `Access-Control-Allow-Origin` headers.
- **`AllowAnyOrigin()` vs `AllowCredentials()`:** ASP.NET Core explicitly forbids combining `AllowAnyOrigin()` with `AllowCredentials()` (cookies/auth) because it violates the CORS spec and opens CSRF/data-leakage risks. You must list explicit origins with `WithOrigins(...)`.

**Practical Example:**
When an Angular (`localhost:4200`) or React (`localhost:5173`) SPA calls a .NET 9 Web API (`localhost:7100`), forgetting `app.UseCors()` causes the browser console to show `Access to fetch has been blocked by CORS policy`, even though the API works fine in Postman.

**Code Example:**
```csharp
builder.Services.AddCors(options =>
{
    options.AddPolicy("FrontendPolicy", policy =>
    {
        policy.WithOrigins("https://app.mponline.gov.in", "http://localhost:4200")
              .AllowAnyHeader()
              .AllowAnyMethod()
              .AllowCredentials();
    });
});

// Pipeline (must be after UseRouting and before UseAuthentication/UseAuthorization)
app.UseCors("FrontendPolicy");
```

**Follow-up Questions:**
- *Q: Does CORS protect your API from unauthorized Postman or curl requests?*  
  **A:** No! CORS is strictly a browser security feature. Always secure APIs with JWT/OAuth/API Keys.
- *Q: Why do `GET` requests sometimes not trigger a preflight `OPTIONS` request?*  
  **A:** Simple `GET`/`POST` requests without custom headers (like `Authorization`) or `application/json` content-type skip preflight, though the browser still checks `Access-Control-Allow-Origin` on the response.

**Common Mistake:**
Calling `policy.AllowAnyOrigin().AllowCredentials()`—this throws an `InvalidOperationException` at runtime in ASP.NET Core.

---

**Q20. How do Swagger and OpenAPI work in .NET 9 / .NET 10? Compare Swashbuckle vs `Microsoft.AspNetCore.OpenApi`.**
**Difficulty:** Intermediate
**Priority:** Frequently Asked

**Interview Answer:**
OpenAPI is the industry-standard specification (JSON/YAML) describing an API's endpoints, parameters, and schemas, while Swagger UI is a visual tool that renders that spec for interactive testing. Historically, ASP.NET Core templates bundled **Swashbuckle.AspNetCore** (which generated both the OpenAPI spec and Swagger UI). Starting in **.NET 9 (and .NET 10)**, Microsoft removed Swashbuckle from the default template and introduced **`Microsoft.AspNetCore.OpenApi`** (`AddOpenApi()` / `MapOpenApi()`), which generates OpenAPI documents natively with AOT support—while developers can pair it with **Scalar**, **Swagger UI**, or **NSwag** for the UI.

**Detailed Explanation:**
- **Swashbuckle:** Community-maintained, feature-rich, includes Swagger UI out of the box, but had maintenance slowdowns and reflection-heavy internals not suited for Native AOT.
- **`Microsoft.AspNetCore.OpenApi` (.NET 9+):** Built and maintained by the ASP.NET Core team. Uses `ApiExplorer` and source generation, supports `IDocumentTransformer` / `IOperationTransformer` (e.g., for adding JWT Bearer security schemes), and exposes `/openapi/v1.json`. It does **not** ship a UI by default—pair it with `Scalar.AspNetCore` or `Swashbuckle.AspNetCore.SwaggerUI`.

**Practical Example:**
In a new .NET 9 Web API project, `builder.Services.AddOpenApi()` and `app.MapOpenApi()` expose `/openapi/v1.json`, and adding `app.MapScalarApiReference()` gives a modern interactive API testing UI in Development.

**Code Example:**
```csharp
// .NET 9 / .NET 10 native OpenAPI setup
builder.Services.AddOpenApi();

var app = builder.Build();
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi(); // Serves /openapi/v1.json
    // Optional UI: app.MapScalarApiReference();
}
```

**Follow-up Questions:**
- *Q: Should Swagger / OpenAPI UI be enabled in Production?*  
  **A:** Usually only for public developer APIs. For internal/enterprise APIs, disable it in Production (`if (app.Environment.IsDevelopment())`) or protect it behind authentication to avoid exposing internal schemas.
- *Q: How do you document multiple possible response codes in Minimal APIs?*  
  **A:** Use `TypedResults` return signatures (`Results<Ok<Dto>, NotFound>`) or `.Produces<Dto>(200)`.

**Common Mistake:**
Expecting `/swagger` to work out of the box in a brand-new .NET 9 project template—`.NET 9` only serves `/openapi/v1.json` unless you explicitly install a UI package like Scalar or SwaggerUI.

---

## Level 3 – Experienced (2–3 Years)

**Q21. How do you implement API Versioning in ASP.NET Core (URL, Header, Query String)?**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Frequently Asked

**Interview Answer:**
API Versioning lets you evolve breaking changes without disrupting existing clients. Using the `Asp.Versioning.Http` (and `Asp.Versioning.Mvc`) NuGet packages, ASP.NET Core supports three main strategies: **URL Path versioning** (`/api/v1/orders` — most explicit and cache-friendly), **Header versioning** (`X-Api-Version: 1.0` — keeps URIs clean), and **Query String versioning** (`/api/orders?api-version=1.0` — easy to test in browsers). You configure `AddApiVersioning()` with a default version and `ReportApiVersions = true` to advertise supported/deprecated versions in response headers.

**Detailed Explanation:**
- **URL Segment (`/api/v1/orders`):** Easiest for clients, browsers, and CDN caching, though purists argue it changes the resource URI.
- **Header (`api-version: 2.0`):** Preserves RESTful URIs, harder to test directly in a browser address bar.
- **Query String (`?api-version=1.0`):** Default in `Asp.Versioning` if no reader is overridden; simple fallback.
- **Best Practice:** Always set `AssumeDefaultVersionWhenUnspecified = true` when introducing versioning to an existing API so legacy clients don't break, and mark old versions with `Deprecated = true`.

**Practical Example:**
When a mobile app already consumes `/api/v1/payments` and a new web dashboard needs a restructured response payload, introducing `v2` alongside `v1` lets the mobile team upgrade on their own release schedule.

**Code Example:**
```csharp
builder.Services.AddApiVersioning(options =>
{
    options.DefaultApiVersion = new ApiVersion(1, 0);
    options.AssumeDefaultVersionWhenUnspecified = true;
    options.ReportApiVersions = true; // Adds api-supported-versions header
    options.ApiVersionReader = ApiVersionReader.Combine(
        new UrlSegmentApiVersionReader(),
        new HeaderApiVersionReader("X-Api-Version"));
}).AddMvc();

// Controller
[ApiController]
[ApiVersion("1.0")]
[ApiVersion("2.0")]
[Route("api/v{version:apiVersion}/[controller]")]
public class OrdersController : ControllerBase
{
    [HttpGet, MapToApiVersion("1.0")]
    public IActionResult GetV1() => Ok("V1");

    [HttpGet, MapToApiVersion("2.0")]
    public IActionResult GetV2() => Ok("V2");
}
```

**Follow-up Questions:**
- *Q: When is a change considered "breaking" (requiring a new API version)?*  
  **A:** Removing/renaming fields, changing a field's data type, adding a new *required* request field, or changing error status codes. Adding an *optional* response field is generally non-breaking.
- *Q: How do you version Minimal APIs?*  
  **A:** Using `app.NewApiVersionSet().HasApiVersion(new ApiVersion(1, 0)).Build()` and `.WithApiVersionSet(...)` on route groups.

**Common Mistake:**
Creating a `v2` controller by copying and pasting the entire `v1` controller instead of only versioning the specific actions or services that actually changed.

---

**Q22. How do you implement Pagination, Filtering, and Sorting? Compare Offset vs Cursor (Keyset) Pagination.**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
Never return unbounded lists from an API—always paginate, filter, and sort at the database level using `IQueryable`. **Offset Pagination** (`Skip((page - 1) * pageSize).Take(pageSize)`) is simple and allows jumping to any page number, but degrades on deep pages because SQL Server still scans and discards skipped rows, and it can skip/duplicate items if rows are inserted concurrently. **Cursor (Keyset) Pagination** (`Where(x => x.Id > lastId).Take(pageSize)`) uses an indexed column as a cursor, offering constant $O(1)$ index-seek performance even at page 10,000, making it ideal for infinite scroll feeds.

**Detailed Explanation:**

| Feature | Offset Pagination (`OFFSET / FETCH`) | Cursor / Keyset Pagination (`WHERE Id > @cursor`) |
| :--- | :--- | :--- |
| **SQL Mechanism** | `OFFSET 10000 ROWS FETCH NEXT 20 ROWS` | `WHERE Id > 10000 ORDER BY Id FETCH NEXT 20` |
| **Deep Page Performance** | Degrades linearly ($O(N)$) as offset grows | Constant fast performance ($O(\log N)$ index seek) |
| **Random Page Jump** | Yes (e.g., "Go to Page 5") | No (only Next / Previous) |
| **Concurrent Inserts** | Can cause duplicate or skipped rows | Stable; no duplicates/skips |
| **Best For** | Admin tables, dashboards with page numbers | Infinite scroll, mobile feeds, large datasets (millions of rows) |

**Practical Example:**
In an admin portal showing 500k citizen applications, Offset pagination works fine for pages 1–10, but if users export or scroll deep into historical records, Cursor pagination on `(CreatedAt, Id)` prevents SQL Server CPU spikes.

**Code Example:**
```csharp
// Cursor (Keyset) Pagination with EF Core
[HttpGet]
public async Task<IActionResult> GetOrders(int? afterId, int pageSize = 20)
{
    pageSize = Math.Clamp(pageSize, 1, 100); // Always cap max pageSize!

    var query = _db.Orders.AsNoTracking().OrderBy(o => o.Id).AsQueryable();
    if (afterId.HasValue)
        query = query.Where(o => o.Id > afterId.Value);

    var items = await query.Take(pageSize + 1).ToListAsync();
    var hasMore = items.Count > pageSize;
    if (hasMore) items.RemoveAt(pageSize);

    var nextCursor = hasMore ? items[^1].Id : (int?)null;
    return Ok(new { items, nextCursor, hasMore });
}
```

**Follow-up Questions:**
- *Q: Why did the code fetch `pageSize + 1` items?*  
  **A:** It's a classic trick to check `hasMore` without executing an expensive extra `SELECT COUNT(*)` query!
- *Q: How do you handle dynamic sorting safely?*  
  **A:** Map allowed sort strings via a `switch` expression to strongly-typed `Expression<Func<T, object>>`—never concatenate raw user strings into SQL `ORDER BY`.

**Common Mistake:**
Allowing clients to pass `?pageSize=1000000` without clamping (`Math.Clamp`), enabling a trivial Denial-of-Service (DoS) attack that exhausts API memory.

---

**Q23. Explain Caching strategies in ASP.NET Core: Response Caching vs Output Caching.**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Frequently Asked

**Interview Answer:**
**Response Caching** (`UseResponseCaching()`) is HTTP-header-driven (`Cache-Control` headers) and relies on the client/CDN/proxy respecting those headers—if a client sends `Cache-Control: no-cache`, the server bypasses the cache. **Output Caching** (`AddOutputCache()` / `UseOutputCache()`, introduced in .NET 7+ and enhanced in .NET 9/10) is **server-controlled**, works for all HTTP clients regardless of client headers, supports **cache stampede protection** (locking so only one request recomputes an expired key), and supports **tag-based invalidation** (`EvictByTagAsync`).

**Detailed Explanation:**
- **Response Caching:** Only caches `GET`/`HEAD` 200 responses, ignores requests with `Authorization` headers or cookies, and is easily bypassed by browsers pressing Ctrl+F5.
- **Output Caching:** Caches the full HTTP response on the server (in-memory by default, or Redis via `AddStackExchangeRedisOutputCache`). You can cache based on query params, headers, or custom policies, and invalidate groups of cached endpoints immediately when data changes (e.g., evicting `"products"` tag on `POST /products`).

**Practical Example:**
For a public product catalog endpoint `GET /api/products`, Output Caching with a 5-minute TTL and tag `"products"` serves thousands of requests/sec from RAM, and `POST /api/products` calls `cacheStore.EvictByTagAsync("products", ct)` to clear stale data immediately.

**Code Example:**
```csharp
// Program.cs
builder.Services.AddOutputCache(options =>
{
    options.AddPolicy("ProductsPolicy", b => b.Expire(TimeSpan.FromMinutes(5)).Tag("products"));
});
app.UseOutputCache();

// Endpoint
app.MapGet("/api/products", async (IProductService svc) => await svc.GetAllAsync())
   .CacheOutput("ProductsPolicy");

app.MapPost("/api/products", async (IProductService svc, IOutputCacheStore cache, CancellationToken ct) =>
{
    await svc.CreateAsync();
    await cache.EvictByTagAsync("products", ct); // Invalidate cache!
    return Results.Created();
});
```

**Follow-up Questions:**
- *Q: What is a Cache Stampede, and how does Output Caching prevent it?*  
  **A:** When a hot cache key expires and 1,000 concurrent requests hit the DB simultaneously. Output Caching uses resource locking so only 1 request hits the DB while the other 999 wait for that result.
- *Q: Can Output Caching cache authenticated responses?*  
  **A:** By default, no (for security). You must explicitly configure `.SetVaryByHeader("Authorization")` or custom policies, and be very careful not to leak User A's data to User B.

**Common Mistake:**
Using `[ResponseCache]` on an authenticated API endpoint expecting server-side caching—Response Caching refuses to cache requests with `Authorization` headers.

---

**Q24. Compare `IMemoryCache`, `IDistributedCache`, and `HybridCache` (.NET 9 / .NET 10).**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
`IMemoryCache` stores objects in the local process RAM—ultra-fast, but not shared across multiple server instances. `IDistributedCache` stores serialized `byte[]` in an external store like Redis—shared across all instances, but requires manual JSON serialization and lacks built-in stampede protection. **`HybridCache`** (introduced in .NET 9) combines both: a fast **L1 in-memory cache** backed by an **L2 distributed cache** (like Redis), with built-in **cache stampede protection** (`GetOrCreateAsync`) and automatic serialization.

**Detailed Explanation:**

| Feature | `IMemoryCache` | `IDistributedCache` | `HybridCache` (.NET 9 / 10) |
| :--- | :--- | :--- | :--- |
| **Storage** | Local server RAM (L1) | External store: Redis, SQL (L2) | Both L1 (RAM) + L2 (Redis/Distributed) |
| **Multi-Instance Sync** | No (each pod has own cache) | Yes (shared across all pods) | Yes (L2 shared; L1 short-lived or invalidated) |
| **Serialization** | None (stores C# object refs) | Manual (`byte[]` / `string` only) | Automatic (configurable serializers) |
| **Stampede Protection** | No (unless using `Lazy<T>`/locks) | No | **Yes** (built-in coalescing in `GetOrCreateAsync`) |
| **Tag Invalidation** | No | No | **Yes** (`RemoveByTagAsync`) |

**Practical Example:**
In a load-balanced Kubernetes cluster, using `HybridCache` lets each pod serve hot lookup data (like State/District lists) from local L1 memory in microseconds while falling back to Redis L2 on pod restarts, without 500 concurrent requests hitting SQL Server on a cache miss.

**Code Example:**
```csharp
// Program.cs: builder.Services.AddHybridCache();
public class StateService(HybridCache cache, AppDbContext db)
{
    public async Task<List<StateDto>> GetStatesAsync(CancellationToken ct)
    {
        return await cache.GetOrCreateAsync(
            "states:all",
            async token => await db.States.AsNoTracking()
                                 .Select(s => new StateDto(s.Id, s.Name))
                                 .ToListAsync(token),
            new HybridCacheEntryOptions { Expiration = TimeSpan.FromHours(1) },
            tags: ["lookups"],
            cancellationToken: ct);
    }
}
```

**Follow-up Questions:**
- *Q: If you update a value in `HybridCache` on Server A, does Server B's L1 cache update immediately?*  
  **A:** Not automatically unless you configure backplane/invalidation or keep `LocalCacheExpiration` shorter than `Expiration`.
- *Q: What happens if you mutate an object returned by `IMemoryCache`?*  
  **A:** Because `IMemoryCache` stores object references, mutating it corrupts the cached copy for all other threads! `HybridCache` avoids this by default for immutable/serialized types.

**Common Mistake:**
Using `IMemoryCache` for user-specific state (like shopping carts or OTPs) in a multi-instance production environment—users get different results depending on which server the load balancer routes them to.

---

**Q25. How does Rate Limiting work in .NET (`System.Threading.RateLimiting`)? Explain the 4 built-in algorithms.**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Frequently Asked

**Interview Answer:**
ASP.NET Core has built-in Rate Limiting middleware (`AddRateLimiter()` / `UseRateLimiter()`) to protect APIs from abuse, brute-force attacks, and traffic spikes, returning `429 Too Many Requests` when limits are exceeded. It provides four algorithms: **Fixed Window** (resets count every N seconds), **Sliding Window** (smooths boundary bursts across segments), **Token Bucket** (allows controlled bursts while refilling tokens steadily), and **Concurrency** (limits simultaneous in-flight requests).

**Detailed Explanation:**
1. **Fixed Window:** E.g., 100 requests per 1 minute. *Weakness:* A client can send 100 requests at 00:59 and 100 more at 01:01 (200 in 2 seconds).
2. **Sliding Window:** Divides the window into segments (e.g., 1 minute divided into 6 segments of 10s), smoothly rolling the quota forward to prevent boundary spikes.
3. **Token Bucket:** A bucket holds max `TokenLimit` tokens and refills `TokensPerPeriod` every interval. Great when you want steady average throughput *plus* occasional legitimate bursts.
4. **Concurrency:** Limits how many requests are executing *right now* (e.g., max 10 concurrent report-generation requests), regardless of time.

**Practical Example:**
Use a **Fixed/Sliding Window** partitioned by IP address on `/api/auth/login` (e.g., 5 attempts/minute) to stop credential stuffing, and a **Concurrency Limiter** on `/api/reports/export-pdf` to protect server CPU/RAM.

**Code Example:**
```csharp
builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
    options.AddFixedWindowLimiter("auth-limit", opt =>
    {
        opt.PermitLimit = 5;
        opt.Window = TimeSpan.FromMinutes(1);
        opt.QueueLimit = 0;
    });
});

app.UseRateLimiter();
app.MapPost("/api/auth/login", () => Results.Ok()).RequireRateLimiting("auth-limit");
```

**Follow-up Questions:**
- *Q: How do you rate-limit per user or per IP instead of globally?*  
  **A:** Use `RateLimitPartition.GetFixedWindowLimiter(partitionKey, ...)` inside `AddPolicy`, where `partitionKey` is `httpContext.User.Identity?.Name` or `httpContext.Connection.RemoteIpAddress`.
- *Q: Is ASP.NET Core's built-in rate limiter distributed across multiple servers?*  
  **A:** No, it is in-memory per instance. For multi-pod distributed rate limiting, use Redis-backed rate limiting or an API Gateway (YARP/Azure APIM/Nginx).

**Common Mistake:**
Applying a global rate limiter without partitioning by IP/User, which means one abusive user consumes the entire quota and blocks all legitimate users!

---

**Q26. How do you secure an ASP.NET Core Web API? (HTTPS, JWT Bearer, Input Validation, Security Headers)**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
Securing a Web API requires defense-in-depth: enforcing **HTTPS + HSTS** for transport encryption, authenticating stateless clients with **JWT Bearer tokens** (validating signature, issuer, audience, and lifetime), enforcing **Authorization** policies/roles, performing strict **Input Validation** (plus parameterized EF Core/SQL queries to prevent SQL Injection), and adding **Security Headers** (`X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Content-Security-Policy`) while removing server fingerprinting headers like `Server: Kestrel`.

**Detailed Explanation:**
- **JWT Bearer:** Use `AddAuthentication(JwtBearerDefaults.AuthenticationScheme).AddJwtBearer(...)`. Always set `ValidateIssuer = true`, `ValidateAudience = true`, `ValidateLifetime = true`, `ValidateIssuerSigningKey = true`, and set `ClockSkew = TimeSpan.Zero` (default is 5 minutes, meaning expired tokens stay valid for 5 extra minutes!).
- **Secrets:** Never hardcode JWT signing keys in `Program.cs` or `appsettings.json`—use User Secrets locally and Azure Key Vault / Environment Variables in production.
- **Security Headers:** Can be added via custom middleware (`X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`) and `builder.WebHost.ConfigureKestrel(o => o.AddServerHeader = false)`.

**Practical Example:**
In an enterprise portal, combining short-lived JWT access tokens (15 mins) with secure `HttpOnly` refresh tokens stored hashed in SQL Server balances security and UX.

**Code Example:**
```csharp
builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,
            ClockSkew = TimeSpan.Zero,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidAudience = builder.Configuration["Jwt:Audience"],
            IssuerSigningKey = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]!))
        };
    });
```

**Follow-up Questions:**
- *Q: Where should an Angular/React SPA store JWTs?*  
  **A:** Ideally in `HttpOnly; Secure; SameSite=Strict` cookies (to prevent XSS token theft), or in memory with a silent refresh flow—avoid `localStorage` for high-security apps.
- *Q: How do you revoke a JWT before it expires?*  
  **A:** JWTs are stateless, so you either keep lifetimes short (5–15 min) + revoke the refresh token in DB, or maintain a fast Redis denylist (`jti` claim) checked during token validation.

**Common Mistake:**
Leaving `ClockSkew` at its default 5 minutes and wondering why a 1-minute test token is still accepted for 6 minutes.

---

**Q27. Explain IIS Hosting and Deployment for ASP.NET Core (In-Process vs Out-of-Process, ANCM, `web.config`).**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Frequently Asked

**Interview Answer:**
When hosting ASP.NET Core on Windows IIS, IIS acts as a reverse proxy using the **ASP.NET Core Module (ANCM)**, configured via a generated `web.config`. There are two hosting models: **In-Process** (default, runs the .NET CLR directly inside the IIS worker process `w3wp.exe` for maximum throughput) and **Out-of-Process** (IIS forwards HTTP requests over localhost to a separate `dotnet.exe` Kestrel process). In-Process is significantly faster because it avoids localhost socket hopping.

**Detailed Explanation:**
- **In-Process (`hostingModel="inprocess"`):** Uses `IISHttpServer` instead of Kestrel. Only one ASP.NET Core app can run per IIS Application Pool.
- **Out-of-Process (`hostingModel="outofprocess"`):** IIS (`w3wp.exe`) forwards requests to Kestrel (`dotnet.exe`). Useful if multiple apps share an app pool or you need Kestrel-specific features, at a slight latency cost.
- **`web.config`:** In ASP.NET Core, `web.config` is *only* for IIS/ANCM configuration (pointing to `dotnet` and your `.dll`, plus stdout logging for startup debugging). It is auto-generated during `dotnet publish`.

**Practical Example:**
At MPOnline or any Windows Server shop, if an API crashes immediately on IIS with `HTTP Error 500.30 - ANCM In-Process Start Failure`, enabling `stdoutLogEnabled="true"` in `web.config` or checking Windows Event Viewer reveals the exact missing runtime or connection string error.

**Code Example:**
```xml
<!-- Auto-generated web.config for IIS In-Process hosting -->
<configuration>
  <system.webServer>
    <handlers>
      <add name="aspNetCore" path="*" verb="*" modules="AspNetCoreModuleV2" resourceType="Unspecified" />
    </handlers>
    <aspNetCore processPath="dotnet" arguments=".\OrderApi.dll"
                stdoutLogEnabled="false" stdoutLogFile=".\logs\stdout"
                hostingModel="inprocess" />
  </system.webServer>
</configuration>
```

**Follow-up Questions:**
- *Q: Do you need the .NET Hosting Bundle installed on the IIS server?*  
  **A:** Yes—unless you publish as **self-contained**, the server needs the ASP.NET Core Hosting Bundle (which includes the .NET Runtime + ANCM).
- *Q: What happens when IIS recycles the App Pool in In-Process mode?*  
  **A:** Both IIS and the .NET app shut down gracefully (`IHostApplicationLifetime.ApplicationStopping`) and restart on the next request.

**Common Mistake:**
Deploying a `.NET 9` app to an IIS server that only has the `.NET 8` Hosting Bundle installed, resulting in `HTTP 500.31 - Failed to load ASP.NET Core runtime`.

---

**Q28. How do you optimize ASP.NET Core Web API performance? (Compression, `AsNoTracking`, Async I/O, Pooling, avoiding Sync-over-Async)**
**Difficulty:** Experienced (2–3 Years)
**Priority:** Must Know

**Interview Answer:**
Web API performance optimization focuses on reducing CPU, memory allocations, network payload, and thread blocking:
1. **Async I/O end-to-end:** Use `async/await` with `CancellationToken` for all DB/HTTP/file calls, and never block with `.Result` or `.Wait()` (sync-over-async).
2. **EF Core `AsNoTracking()` & Projections:** Skip change-tracker overhead on read-only queries and project directly to DTOs.
3. **Response Compression:** Enable Brotli/Gzip (`AddResponseCompression()`) for large JSON payloads.
4. **Pooling:** Use `AddDbContextPool` (reuses `DbContext` instances) and `IHttpClientFactory` (pools `HttpMessageHandler` sockets).
5. **Caching & Serialization:** Use `HybridCache`/`OutputCache` and `System.Text.Json` source generators.

**Detailed Explanation:**
- **Response Compression:** Compresses JSON responses using Brotli (`br`, best compression) or Gzip. Note: When enabling compression over HTTPS, be mindful of BREACH/CRIME attacks if compressing secrets alongside user-controlled input.
- **`AddDbContextPool<AppDbContext>()`:** Instead of allocating a new `DbContext` and its internal metadata per request, EF Core resets and reuses instances from a pool (default 1024).
- **Avoid N+1 Queries & Over-fetching:** Use `.Select(...)`, `.AsSplitQuery()` when needed, and pagination.

**Practical Example:**
Switching a heavy dashboard `GET` endpoint from `.ToList()` + AutoMapper to `.AsNoTracking().Select(...).ToListAsync(ct)` with Brotli compression often cuts response latency by 50–70% and slashes Gen-2 GC pauses.

**Code Example:**
```csharp
builder.Services.AddResponseCompression(options => options.EnableForHttps = true);
builder.Services.AddDbContextPool<AppDbContext>(options =>
    options.UseSqlServer(connectionString));

// Controller action with CancellationToken & AsNoTracking
[HttpGet]
public async Task<IActionResult> GetReport(CancellationToken ct)
{
    var data = await _db.Orders
        .AsNoTracking()
        .Where(o => o.Status == OrderStatus.Completed)
        .Select(o => new OrderSummaryDto(o.Id, o.Total))
        .ToListAsync(ct);
    return Ok(data);
}
```

**Follow-up Questions:**
- *Q: Why pass `CancellationToken ct` to controller actions and EF Core?*  
  **A:** If the client disconnects or cancels the HTTP request, `ct` cancels the in-flight SQL query, freeing up both the DB and API threads immediately.
- *Q: When should you NOT use `AddDbContextPool`?*  
  **A:** If your `DbContext` stores per-request state in fields (like a tenant ID injected via constructor) that isn't reset properly between pooled usages.

**Common Mistake:**
Turning on `EnableForHttps = true` for compression on endpoints that return sensitive tokens/secrets alongside reflected user input, or forgetting `AsNoTracking()` on read-only endpoints.

---

## Level 4 – Tricky and Follow-up Questions

**Q29. What is the Captive Dependency problem, and how do Keyed Services in .NET 8 / 9 / 10 work?**
**Difficulty:** Tricky / Follow-up
**Priority:** Must Know

**Interview Answer:**
A **Captive Dependency** occurs when a longer-lived service (like a `Singleton`) injects a shorter-lived service (like a `Scoped` `DbContext`). Because the Singleton lives for the entire app lifetime, it "captures" that Scoped instance, keeping it alive forever, never disposing it, and causing thread-safety crashes across requests. ASP.NET Core catches this in Development via `ValidateScopes`. **Keyed Services** (introduced in .NET 8 and improved in .NET 9/10) solve a different DI problem: registering multiple implementations of the same interface under distinct keys and resolving a specific one using `[FromKeyedServices("key")]`.

**Detailed Explanation:**
- **Fixing Captive Dependency:**
  1. Never inject `Scoped` into `Singleton`.
  2. Inject `IServiceScopeFactory` (which *is* a Singleton) into the Singleton or `BackgroundService`, create a scope (`using var scope = _scopeFactory.CreateScope()`), and resolve the Scoped service inside that scope.
- **Keyed Services:** Before .NET 8, resolving one of multiple `IPaymentGateway` implementations required injecting `IEnumerable<IPaymentGateway>` and filtering manually. Now you register `AddKeyedScoped<IPaymentGateway, RazorpayGateway>("razorpay")` and inject `[FromKeyedServices("razorpay")] IPaymentGateway gateway`.

**Practical Example:**
A `BackgroundService` (which is a Singleton) running a nightly cleanup job must use `IServiceScopeFactory` to resolve `AppDbContext` safely for each run. Meanwhile, a CheckoutController uses `[FromKeyedServices("upi")]` or `IServiceProvider.GetRequiredKeyedService<IPaymentGateway>(method)` to pick the right payment provider.

**Code Example:**
```csharp
// Fixing Captive Dependency in a Singleton / BackgroundService
public class CleanupJob(IServiceScopeFactory scopeFactory) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken ct)
    {
        using var scope = scopeFactory.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        await db.SaveChangesAsync(ct);
    }
}

// Keyed Services (.NET 8/9/10)
builder.Services.AddKeyedScoped<IPaymentService, UpiPaymentService>("upi");
builder.Services.AddKeyedScoped<IPaymentService, CardPaymentService>("card");

app.MapPost("/pay/upi", ([FromKeyedServices("upi")] IPaymentService svc) => svc.Pay());
```

**Follow-up Questions:**
- *Q: Does `ValidateScopes` run in Production by default?*  
  **A:** No, `ValidateScopes` and `ValidateOnBuild` are enabled by default only in `Development` to avoid startup overhead in Production (though you can enable `ValidateOnBuild` in Production if desired).
- *Q: What if a `Scoped` service injects a `Transient` service? Is that a Captive Dependency?*  
  **A:** Technically the Transient is kept alive for the scope, which is normal and safe—unless the Transient holds unmanaged resources or expects to be fresh on every method call.

**Common Mistake:**
Injecting `IOptionsSnapshot<T>` (which is Scoped!) into a `Singleton` service—this triggers the exact same Captive Dependency exception! Use `IOptionsMonitor<T>` instead.

---

**Q30. What happens when you do Sync-over-Async (`.Result` / `.Wait()`) in ASP.NET Core, and why should you use `IHttpClientFactory` instead of `new HttpClient()`?**
**Difficulty:** Tricky / Follow-up
**Priority:** Must Know

**Interview Answer:**
Calling `.Result` or `.Wait()` on an async `Task` (Sync-over-Async) blocks a .NET ThreadPool thread while waiting for I/O to complete. Under load, all ThreadPool threads get blocked, causing **ThreadPool Starvation**—the API stops accepting new requests and times out with 503s even though CPU usage is low. Similarly, creating `new HttpClient()` per request exhausts OS TCP sockets (**Socket Exhaustion** in `TIME_WAIT` state), while a static `HttpClient` ignores DNS changes. **`IHttpClientFactory`** solves both by pooling underlying `HttpMessageHandler` connections and rotating them every 2 minutes to respect DNS updates.

**Detailed Explanation:**
- **Why Sync-over-Async is deceptive:** Unlike legacy ASP.NET Framework (which had `AspNetSynchronizationContext` and caused immediate deadlocks), ASP.NET Core has *no* `SynchronizationContext`. So `.Result` won't deadlock in dev with 1 user—it silently works in dev and **crashes under load in production** due to ThreadPool starvation!
- **`IHttpClientFactory`:** Manages handler lifetimes (`HandlerLifetime = TimeSpan.FromMinutes(2)`), supports Typed Clients (`AddHttpClient<IGitHubClient, GitHubClient>()`), and integrates cleanly with Polly / `Microsoft.Extensions.Http.Resilience` for retries and circuit breakers.

**Practical Example:**
Calling an external SMS/OTP gateway using `new HttpClient()` inside a loop during a festival traffic spike leaves thousands of sockets in `TIME_WAIT`, crashing outbound network calls. Switching to a Typed Client via `AddHttpClient<ISmsClient, SmsClient>()` eliminates the issue.

**Code Example:**
```csharp
// Typed HttpClient registration
builder.Services.AddHttpClient<IPaymentGatewayClient, PaymentGatewayClient>(client =>
{
    client.BaseAddress = new Uri("https://api.gateway.com/");
    client.Timeout = TimeSpan.FromSeconds(10);
});
```

**Follow-up Questions:**
- *Q: If you inject a Typed `HttpClient` into a `Singleton`, does it respect DNS changes?*  
  **A:** Careful! Typed clients are registered as `Transient`. If injected into a `Singleton`, the `HttpClient` is captured and won't rotate handlers. Use `SocketsHttpHandler` with `PooledConnectionLifetime` on a Singleton `HttpClient` instead.
- *Q: How do you diagnose ThreadPool starvation in production?*  
  **A:** Using `dotnet-counters` (`System.Runtime` -> `ThreadPool Queue Length` climbing rapidly while CPU stays low).

**Common Mistake:**
Wrapping `new HttpClient()` in a `using` block per request—disposing `HttpClient` disposes the underlying socket, which stays in `TIME_WAIT` for up to 4 minutes, causing `SocketException: Only one usage of each socket address is normally permitted`.

---

**Q31. Spot the bug: What are the classic Middleware Ordering traps in ASP.NET Core?**
**Difficulty:** Tricky / Follow-up
**Priority:** Frequently Asked

**Interview Answer:**
Because middleware executes sequentially, misordering causes subtle security or functional bugs:
1. Placing `UseAuthorization()` before `UseAuthentication()` -> Every `[Authorize]` endpoint fails with 401.
2. Placing `UseCors()` before `UseRouting()` or after `UseAuthorization()` -> Preflight `OPTIONS` requests get blocked by Auth (returning 401 instead of 204 with CORS headers).
3. Placing `UseResponseCompression()` *after* `UseStaticFiles()` or `MapControllers()` -> Responses aren't compressed.
4. Placing `UseExceptionHandler()` *after* `UseAuthentication()` or `MapControllers()` -> Exceptions in earlier middleware aren't caught.

**Detailed Explanation:**
Think of middleware order as **Outer-to-Inner**:
- **Outermost:** Diagnostics & Error Handling (`UseExceptionHandler`, `UseHsts`, `UseHttpsRedirection`)
- **Static & Routing:** `UseStaticFiles` -> `UseRouting`
- **Cross-cutting Security:** `UseCors` -> `UseAuthentication` -> `UseAuthorization` -> `UseRateLimiter`
- **Caching & Compression:** `UseResponseCompression` -> `UseOutputCache`
- **Innermost (Terminals):** `MapControllers()`, `MapGet(...)`

**Practical Example:**
A classic interview bug: a React app gets a CORS error on an authorized `POST` endpoint, even though `AddCors` is configured. The culprit is `UseAuthentication()` being registered before `UseCors()`, causing the unauthenticated browser preflight `OPTIONS` request to fail with `401` before CORS middleware ever sees it.

**Code Example:**
```csharp
// WRONG ORDER
// app.UseAuthorization();
// app.UseAuthentication(); // Too late!
// app.UseCors();           // Too late for preflight OPTIONS!

// CORRECT ORDER
app.UseExceptionHandler();
app.UseHttpsRedirection();
app.UseRouting();
app.UseCors("FrontendPolicy");
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();
app.MapControllers();
```

**Follow-up Questions:**
- *Q: Why should `UseStaticFiles()` come before `UseAuthentication()`?*  
  **A:** Public assets (CSS, JS, images) don't need authentication checks, saving unnecessary token parsing on every static file request.
- *Q: Where should `UseOutputCache()` be placed relative to `UseCors()`?*  
  **A:** `UseCors()` must be *before* `UseOutputCache()` so cached responses still receive proper CORS headers.

**Common Mistake:**
Assuming the order of `builder.Services.Add...()` calls affects the middleware order. Service registration order rarely matters (except for multiple implementations of the same interface); **only `app.Use...()` order** controls execution.

---

**Q32. Tricky DI & Binding traps: What happens when you inject `IOptionsSnapshot<T>` into a Singleton, or forget `[ApiController]` on a Controller?**
**Difficulty:** Tricky / Follow-up
**Priority:** Good to Know

**Interview Answer:**
Two classic traps: First, `IOptionsSnapshot<T>` is registered as **Scoped** so it can reload per HTTP request; injecting it into a **Singleton** (or `BackgroundService`) throws a Captive Dependency `InvalidOperationException` in Development—use `IOptionsMonitor<T>` instead. Second, if you forget the `[ApiController]` attribute on a Controller, ASP.NET Core stops inferring `[FromBody]` for complex parameters (binding them from form/query instead, leaving properties null/default), disables automatic `400` validation responses (you must manually check `if (!ModelState.IsValid)`), and stops returning `ProblemDetails` on client errors.

**Detailed Explanation:**
- **`[ApiController]` Behaviors:**
  1. Attribute routing is **required** (cannot use conventional `{controller}/{action}` routes).
  2. Automatic HTTP `400` responses when `ModelState.IsValid` is `false`.
  3. Binding source inference (`[FromBody]` for complex types, `[FromRoute]` for route params, `[FromQuery]` for others).
  4. `ProblemDetails` wrapping for `4xx` status codes (`return NotFound()` automatically wraps in `ProblemDetails`).
- **`IOptionsSnapshot` vs `IOptionsMonitor`:** Use `IOptionsSnapshot` in Controllers/Scoped services; use `IOptionsMonitor` in Singletons/BackgroundServices.

**Practical Example:**
A junior developer creates a `POST /api/users` endpoint, forgets `[ApiController]` and `[FromBody]`, and wonders why `CreateUserDto` always arrives with all properties `null` when testing from Postman.

**Code Example:**
```csharp
// Without [ApiController], 'dto' binds from Query/Form instead of JSON Body unless [FromBody] is added!
[ApiController] // Enables automatic [FromBody] inference + automatic 400 validation
[Route("api/[controller]")]
public class UsersController : ControllerBase
{
    [HttpPost]
    public IActionResult Create(CreateUserDto dto) => Created("", dto);
}
```

**Follow-up Questions:**
- *Q: How do you disable automatic `400` responses while keeping `[ApiController]`?*  
  **A:** Set `options.SuppressModelStateInvalidFilter = true` inside `Configure<ApiBehaviorOptions>(...)`.
- *Q: What if you want to customize the `400` validation response format?*  
  **A:** Configure `ApiBehaviorOptions.InvalidModelStateResponseFactory`.

**Common Mistake:**
Assuming `[Controller]` (MVC base) and `[ApiController]` behave identically—forgetting `[ApiController]` silently breaks JSON body binding and automatic `ModelState` validation.

---

## Quick Revision Cheat Sheet

### 1. Service Lifetimes
- **Transient:** New instance every time. Stateless, lightweight.
- **Scoped:** One per HTTP request. `DbContext`, Repositories, Unit of Work.
- **Singleton:** One per app lifetime. Must be thread-safe. Caches, `IOptionsMonitor`, `IServiceScopeFactory`.
- **Captive Dependency:** Never inject Scoped into Singleton! Use `IServiceScopeFactory`.
- **Keyed Services (.NET 8+):** `AddKeyedScoped<T>("key")` + `[FromKeyedServices("key")]`.

### 2. Ideal Middleware Pipeline Order
1. `UseExceptionHandler()` / `UseHsts()`
2. `UseHttpsRedirection()`
3. `UseStaticFiles()`
4. `UseRouting()`
5. `UseCors()` *(after Routing, before Auth)*
6. `UseAuthentication()`
7. `UseAuthorization()`
8. `UseRateLimiter()` / `UseResponseCompression()` / `UseOutputCache()`
9. `MapControllers()` / `MapGet()`

### 3. Essential HTTP Status Codes
- `200 OK` | `201 Created` (with `Location`) | `204 No Content` (DELETE/PUT)
- `400 Bad Request` (syntax/validation) | `401 Unauthorized` (unauthenticated) | `403 Forbidden` (no permission)
- `404 Not Found` | `409 Conflict` (duplicate/concurrency) | `422 Unprocessable Entity` (domain rule fail)
- `429 Too Many Requests` (rate limit) | `500 Internal Server Error` | `503 Service Unavailable`

### 4. Caching & Performance
- **`IMemoryCache`:** Local RAM only.
- **`IDistributedCache`:** External (Redis), manual serialization, no stampede protection.
- **`HybridCache` (.NET 9/10):** L1 (RAM) + L2 (Redis) + built-in stampede protection + tag invalidation.
- **`OutputCache`:** Server-side HTTP response caching + tags + stampede protection.
- **EF Core Perf:** `AsNoTracking()`, `.Select()` DTO projection, `AddDbContextPool`, Cursor pagination for deep data, `CancellationToken` everywhere, **no `.Result`/`.Wait()`**, use **`IHttpClientFactory`**.

### 5. .NET 9 / .NET 10 Modern Highlights
- `Microsoft.AspNetCore.OpenApi` (`AddOpenApi()` / `MapOpenApi()`) replaces Swashbuckle in default templates.
- `IExceptionHandler` + `AddProblemDetails()` (RFC 9457) for clean global exception handling.
- `TypedResults` + `IEndpointFilter` for type-safe, AOT-friendly Minimal APIs.
- `HybridCache` for L1+L2 caching and `System.Threading.RateLimiting` for built-in rate limiting.
