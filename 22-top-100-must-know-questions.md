# Top 100 Must-Know Interview Questions (Rapid-Fire Revision)

**Target Profile:** 2–3 Years Experience .NET Full-Stack Developer  
**Version Baseline:** .NET 9 / .NET 10 (C# 13/14), EF Core 9/10, MS SQL Server, Angular (Standalone/Signals), React 18/19, Flutter  
**Purpose:** High-speed, 2–4 sentence spoken answers for last-minute revision right before technical interviews. Click any category link to drill deeper into detailed explanations, code examples, and follow-up traps.

---

## Quick Navigation
- [1. C# & .NET Fundamentals (Q1–Q12)](#1-c--net-fundamentals-q1q12)
- [2. OOP & Software Principles (Q13–Q20)](#2-oop--software-principles-q13q20)
- [3. ASP.NET Core, Web API & Legacy Migration (Q21–Q34)](#3-aspnet-core-web-api--legacy-migration-q21q34)
- [4. EF Core & ADO.NET (Q35–Q44)](#4-ef-core--adonet-q35q44)
- [5. MS SQL Server & T-SQL (Q45–Q54)](#5-ms-sql-server--t-sql-q45q54)
- [6. JavaScript & TypeScript (Q55–Q64)](#6-javascript--typescript-q55q64)
- [7. Angular (Q65–Q71)](#7-angular-q65q71)
- [8. React & Frontend Ecosystem (Q72–Q78)](#8-react--frontend-ecosystem-q72q78)
- [9. Dart & Flutter (Q79–Q83)](#9-dart--flutter-q79q83)
- [10. Software Architecture (Q84–Q89)](#10-software-architecture-q84q89)
- [11. Authentication, Authorization & Security (Q90–Q94)](#11-authentication-authorization--security-q90q94)
- [12. Git, Testing & Agile (Q95–Q98)](#12-git-testing--agile-q95q98)
- [13. AI-Assisted Software Development (Q99–Q100)](#13-ai-assisted-software-development-q99q100)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## 1. C# & .NET Fundamentals (Q1–Q12)

**Q1. What is the difference between .NET Framework, .NET Core, and modern .NET (.NET 8/9/10)?**  
**Category:** C# / .NET | **Difficulty:** Beginner  
**Interview Answer:** .NET Framework (up to 4.8) is Windows-only, legacy, and tied to IIS and `System.Web`. .NET Core was its cross-platform, open-source, high-performance rewrite, which unified into modern .NET starting with .NET 5 through .NET 9/10. Modern .NET supports cloud-native microservices, Native AOT (Ahead-of-Time compilation), and unified SDKs for web, desktop, and mobile.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q2. What is the difference between Value Types and Reference Types, and where are they stored?**  
**Category:** C# / .NET | **Difficulty:** Beginner  
**Interview Answer:** Value types (`int`, `bool`, `struct`, `enum`) store their actual data directly, typically on the stack when declared as local variables, and are copied by value. Reference types (`class`, `string`, `array`, `delegate`) store a reference (pointer) on the stack while the actual object lives on the managed heap and is managed by the Garbage Collector (GC). Note that value types declared as fields inside a class live on the heap as part of that class instance.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q3. What are Boxing and Unboxing, and why should you avoid them in hot paths?**  
**Category:** C# / .NET | **Difficulty:** Intermediate  
**Interview Answer:** Boxing is the implicit conversion of a value type to `object` or an interface type, which allocates a new object on the managed heap and copies the value into it. Unboxing is the explicit extraction of that value type back from the heap object. Frequent boxing/unboxing in loops creates unnecessary heap allocations and GC pressure, which you avoid by using generic collections like `List<T>` instead of `ArrayList`.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q4. Why is `string` immutable in C#, and when should you use `StringBuilder`?**  
**Category:** C# / .NET | **Difficulty:** Beginner  
**Interview Answer:** `string` is immutable so it is thread-safe, secure for keys/paths, and safe for string interning in the CLR (Common Language Runtime) without side effects. Any modification creates a brand-new `string` allocation on the heap. When concatenating strings inside a loop or building large dynamic strings, use `StringBuilder`, which mutates an internal character buffer and avoids O(n²) memory allocations.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q5. What is the difference between `IEnumerable<T>`, `ICollection<T>`, and `IQueryable<T>`?**  
**Category:** C# / .NET | **Difficulty:** Intermediate  
**Interview Answer:** `IEnumerable<T>` represents a forward-only, read-only sequence evaluated in-memory using LINQ-to-Objects. `ICollection<T>` extends `IEnumerable<T>` by adding `Count`, `Add`, and `Remove` capabilities. `IQueryable<T>` builds an expression tree that is translated by a provider (like EF Core) into SQL and executed on the database server, filtering data before it ever reaches application memory.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q6. What is the difference between `record`, `class`, and `struct` in C#?**  
**Category:** C# / .NET | **Difficulty:** Intermediate  
**Interview Answer:** A `class` is a reference type with reference equality by default, suited for mutable entities and services. A `struct` is a value type suited for small, short-lived data without inheritance. A `record` (or `record class`) is a reference type optimized for immutable DTOs (Data Transfer Objects) with built-in value-based equality, `with`-expression non-destructive mutation, and clean `ToString()` formatting (`record struct` provides the same for value types).  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q7. How does `async`/`await` work internally, and what is the difference between `Task` and `ValueTask`?**  
**Category:** C# / .NET | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** `async`/`await` compiles a method into a state machine that yields control back to the caller when awaiting an incomplete I/O operation, freeing the thread instead of blocking it. `Task` is a reference type allocated on the heap and can be awaited multiple times or shared across callers. `ValueTask` is a struct that avoids heap allocation when an async method frequently completes synchronously (e.g., reading from an in-memory cache), though it should only be awaited once.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q8. Why should you never use `.Result` or `.Wait()` on a `Task` in ASP.NET or UI code?**  
**Category:** C# / .NET | **Difficulty:** Tricky / Follow-up  
**Interview Answer:** Calling `.Result` or `.Wait()` blocks the current thread synchronously until the task finishes, causing thread-pool starvation under load. In environments with a `SynchronizationContext` (like legacy ASP.NET MVC 5 or WinForms/WPF), it causes a deadlock because the blocked thread holds the context while the awaited continuation waits for that same context to resume. Always use `async`/`await` all the way down.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q9. How does Garbage Collection (GC) work in .NET, and what is the `IDisposable` pattern?**  
**Category:** C# / .NET | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** The .NET GC is generational (Gen 0 for short-lived objects, Gen 1 as a buffer, Gen 2 for long-lived objects, plus the Large Object Heap for objects ≥ 85 KB), freeing unreachable managed memory automatically. However, GC does not deterministically release unmanaged resources like database connections, file handles, or sockets. Implementing `IDisposable` (or `IAsyncDisposable`) and wrapping instances in `using` blocks guarantees deterministic cleanup as soon as scope exits.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q10. What is the difference between `const` and `readonly` (and `static readonly`)?**  
**Category:** C# / .NET | **Difficulty:** Beginner  
**Interview Answer:** `const` is a compile-time constant whose value is baked directly into the caller's IL (Intermediate Language) and can only hold primitives or strings. `readonly` is a runtime constant evaluated when an object is constructed (or when a type loads for `static readonly`), supporting any type including reference types. If a `const` in a library changes, dependent assemblies must be recompiled to see the new value, whereas `static readonly` is resolved at runtime.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q11. What are `Span<T>` and `Memory<T>`, and when do you use them?**  
**Category:** C# / .NET | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** `Span<T>` is a `ref struct` that provides a type-safe, zero-allocation window over contiguous memory (managed arrays, stackalloc buffers, or unmanaged memory), drastically reducing allocations during string/buffer parsing. Because `Span<T>` lives strictly on the stack, it cannot be stored as a field in a class or used across `await` boundaries. `Memory<T>` is its heap-safe counterpart that can be stored in classes and passed into `async` methods.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

**Q12. What is the difference between `throw;` and `throw ex;` inside a `catch` block?**  
**Category:** C# / .NET | **Difficulty:** Tricky / Follow-up  
**Interview Answer:** `throw;` rethrows the original exception while preserving its complete original stack trace, making production debugging accurate. `throw ex;` resets the stack trace to the current `catch` block line, hiding the actual method where the failure originated. You should always use `throw;` unless you are intentionally wrapping the exception in a new custom exception with `ex` passed as the `InnerException`.  
[See 01-csharp-and-dotnet-fundamentals.md](./01-csharp-and-dotnet-fundamentals.md)

---

## 2. OOP & Software Principles (Q13–Q20)

**Q13. What are the 4 pillars of OOP, and how do you apply them in a .NET backend?**  
**Category:** OOP / SOLID | **Difficulty:** Beginner  
**Interview Answer:** The four pillars are Encapsulation (hiding internal state behind controlled methods/properties), Abstraction (exposing essential contracts via interfaces/abstract classes), Inheritance (reusing and extending base behavior), and Polymorphism (invoking different implementations through a common base or interface). In .NET backends, we encapsulate domain rules inside entities, abstract repositories/services behind interfaces, and use polymorphism for strategy-based workflows like payment or notification handlers.  
[See 02-oop-and-software-principles.md](./02-oop-and-software-principles.md)

**Q14. What is the difference between an `interface` and an `abstract class` in modern C#?**  
**Category:** OOP / SOLID | **Difficulty:** Intermediate  
**Interview Answer:** An `abstract class` can hold instance state (fields, constructors) and shared base logic, and a class can inherit from only one abstract class (`is-a` relationship). An `interface` defines a pure behavioral contract (`can-do`), supports multiple inheritance, and since C# 8 can include default method implementations, though it still cannot hold instance fields. Prefer interfaces for Dependency Injection (DI) and decoupling, and abstract classes when sharing common base state and template logic.  
[See 02-oop-and-software-principles.md](./02-oop-and-software-principles.md)

**Q15. Explain the SOLID principles briefly with practical .NET examples.**  
**Category:** OOP / SOLID | **Difficulty:** Intermediate  
**Interview Answer:** Single Responsibility (one reason to change—separate controller, service, and repository), Open/Closed (extend behavior without editing existing code—add a new `IPaymentProcessor` instead of `if/else` chains), Liskov Substitution (subtypes must honor base contracts without throwing unexpected `NotImplementedException`), Interface Segregation (split fat interfaces into focused ones like `IReadRepo` and `IWriteRepo`), and Dependency Inversion (depend on abstractions injected via DI, not concrete classes).  
[See 02-oop-and-software-principles.md](./02-oop-and-software-principles.md)

**Q16. What is the difference between Method Overloading (Compile-time) and Method Overriding (Runtime Polymorphism)?**  
**Category:** OOP / SOLID | **Difficulty:** Beginner  
**Interview Answer:** Method overloading occurs in the same class (or derived class) with the same method name but different parameter lists, and the compiler resolves which one to call at compile time. Method overriding uses `virtual`/`abstract` in the base class and `override` in the derived class with the exact same signature, and the CLR dispatches the call at runtime based on the actual object type. Note that `new` in a derived method hides the base method rather than overriding it.  
[See 02-oop-and-software-principles.md](./02-oop-and-software-principles.md)

**Q17. Why should you favor Composition over Inheritance?**  
**Category:** OOP / SOLID | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Deep inheritance hierarchies create tight coupling, fragile base classes, and rigid single-inheritance limits where unrelated subclasses inherit unwanted methods. Composition builds complex behavior by injecting small, focused dependencies (like `ILogger`, `IEmailSender`, or strategy classes) at runtime. It makes unit testing trivial via mocking and adheres naturally to the Open/Closed and Single Responsibility principles.  
[See 02-oop-and-software-principles.md](./02-oop-and-software-principles.md)

**Q18. What is Dependency Injection (DI), and how does it relate to Inversion of Control (IoC)?**  
**Category:** OOP / SOLID | **Difficulty:** Beginner  
**Interview Answer:** IoC is the broader design principle where the framework—not your class—controls object creation and lifecycle. DI is the specific pattern used to implement IoC by passing dependencies into a class (typically via constructor injection) rather than instantiating them with `new`. This decouples components, centralizes lifetime management, and allows swapping real implementations with mocks during testing.  
[See 02-oop-and-software-principles.md](./02-oop-and-software-principles.md)

**Q19. Name 3 common Design Patterns you have used in production .NET projects.**  
**Category:** OOP / SOLID | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** First, the **Strategy Pattern** (via DI-registered interfaces) to swap business rules like merit calculation or export formats (PDF/Excel) without `switch` statements. Second, the **Repository / Unit of Work Pattern** (or CQRS handlers with MediatR) to isolate data access and coordinate transactions. Third, the **Decorator Pattern** (or ASP.NET middleware) to layer caching, logging, or retry policies around existing services cleanly.  
[See 02-oop-and-software-principles.md](./02-oop-and-software-principles.md)

**Q20. What is the difference between `==` and `.Equals()`, and why does overriding `GetHashCode()` matter?**  
**Category:** OOP / SOLID | **Difficulty:** Tricky / Follow-up  
**Interview Answer:** For reference types (except `string` and `record`), `==` checks reference equality by default, while `.Equals()` can be overridden for value equality. Whenever you override `Equals()`, you must also override `GetHashCode()` so equal objects always produce the same hash code. If you don't, hash-based collections like `Dictionary<TKey, TValue>` and `HashSet<T>` will fail to locate keys even when `Equals()` returns `true`.  
[See 02-oop-and-software-principles.md](./02-oop-and-software-principles.md)

---

## 3. ASP.NET Core, Web API & Legacy Migration (Q21–Q34)

**Q21. Explain the ASP.NET Core Middleware pipeline and how request/response flow works.**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Intermediate  
**Interview Answer:** Middleware components are chained delegates registered in `Program.cs` that process every HTTP request in registration order and the response in reverse order. Each middleware can inspect/modify the `HttpContext`, call `await next()` to pass control down the pipeline, or short-circuit the request (e.g., returning `401 Unauthorized` or a cached response). Order is critical—for example, `UseExceptionHandler`, `UseRouting`, `UseCors`, `UseAuthentication`, and `UseAuthorization` must be sequenced properly.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q22. What are the three DI service lifetimes in ASP.NET Core, and what is a Captive Dependency?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** **Transient** creates a new instance every time it is requested; **Scoped** creates one instance per HTTP request (ideal for `DbContext`); and **Singleton** creates one instance for the entire application lifetime. A **Captive Dependency** happens when a Singleton service injects a Scoped service (like `DbContext`), trapping the scoped instance for the app's lifetime and causing concurrency bugs or stale data. ASP.NET Core's scope validation catches this in Development if enabled.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q23. What is the difference between `app.Use()`, `app.Run()`, and `app.Map()`?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Intermediate  
**Interview Answer:** `app.Use()` registers middleware that can execute logic before and after calling `next()` to continue the pipeline. `app.Run()` registers a terminal middleware that does not call `next()` and always short-circuits the pipeline. `app.Map()` branches the pipeline based on a matching request path prefix (like `/health` or `/admin`).  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q24. How do you implement Global Exception Handling in modern ASP.NET Core (.NET 8/9/10)?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Instead of scattering `try/catch` blocks across controllers, you register a centralized handler using `IExceptionHandler` (introduced in .NET 8) along with `app.UseExceptionHandler()` and `AddProblemDetails()`. `IExceptionHandler.TryHandleAsync` logs the full error with correlation IDs and maps domain exceptions to standardized RFC 9457 `ProblemDetails` JSON responses with proper HTTP status codes (`400`, `404`, `409`, `500`).  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q25. What is the difference between Controllers (`[ApiController]`) and Minimal APIs?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Intermediate  
**Interview Answer:** Controller-based APIs organize endpoints into classes inheriting `ControllerBase` with attributes, model binding, and filters—great for large enterprise APIs with complex conventions. Minimal APIs (`app.MapGet`, `app.MapPost`) define endpoints as lightweight lambda/method handlers with lower overhead, faster startup, and Native AOT compatibility. In .NET 9/10, Minimal APIs also support endpoint filters, route groups, and OpenAPI generation natively.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q26. How do Filters in ASP.NET Core differ from Middleware?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Middleware runs for every HTTP request at the low-level `HttpContext` layer, independent of MVC/endpoints. Filters (Authorization, Resource, Action, Exception, Result) run inside the MVC/Endpoint invocation pipeline after routing and model binding, giving them access to `ModelState`, action arguments, and controller metadata. Use middleware for cross-cutting concerns like CORS, compression, and global exception handling, and filters for endpoint-specific validation or auditing.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q27. Explain `IActionResult` vs `ActionResult<T>` vs `Results` / `TypedResults` in Web API.**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Intermediate  
**Interview Answer:** `IActionResult` allows returning any HTTP status result (`Ok()`, `NotFound()`, `BadRequest()`) without specifying the payload type in the signature. `ActionResult<T>` combines `IActionResult` with a strongly typed return value `T`, enabling implicit conversion and automatic OpenAPI/Swagger schema generation. For Minimal APIs, `TypedResults` returns strongly typed `IResult` objects that are both AOT-friendly and easy to unit-test directly.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q28. How does Model Binding and Validation work in ASP.NET Core (`[FromBody]`, `[FromQuery]`, `[FromRoute]`)?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Beginner  
**Interview Answer:** Model binding maps incoming HTTP data from route parameters (`[FromRoute]`), query strings (`[FromQuery]`), headers (`[FromHeader]`), or JSON bodies (`[FromBody]`) into C# parameters. With `[ApiController]`, ASP.NET Core automatically infers binding sources and validates Data Annotations (or FluentValidation), returning a `400 Bad Request` with `ValidationProblemDetails` if `ModelState.IsValid` is false.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q29. What is `IOptions<T>` vs `IOptionsSnapshot<T>` vs `IOptionsMonitor<T>`?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** `IOptions<T>` is registered as a Singleton and reads configuration once at startup, never reflecting runtime changes. `IOptionsSnapshot<T>` is Scoped, so it reloads updated `appsettings.json` values on each new HTTP request. `IOptionsMonitor<T>` is a Singleton that supports live configuration reloads via `CurrentValue` and change-notification callbacks, making it ideal for background services.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q30. How do you prevent Socket Exhaustion and DNS staleness when calling external APIs in .NET?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Never instantiate `new HttpClient()` per request (which causes `TIME_WAIT` port exhaustion) or keep a single static `HttpClient` forever (which ignores DNS changes). Instead, use `IHttpClientFactory` (via `AddHttpClient<TClient>()`), which pools underlying `HttpMessageHandler` connections and rotates them periodically to respect DNS TTLs. Combine it with `Microsoft.Extensions.Http.Resilience` (Polly) for retries and circuit breakers.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q31. How do you implement Rate Limiting and Output Caching in modern ASP.NET Core?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Since .NET 7+, ASP.NET Core includes built-in rate-limiting middleware (`AddRateLimiter` + `UseRateLimiter`) supporting Fixed Window, Sliding Window, Token Bucket, and Concurrency limiters—essential for protecting public portals from spikes and abuse. For read-heavy endpoints, `AddOutputCache` caches entire HTTP responses on the server (or in Redis) with tag-based invalidation, replacing older `ResponseCache` limitations.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q32. What are `BackgroundService` / `IHostedService` and `Channel<T>` used for?**  
**Category:** ASP.NET Core / Web API | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** `BackgroundService` (implementing `IHostedService`) runs long-lived background tasks inside the ASP.NET Core host, such as queue consumers, scheduled cleanup jobs, or report generation. Pairing it with `System.Threading.Channels.Channel<T>` lets HTTP endpoints enqueue work in-memory and return `202 Accepted` immediately while the background worker processes items asynchronously. Note that if you need `DbContext` inside a `BackgroundService`, you must inject `IServiceScopeFactory` and create a scope per job.  
[See 05-aspnet-core-and-web-api.md](./05-aspnet-core-and-web-api.md)

**Q33. What are the main pain points of ASP.NET Web Forms, and how do you migrate it to .NET 9/10 + Angular/React?**  
**Category:** Legacy Migration (Web Forms) | **Difficulty:** Intermediate  
**Interview Answer:** Web Forms relies on `ViewState` (bloating payloads), tight coupling to `System.Web` and IIS, server-side page lifecycle events, and poor testability. When migrating to .NET 9/10 Web API + Angular/React, you extract business logic and stored-procedure calls into clean REST endpoints, replace `ViewState`/Session with stateless JWT or OIDC tokens, and rebuild the UI as an SPA. For large portals, use the Strangler Fig pattern with YARP (Yet Another Reverse Proxy) to migrate module by module without downtime.  
[See 03-aspnet-web-forms.md](./03-aspnet-web-forms.md)

**Q34. What are the key differences between ASP.NET MVC 5 (.NET Framework) and ASP.NET Core?**  
**Category:** Legacy Migration (MVC) | **Difficulty:** Intermediate  
**Interview Answer:** MVC 5 is Windows/IIS-only, uses separate `Controller` and `ApiController` pipelines, relies on `Global.asax` and `Web.config`, and lacks built-in DI. ASP.NET Core unifies MVC and Web API into a single lightweight pipeline on Kestrel, uses `Program.cs` and `appsettings.json`, ships with first-class DI, and runs cross-platform with dramatically higher throughput.  
[See 04-aspnet-mvc.md](./04-aspnet-mvc.md)

---

## 4. EF Core & ADO.NET (Q35–Q44)

**Q35. When would you choose ADO.NET or Dapper over Entity Framework Core?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Intermediate  
**Interview Answer:** EF Core is ideal for 80–90% of CRUD operations, domain modeling, migrations, and rapid development. However, ADO.NET (`SqlConnection`, `SqlCommand`, `SqlBulkCopy`) or Dapper excels in bulk inserts/updates, complex legacy stored procedures returning multiple result sets, or ultra-latency-sensitive reporting queries. In real-world .NET apps, combining EF Core for writes with Dapper or raw SQL for heavy read dashboards gives the best of both worlds.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q36. What is the N+1 Query Problem in EF Core, and how do you fix it?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** The N+1 problem occurs when you fetch `N` parent records in 1 query and then trigger `N` separate SQL queries inside a loop to load each parent's child collection (common with lazy loading). You fix it by eager loading with `.Include()` / `.ThenInclude()`, or even better, projecting only the needed fields using `.Select()` into a DTO, which generates a single optimized SQL `JOIN`. For multi-collection includes, use `.AsSplitQuery()` to avoid Cartesian explosion.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q37. What is `AsNoTracking()` and `AsNoTrackingWithIdentityResolution()`, and when should you use them?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Intermediate  
**Interview Answer:** By default, EF Core's Change Tracker snapshots every queried entity so it can detect updates on `SaveChanges()`. For read-only API endpoints, adding `.AsNoTracking()` skips change-tracker snapshots, significantly reducing memory usage and CPU overhead. Use `.AsNoTrackingWithIdentityResolution()` when you still want read-only performance but need EF Core to deduplicate shared navigation instances (e.g., multiple orders pointing to the same `Customer`).  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q38. Explain Eager Loading, Explicit Loading, and Lazy Loading in EF Core.**  
**Category:** EF Core / ADO.NET | **Difficulty:** Intermediate  
**Interview Answer:** **Eager Loading** fetches related entities upfront in the initial query via `.Include()` and `.ThenInclude()`. **Explicit Loading** loads related data on demand using `context.Entry(entity).Collection(...).LoadAsync()`. **Lazy Loading** (disabled by default in EF Core) automatically queries navigation properties when accessed, which frequently causes hidden N+1 queries and serialization loops in Web APIs—so avoid it in backend APIs.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q39. How do `ExecuteUpdateAsync` and `ExecuteDeleteAsync` improve EF Core performance?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Traditionally, updating or deleting 10,000 rows in EF Core required loading all entities into memory, modifying them, and issuing 10,000 individual statements on `SaveChanges()`. `ExecuteUpdateAsync` and `ExecuteDeleteAsync` (EF Core 7+) execute a single set-based `UPDATE` or `DELETE` directly in SQL Server without loading entities or touching the Change Tracker. Note that they execute immediately and bypass `SaveChanges()` interceptors and concurrency tokens unless explicitly handled.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q40. How do you handle Optimistic Concurrency Conflicts in EF Core?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Optimistic concurrency assumes conflicts are rare and checks at `SaveChanges()` time that the row wasn't modified since it was read. In SQL Server + EF Core, you add a `byte[] RowVersion` property marked with `[Timestamp]` (or `.IsRowVersion()`), which maps to SQL Server's `rowversion` column and adds `WHERE RowVersion = @original` to `UPDATE`/`DELETE` statements. If 0 rows are affected, EF Core throws `DbUpdateConcurrencyException`, which you catch to return `409 Conflict` or merge values.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q41. What is the difference between `IEnumerable` and `IQueryable` when querying a `DbContext`?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Tricky / Follow-up  
**Interview Answer:** Filtering on `IQueryable<T>` (like `dbContext.Users.Where(u => u.IsActive)`) builds an expression tree that EF Core translates into a SQL `WHERE` clause executed in the database. If you cast to `IEnumerable<T>` (or call `.ToList()`) *before* `.Where()`, EF Core pulls the entire table into application memory and filters in C#, which can crash production servers on large tables.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q42. How do you implement Soft Deletes and Multi-Tenancy cleanly in EF Core?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Use **Global Query Filters** (`modelBuilder.Entity<T>().HasQueryFilter(e => !e.IsDeleted)`) so every LINQ query automatically excludes soft-deleted rows (or filters by `TenantId`). Combine this with a `SaveChangesInterceptor` that intercepts `EntityState.Deleted` and converts it to `EntityState.Modified` with `IsDeleted = true`. When an admin genuinely needs deleted records, use `.IgnoreQueryFilters()`.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q43. How do `FromSql` / `FromSqlInterpolated` prevent SQL Injection compared to `FromSqlRaw`?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Tricky / Follow-up  
**Interview Answer:** `FromSql($"SELECT * FROM Users WHERE Id = {id}")` uses `FormattableString` interpolation and automatically converts `{id}` into a parameterized SQL parameter (`@p0`), preventing SQL injection. `FromSqlRaw` takes a plain `string`, so if you concatenate user input into it using `$"..."`, it is vulnerable to SQL injection unless you explicitly pass `SqlParameter` arguments. Always prefer `FromSql` (EF Core 7+) or parameterized `FromSqlRaw`.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

**Q44. Why shouldn't you use `DbContext` concurrently across multiple `Task.WhenAll` threads?**  
**Category:** EF Core / ADO.NET | **Difficulty:** Tricky / Follow-up  
**Interview Answer:** `DbContext` is not thread-safe; it maintains internal change-tracking state and a single underlying database connection. Running two async queries concurrently on the same `DbContext` instance throws `InvalidOperationException: A second operation was started on this context instance`. To run parallel queries, inject `IDbContextFactory<AppDbContext>` and create a separate `DbContext` per parallel task.  
[See 06-adonet-and-ef-core.md](./06-adonet-and-ef-core.md)

---

## 5. MS SQL Server & T-SQL (Q45–Q54)

**Q45. What is the difference between a Clustered Index and a Non-Clustered Index in SQL Server?**  
**Category:** SQL Server | **Difficulty:** Beginner  
**Interview Answer:** A Clustered Index determines the physical sort order of the actual data rows on disk, so a table can have only **one** clustered index (usually the Primary Key). A Non-Clustered Index is a separate B-Tree structure storing the indexed columns plus a pointer (clustered key or RID) back to the data row, and a table can have many non-clustered indexes. Use `INCLUDE` columns on non-clustered indexes to create covering indexes and avoid expensive Key Lookups.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q46. What is the difference between `DELETE`, `TRUNCATE`, and `DROP`?**  
**Category:** SQL Server | **Difficulty:** Beginner  
**Interview Answer:** `DELETE` is a DML command that removes rows one by one with a `WHERE` clause, logs every row in the transaction log, fires triggers, and does not reset `IDENTITY` values. `TRUNCATE` is a DDL command that removes all rows by deallocating data pages with minimal logging, resets the `IDENTITY` seed, and cannot have a `WHERE` clause or run if referenced by a Foreign Key. `DROP` removes the entire table structure, data, and indexes from the database.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q47. What is the difference between `WHERE` and `HAVING`, and what is SQL's logical query execution order?**  
**Category:** SQL Server | **Difficulty:** Intermediate  
**Interview Answer:** `WHERE` filters individual rows *before* grouping, whereas `HAVING` filters grouped rows *after* `GROUP BY` and aggregate functions (`COUNT`, `SUM`) are evaluated. SQL's logical execution order is: `FROM` → `JOIN` → `WHERE` → `GROUP BY` → `HAVING` → `SELECT` → `DISTINCT` → `ORDER BY` → `TOP/OFFSET`. Understanding this explains why you cannot reference a `SELECT` column alias inside a `WHERE` clause.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q48. Explain `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()` with an example.**  
**Category:** SQL Server | **Difficulty:** Intermediate  
**Interview Answer:** All three are window functions used with `OVER (PARTITION BY ... ORDER BY ...)` to assign rankings without collapsing rows. For tied values like scores `[100, 90, 90, 80]`: `ROW_NUMBER()` assigns `[1, 2, 3, 4]` (unique), `RANK()` assigns `[1, 2, 2, 4]` (leaves a gap), and `DENSE_RANK()` assigns `[1, 2, 2, 3]` (no gap). Use `DENSE_RANK()` for "Nth highest salary" and `ROW_NUMBER()` for deduplication or pagination.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q49. When do you use a CTE (Common Table Expression) vs a Temp Table (`#Temp`) vs a Table Variable (`@Table`)?**  
**Category:** SQL Server | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** A CTE (`WITH cte AS (...)`) is a readable, single-statement inline view (great for recursion or window-function filtering) that doesn't materialize data. A `#Temp` table is stored in `tempdb`, supports indexes and column statistics, and is best for large intermediate datasets reused across multiple steps. A `@Table` variable has scope within a batch and lacks distribution statistics (usually estimating 1 row), so only use it for tiny datasets (under ~100 rows).  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q50. How do you diagnose and optimize a slow SQL Server query?**  
**Category:** SQL Server | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** First, inspect the **Actual Execution Plan** and `SET STATISTICS IO, TIME ON` to spot Table Scans, Key Lookups, high logical reads, or Implicit Conversions. Ensure `WHERE` and `JOIN` predicates are SARGable (don't wrap indexed columns in functions like `YEAR(CreatedDate) = 2025`), add covering indexes (`INCLUDE`), and replace `SELECT *` with explicit columns. Also check for parameter sniffing or stale statistics.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q51. What is Parameter Sniffing in SQL Server, and how do you fix it?**  
**Category:** SQL Server | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Parameter Sniffing occurs when SQL Server compiles and caches a Stored Procedure's execution plan optimized for the *first* parameter value passed (e.g., a rare state with 5 rows), which later performs terribly for a skewed value with 500,000 rows. You can fix it by adding `OPTION (RECOMPILE)` on the skewed statement, using `OPTIMIZE FOR UNKNOWN`, or splitting skewed logic into separate procedures.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q52. What are ACID properties and Transaction Isolation Levels in SQL Server?**  
**Category:** SQL Server | **Difficulty:** Intermediate  
**Interview Answer:** ACID stands for Atomicity (all or nothing), Consistency (valid state), Isolation (concurrent transactions don't corrupt each other), and Durability (committed data survives crashes). SQL Server's default isolation level is `READ COMMITTED` (prevents dirty reads), while `REPEATABLE READ` and `SERIALIZABLE` add stricter locks at the cost of blocking. `READ_COMMITTED_SNAPSHOT` (RCSI) uses row versioning in `tempdb` so readers never block writers—highly recommended for high-concurrency web apps.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q53. What is a Deadlock in SQL Server, and how do you prevent it?**  
**Category:** SQL Server | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** A deadlock happens when Transaction A holds a lock on Table X and waits for Table Y, while Transaction B holds Table Y and waits for Table X; SQL Server detects the cycle and kills the cheaper transaction with error `1205`. Prevent deadlocks by always accessing tables in the exact same order across procedures, keeping transactions short, adding proper indexes to reduce lock duration, and enabling RCSI.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

**Q54. What is the difference between `UNION` and `UNION ALL`, and `INNER JOIN` vs `LEFT JOIN`?**  
**Category:** SQL Server | **Difficulty:** Beginner  
**Interview Answer:** `UNION` combines two result sets and performs an expensive sort/distinct to remove duplicates, whereas `UNION ALL` keeps all rows as-is and is much faster when duplicates aren't possible or desired. `INNER JOIN` returns only rows with matching keys in both tables, while `LEFT JOIN` returns all rows from the left table and `NULL` for unmatched columns from the right table.  
[See 07-ms-sql-server-and-tsql.md](./07-ms-sql-server-and-tsql.md)

---

## 6. JavaScript & TypeScript (Q55–Q64)

**Q55. Explain the JavaScript Event Loop, Call Stack, Microtask Queue, and Macrotask Queue.**  
**Category:** JavaScript | **Difficulty:** Intermediate  
**Interview Answer:** JavaScript is single-threaded and executes synchronous code on the Call Stack. Asynchronous callbacks are queued: `Promise.then`, `queueMicrotask`, and `async`/`await` continuations go to the **Microtask Queue**, while `setTimeout`, `setInterval`, and DOM events go to the **Macrotask Queue**. Whenever the Call Stack empties, the Event Loop drains the *entire* Microtask Queue before picking the next single Macrotask.  
[See 08-javascript.md](./08-javascript.md)

**Q56. What is a Closure in JavaScript, and what is a real-world use case?**  
**Category:** JavaScript | **Difficulty:** Intermediate  
**Interview Answer:** A closure is a function that remembers and retains access to variables from its outer lexical scope even after the outer function has finished executing. Real-world uses include data encapsulation (private counters/state), function factories, debouncing/throttling utilities, and React hooks. Be careful in Angular/React not to capture stale state inside `setInterval` or event listeners without cleanup.  
[See 08-javascript.md](./08-javascript.md)

**Q57. What is the difference between `var`, `let`, and `const`, and what is Hoisting / TDZ?**  
**Category:** JavaScript | **Difficulty:** Beginner  
**Interview Answer:** `var` is function-scoped and hoisted with an initial value of `undefined`, leading to subtle loop and redeclaration bugs. `let` and `const` are block-scoped; although their declarations are hoisted, they remain in the **Temporal Dead Zone (TDZ)** until their declaration line is reached, throwing a `ReferenceError` if accessed early. `const` prevents variable reassignment (though properties of a `const` object can still be mutated).  
[See 08-javascript.md](./08-javascript.md)

**Q58. How does `this` behave in regular functions vs Arrow Functions?**  
**Category:** JavaScript | **Difficulty:** Intermediate  
**Interview Answer:** In a regular function, `this` is determined dynamically by *how* the function is called (the object before the dot, `undefined` in strict mode, or explicitly bound via `call`/`apply`/`bind`). An arrow function does not have its own `this`; instead, it lexically captures `this` from its surrounding scope at definition time. That makes arrow functions ideal for callbacks and class event handlers, though unsuitable for object methods needing dynamic `this`.  
[See 08-javascript.md](./08-javascript.md)

**Q59. Compare `Promise.all`, `Promise.allSettled`, `Promise.race`, and `Promise.any`.**  
**Category:** JavaScript | **Difficulty:** Intermediate  
**Interview Answer:** `Promise.all` resolves when all promises succeed and **rejects immediately** if any single promise fails (fail-fast). `Promise.allSettled` waits for all promises to finish and returns an array of `{ status, value | reason }` objects regardless of failures—ideal for independent dashboard API calls. `Promise.race` settles with the first promise to either resolve or reject, while `Promise.any` resolves with the first *fulfilled* promise (ignoring rejections unless all fail).  
[See 08-javascript.md](./08-javascript.md)

**Q60. What is Debouncing vs Throttling?**  
**Category:** JavaScript | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** **Debouncing** delays execution until a specified pause has elapsed after the *last* event—perfect for search-as-you-type API calls so you only query after the user stops typing. **Throttling** guarantees a function executes at most once every `N` milliseconds during continuous events—ideal for scroll, resize, or infinite-scroll listeners.  
[See 08-javascript.md](./08-javascript.md)

**Q61. In TypeScript, what is the difference between `interface` and `type` alias?**  
**Category:** TypeScript | **Difficulty:** Beginner  
**Interview Answer:** Both can describe object shapes and function signatures, and both can be extended (`extends` vs `&` intersection). However, `interface` supports declaration merging (useful for augmenting library types) and is often preferred for object contracts, whereas `type` can represent primitives, union types (`'pending' | 'approved'`), tuples, and mapped/conditional types. Pick one consistently—typically `interface` for models/contracts and `type` for unions and utility compositions.  
[See 09-typescript.md](./09-typescript.md)

**Q62. What is the difference between `any`, `unknown`, and `never` in TypeScript?**  
**Category:** TypeScript | **Difficulty:** Intermediate  
**Interview Answer:** `any` disables TypeScript's type checking completely and should be avoided. `unknown` is the type-safe counterpart of `any`: it accepts any value, but TypeScript forces you to narrow its type (using `typeof`, `instanceof`, or type guards) before calling methods or accessing properties. `never` represents values that never occur—such as functions that always throw or infinite loops, and exhaustive `switch` checks.  
[See 09-typescript.md](./09-typescript.md)

**Q63. How do Generics and Utility Types (`Partial<T>`, `Pick<T, K>`, `Omit<T, K>`, `Record<K, V>`) help in full-stack apps?**  
**Category:** TypeScript | **Difficulty:** Intermediate  
**Interview Answer:** Generics let you write reusable, type-safe components like `ApiResponse<T>` or `PaginatedResult<T>` that match your .NET backend DTOs. Utility types transform existing interfaces without duplication: `Partial<T>` makes all fields optional (great for `PATCH` payloads), `Pick<T, K>` selects a subset of fields, `Omit<T, K>` excludes fields (like omitting `id` on a create DTO), and `Record<K, V>` types key-value dictionaries.  
[See 09-typescript.md](./09-typescript.md)

**Q64. What are Type Guards and Discriminated Unions in TypeScript?**  
**Category:** TypeScript | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** A Discriminated Union combines multiple object types that share a common literal property (e.g., `status: 'loading' | 'success' | 'error'`), allowing TypeScript to narrow down available properties inside `if`/`switch` blocks automatically. Custom Type Guards (`param is MyType`) let you write runtime validation functions that teach the compiler the narrowed type—essential when validating untrusted JSON from APIs.  
[See 09-typescript.md](./09-typescript.md)

---

## 7. Angular (Q65–Q71)

**Q65. What are Standalone Components in modern Angular, and why did they replace NgModules?**  
**Category:** Angular | **Difficulty:** Beginner  
**Interview Answer:** Standalone Components (`standalone: true`, default in Angular 19+) declare their own `imports` directly instead of requiring registration inside an `NgModule`. This eliminates boilerplate, simplifies lazy loading at the route/component level (`loadComponent`), and improves tree-shaking. While legacy apps still use `NgModule`, all new Angular development uses standalone components with `bootstrapApplication`.  
[See 10-angular.md](./10-angular.md)

**Q66. What are Angular Signals (`signal`, `computed`, `effect`), and how do they differ from RxJS Observables?**  
**Category:** Angular | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Signals are reactive primitives for **synchronous state** (`signal()`), derived values (`computed()`), and side effects (`effect()`) that track dependencies automatically and enable fine-grained, zoneless change detection. RxJS Observables excel at **asynchronous event streams**, HTTP calls, debouncing, and cancellation (`switchMap`). In modern Angular, use RxJS for async streams/HTTP and convert them to Signals at the component boundary with `toSignal()`.  
[See 10-angular.md](./10-angular.md)

**Q67. Explain `Default` vs `OnPush` Change Detection in Angular.**  
**Category:** Angular | **Difficulty:** Intermediate  
**Interview Answer:** With `Default` change detection, Angular checks a component and its entire subtree on every browser event, timer, or HTTP response via Zone.js. With `ChangeDetectionStrategy.OnPush`, Angular only checks the component when an `@Input()` reference changes, an event originates from the component/children, an `async` pipe emits, or a Signal read in the template updates. Always use `OnPush` (and Signals) for scalable enterprise dashboards.  
[See 10-angular.md](./10-angular.md)

**Q68. Compare RxJS flattening operators: `switchMap`, `mergeMap`, `concatMap`, and `exhaustMap`.**  
**Category:** Angular | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** `switchMap` cancels the previous inner observable when a new value arrives—ideal for typeahead search. `mergeMap` runs all inner observables concurrently—good for independent parallel actions. `concatMap` queues them sequentially in order—good for ordered saves/deletes. `exhaustMap` ignores new emissions while an inner observable is active—ideal for preventing double-clicks on a login or payment submit button.  
[See 10-angular.md](./10-angular.md)

**Q69. How do you prevent Memory Leaks from RxJS subscriptions in Angular?**  
**Category:** Angular | **Difficulty:** Intermediate  
**Interview Answer:** Long-lived subscriptions (like `interval`, `ActivatedRoute`, or shared service `Subject`s) keep components in memory if not unsubscribed on destroy. The cleanest modern approach is using the `async` pipe or `toSignal()` in templates, which auto-unsubscribe, or piping with `takeUntilDestroyed()` (introduced in Angular 16+) inside the component.  
[See 10-angular.md](./10-angular.md)

**Q70. What is the difference between Template-Driven Forms and Reactive Forms in Angular?**  
**Category:** Angular | **Difficulty:** Intermediate  
**Interview Answer:** Template-Driven Forms (`ngModel`) define validation and state inside the HTML template, suitable only for very simple forms. Reactive Forms (`FormGroup`, `FormControl`, `FormBuilder`) define the form model, custom validators, and cross-field validation synchronously in TypeScript. Reactive Forms are strongly typed, predictable, and far easier to unit-test—making them standard for complex enterprise portals.  
[See 10-angular.md](./10-angular.md)

**Q71. How do Functional Route Guards and Functional HTTP Interceptors work in modern Angular?**  
**Category:** Angular | **Difficulty:** Intermediate  
**Interview Answer:** Modern Angular replaces class-based `CanActivate` and `HttpInterceptor` boilerplate with lightweight functions (`CanActivateFn`, `HttpInterceptorFn`) that use `inject()` directly. Functional interceptors are registered via `provideHttpClient(withInterceptors([authInterceptor, errorInterceptor]))` to attach Bearer tokens or handle global `401` refreshes cleanly.  
[See 10-angular.md](./10-angular.md)

---

## 8. React & Frontend Ecosystem (Q72–Q78)

**Q72. How do `useState`, `useEffect`, and `useRef` work, and what are the common `useEffect` pitfalls?**  
**Category:** React | **Difficulty:** Beginner  
**Interview Answer:** `useState` stores reactive component state that triggers a re-render on update; `useRef` holds a mutable value (or DOM reference) across renders *without* triggering re-renders. `useEffect` runs side effects after commit based on its dependency array. Common pitfalls include missing dependencies (causing stale closures), forgetting to return a cleanup function for timers/subscriptions, and calling `setState` unconditionally inside `useEffect` causing infinite loops.  
[See 11-react-and-frontend-ecosystem.md](./11-react-and-frontend-ecosystem.md)

**Q73. Why is the `key` prop critical in React lists, and why shouldn't you use array index as `key`?**  
**Category:** React | **Difficulty:** Intermediate  
**Interview Answer:** React uses `key` during reconciliation to uniquely identify which items were added, removed, or reordered between renders. If you use the array `index` as a key on a list that can be sorted, filtered, or have items inserted/deleted, React reuses the wrong component instances, causing corrupted input values and subtle UI state bugs. Always use a stable unique ID from your database (e.g., `item.id`).  
[See 11-react-and-frontend-ecosystem.md](./11-react-and-frontend-ecosystem.md)

**Q74. When should you use `useMemo` and `useCallback` (and `React.memo`), and when are they counterproductive?**  
**Category:** React | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** `useMemo` caches an expensive computed value, `useCallback` stabilizes a function reference across renders, and `React.memo` skips re-rendering a child if its props are shallowly equal. They are useful when passing callbacks to memoized heavy children or guarding expensive calculations, but overusing them on trivial components adds memory and comparison overhead without real gains. Note that React 19's React Compiler automates much of this memoization.  
[See 11-react-and-frontend-ecosystem.md](./11-react-and-frontend-ecosystem.md)

**Q75. How does TanStack Query (React Query) differ from Redux Toolkit (RTK), and when do you use each?**  
**Category:** React | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** **TanStack Query** manages **server state**—fetching, caching, background refetching, deduplication, optimistic updates, and stale-while-revalidate—eliminating boilerplate `useEffect` + loading/error flags. **Redux Toolkit** (or Zustand/Context) manages **client/UI state** like multi-step wizard drafts, theme, or complex cross-page workflows. In modern React + .NET apps, pairing TanStack Query for API data with lightweight Context or RTK for client state is the gold standard.  
[See 11-react-and-frontend-ecosystem.md](./11-react-and-frontend-ecosystem.md)

**Q76. What are React Custom Hooks, and what are the Rules of Hooks?**  
**Category:** React | **Difficulty:** Intermediate  
**Interview Answer:** Custom Hooks (prefixed with `use`, like `useDebounce` or `useAuth`) let you extract and reuse stateful logic across components without changing component hierarchy. The two Rules of Hooks are: only call hooks at the **top level** (never inside loops, conditions, or nested functions so hook call order stays identical across renders), and only call hooks from React function components or other custom hooks.  
[See 11-react-and-frontend-ecosystem.md](./11-react-and-frontend-ecosystem.md)

**Q77. What is Prop Drilling, and how do you solve it?**  
**Category:** React | **Difficulty:** Beginner  
**Interview Answer:** Prop Drilling occurs when you pass data through multiple intermediate components that don't need it just to reach a deeply nested child. You solve it by using **Component Composition** (`children` prop), **React Context** for low-frequency global state (auth user, theme), or a state library / TanStack Query cache for shared data.  
[See 11-react-and-frontend-ecosystem.md](./11-react-and-frontend-ecosystem.md)

**Q78. What is the difference between Controlled and Uncontrolled components in React forms?**  
**Category:** React | **Difficulty:** Intermediate  
**Interview Answer:** In a **Controlled** component, form input values are driven by React state (`value={val}` + `onChange`), giving instant validation and full control on every keystroke. In an **Uncontrolled** component, the DOM itself holds the input value and you read it via `useRef` (or `FormData`) on submit—which libraries like React Hook Form leverage to minimize re-renders in large forms.  
[See 11-react-and-frontend-ecosystem.md](./11-react-and-frontend-ecosystem.md)

---

## 9. Dart & Flutter (Q79–Q83)

**Q79. What is the difference between `StatelessWidget` and `StatefulWidget`, and what are Flutter's 3 trees?**  
**Category:** Dart / Flutter | **Difficulty:** Beginner  
**Interview Answer:** A `StatelessWidget` is immutable and only rebuilds when its parent passes new constructor arguments, whereas a `StatefulWidget` pairs an immutable widget configuration with a mutable `State` object that triggers rebuilds via `setState()`. Internally, Flutter maintains three trees for performance: the **Widget tree** (lightweight immutable blueprint), the **Element tree** (manages lifecycle and links widgets to render objects), and the **RenderObject tree** (handles layout and painting).  
[See 12-dart-and-flutter.md](./12-dart-and-flutter.md)

**Q80. Explain `BuildContext` and the `StatefulWidget` lifecycle (`initState`, `build`, `dispose`).**  
**Category:** Dart / Flutter | **Difficulty:** Intermediate  
**Interview Answer:** `BuildContext` is a handle to a widget's exact location (its `Element`) in the widget tree, used to look up inherited data like `Theme.of(context)` or `Navigator.of(context)`. In a `StatefulWidget`, `initState()` runs once on mount for one-time setup (controllers, initial API calls), `build()` runs whenever state changes and must stay pure/fast, and `dispose()` cleans up `TextEditingController`s, `AnimationController`s, and streams to prevent memory leaks.  
[See 12-dart-and-flutter.md](./12-dart-and-flutter.md)

**Q81. What is the difference between `Future` (`FutureBuilder`) and `Stream` (`StreamBuilder`) in Dart?**  
**Category:** Dart / Flutter | **Difficulty:** Intermediate  
**Interview Answer:** A `Future` represents a single asynchronous value or error that completes once—ideal for one-off REST API calls (`http`/`dio`). A `Stream` delivers a sequence of asynchronous events over time—ideal for real-time notifications, WebSockets, or reactive state updates. `FutureBuilder` and `StreamBuilder` rebuild UI declaratively based on `ConnectionState` and snapshot data, though you should create the `Future` in `initState()` rather than inside `build()` to avoid re-fetching on every rebuild.  
[See 12-dart-and-flutter.md](./12-dart-and-flutter.md)

**Q82. How do you manage State in Flutter (`setState` vs `Provider` vs `Riverpod` vs `BLoC`)?**  
**Category:** Dart / Flutter | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Use `setState()` strictly for local, ephemeral UI state like a tab index or toggle. For app-wide state, `Provider` (built on `InheritedWidget`) is simple for small-to-medium apps, `Riverpod` improves on it with compile-time safety and no `BuildContext` dependency, and `BLoC` (Business Logic Component) enforces strict event-to-state streams ideal for large enterprise teams.  
[See 12-dart-and-flutter.md](./12-dart-and-flutter.md)

**Q83. What are Dart `Isolate`s, and when do you use them instead of `async`/`await`?**  
**Category:** Dart / Flutter | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** `async`/`await` handles non-blocking I/O on Flutter's single UI thread without freezing frames, but heavy CPU work (like parsing a 10 MB JSON payload or compressing images) will still drop frames (jank) if run on the main thread. Dart **Isolates** are independent workers with their own memory heap that communicate via message passing (`Isolate.run()`), allowing true parallel CPU execution at 60/120 fps.  
[See 12-dart-and-flutter.md](./12-dart-and-flutter.md)

---

## 10. Software Architecture (Q84–Q89)

**Q84. Explain Clean Architecture and the Dependency Rule in .NET.**  
**Category:** Architecture | **Difficulty:** Intermediate  
**Interview Answer:** Clean Architecture organizes an application into concentric layers: **Domain** (entities, value objects, domain rules—zero dependencies), **Application** (use cases, CQRS handlers, DTOs, interfaces), **Infrastructure** (EF Core, SQL, Redis, external APIs), and **Presentation/API** (Controllers/Minimal APIs). The **Dependency Rule** states that source code dependencies must always point *inward*, meaning Infrastructure implements interfaces defined in Application/Domain so business logic stays independent of frameworks and databases.  
[See 13-software-architecture.md](./13-software-architecture.md)

**Q85. What is CQRS (Command Query Responsibility Segregation), and how does MediatR help?**  
**Category:** Architecture | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** CQRS separates write operations (**Commands** that mutate state and return an acknowledgment/ID) from read operations (**Queries** that return DTOs without side effects). This lets you optimize writes with rich domain validation/EF Core while optimizing reads with `AsNoTracking()`, Dapper, or cached projections. MediatR implements the in-process Mediator pattern to dispatch Commands/Queries cleanly to single-responsibility handlers and attach cross-cutting `IPipelineBehavior`s for validation and logging.  
[See 13-software-architecture.md](./13-software-architecture.md)

**Q86. Why use the BFF (Backend-for-Frontend) + API Gateway pattern in modern web apps?**  
**Category:** Architecture | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** An **API Gateway** (like YARP or Ocelot) handles cross-cutting routing, rate limiting, and TLS termination across backend microservices. A **BFF** sits right behind the SPA (React/Angular) to handle OIDC/PKCE token exchange and store access/refresh tokens securely in `HttpOnly` cookies on the server—eliminating the risk of exposing JWTs in browser `localStorage` to XSS attacks—while also aggregating API calls tailored for that UI.  
[See 13-software-architecture.md](./13-software-architecture.md)

**Q87. Compare Monolith, Modular Monolith, and Microservices for a 2–3 year team.**  
**Category:** Architecture | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** A **Monolith** is simple to deploy and debug but can become a "big ball of mud" without boundaries. A **Modular Monolith** enforces strict module boundaries and separate schemas inside one deployable unit, giving clean architecture without distributed-systems overhead. **Microservices** enable independent scaling and deployment per domain, but introduce network latency, eventual consistency, and DevOps complexity—so start with a Modular Monolith unless independent scaling or team autonomy demands microservices.  
[See 13-software-architecture.md](./13-software-architecture.md)

**Q88. How do Caching strategies (In-Memory vs Distributed Redis, Cache-Aside) improve API performance?**  
**Category:** Architecture | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** `IMemoryCache` is ultra-fast and stored in the web server's RAM, making it great for single-instance or static lookup data, but it doesn't share state across load-balanced servers. **Redis** (`IDistributedCache` or `HybridCache` in .NET 9) shares cached data across all API instances. In the **Cache-Aside** pattern, the app checks the cache first, falls back to SQL Server on a miss, populates the cache with a TTL, and invalidates the key when data updates.  
[See 13-software-architecture.md](./13-software-architecture.md)

**Q89. How do you ensure Reliability in distributed systems (Idempotency, Outbox Pattern, Retry)?**  
**Category:** Architecture | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** **Idempotency** ensures retrying a `POST` payment or submission request (using an `Idempotency-Key` header) produces the exact same result without duplicate records. The **Transactional Outbox Pattern** saves domain changes and an outbox event in the same SQL transaction so a background worker reliably publishes messages even if the message broker is temporarily down. Combine with exponential-backoff retries and circuit breakers for transient faults.  
[See 13-software-architecture.md](./13-software-architecture.md)

---

## 11. Authentication, Authorization & Security (Q90–Q94)

**Q90. Explain the difference between Authentication (AuthN) and Authorization (AuthZ) in ASP.NET Core.**  
**Category:** Auth / Security | **Difficulty:** Beginner  
**Interview Answer:** **Authentication** verifies *who* the user is (e.g., validating a JWT or session cookie and populating `HttpContext.User`), whereas **Authorization** verifies *what* that authenticated user is allowed to do (e.g., `[Authorize(Roles = "Admin")]` or policy-based checks). In the ASP.NET Core pipeline, `app.UseAuthentication()` must always be called before `app.UseAuthorization()`.  
[See 14-auth-and-security.md](./14-auth-and-security.md)

**Q91. How does OAuth 2.0 + OIDC (OpenID Connect) with Authorization Code + PKCE flow work?**  
**Category:** Auth / Security | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** OAuth 2.0 handles delegated authorization (Access Tokens), while OIDC adds an identity layer (ID Token + UserInfo) for Single Sign-On (SSO). In **Authorization Code + PKCE**, the client generates a random `code_verifier` and sends its SHA-256 hash (`code_challenge`) to the Identity Provider (IdP); after login, the IdP returns a short-lived authorization `code` that the client (or BFF) exchanges for tokens using the original `code_verifier`. PKCE prevents authorization code interception attacks in SPAs and mobile apps.  
[See 14-auth-and-security.md](./14-auth-and-security.md)

**Q92. What is inside a JWT, and why shouldn't you store sensitive data or JWTs in `localStorage`?**  
**Category:** Auth / Security | **Difficulty:** Intermediate  
**Interview Answer:** A JWT consists of three Base64Url-encoded parts: **Header** (algorithm/type), **Payload** (claims like `sub`, `role`, `exp`), and **Signature** (HMAC or RSA signature verifying integrity). Because the payload is only encoded—not encrypted—anyone can decode it, so never put passwords or sensitive PII inside a JWT. Storing JWTs in `localStorage` exposes them to XSS scripts; prefer `HttpOnly`, `Secure`, `SameSite` cookies (via a BFF) for web apps.  
[See 14-auth-and-security.md](./14-auth-and-security.md)

**Q93. How do Refresh Tokens and Refresh Token Rotation work?**  
**Category:** Auth / Security | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Access Tokens are kept short-lived (e.g., 5–15 minutes) because they are stateless and cannot be easily revoked. A **Refresh Token** is a longer-lived credential stored securely (and tracked in the database) used to obtain a fresh Access Token without forcing the user to log in again. With **Refresh Token Rotation**, every time a refresh token is used, it is invalidated and replaced with a new one—and if a stolen old token is replayed, the server revokes the entire token family immediately.  
[See 14-auth-and-security.md](./14-auth-and-security.md)

**Q94. Name the top OWASP Top 10 vulnerabilities you guard against in .NET Full-Stack apps (SQLi, XSS, CSRF, IDOR).**  
**Category:** Auth / Security | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Guard against **SQL Injection** using parameterized queries/EF Core LINQ; **XSS (Cross-Site Scripting)** via React/Angular's automatic output encoding and strict Content Security Policy (CSP) headers; **CSRF** via `SameSite=Lax/Strict` cookies or anti-forgery tokens; and **IDOR / Broken Object Level Authorization** by verifying on the server that `User.Id` owns the requested record instead of trusting an ID in the URL or payload. Also lock down **CORS** to explicit origins—never `AllowAnyOrigin()` with `AllowCredentials()`.  
[See 14-auth-and-security.md](./14-auth-and-security.md)

---

## 12. Git, Testing & Agile (Q95–Q98)

**Q95. What is the difference between `git merge` and `git rebase`, and when do you use `git cherry-pick`?**  
**Category:** Git / Dev Tools | **Difficulty:** Intermediate  
**Interview Answer:** `git merge` preserves the exact branching history and creates a merge commit, which is safe for shared branches like `main` or `develop`. `git rebase` replays your feature commits onto the tip of another branch to create a clean, linear history—great for updating your local feature branch before opening a PR, but never rebase a shared public branch. `git cherry-pick` copies a specific commit (like an urgent production hotfix) from one branch onto another without merging the whole branch.  
[See 15-git-tfs-and-dev-tools.md](./15-git-tfs-and-dev-tools.md)

**Q96. How do Unit Tests, Integration Tests, and E2E Tests differ in .NET (xUnit, Moq, WebApplicationFactory)?**  
**Category:** Testing / Agile | **Difficulty:** Intermediate  
**Interview Answer:** **Unit Tests** (using xUnit/NUnit + Moq/NSubstitute) test a single class or handler in isolation with mocked dependencies and run in milliseconds. **Integration Tests** (using `WebApplicationFactory<Program>` and Testcontainers or a test DB) test the real ASP.NET Core pipeline—routing, middleware, serialization, and SQL queries—together. **E2E Tests** (like Playwright) automate real browser flows; follow the Test Pyramid with many unit tests, solid integration tests, and focused E2E smoke tests.  
[See 16-software-testing-and-agile.md](./16-software-testing-and-agile.md)

**Q97. How do you write testable .NET code, and what is the AAA pattern?**  
**Category:** Testing / Agile | **Difficulty:** Beginner  
**Interview Answer:** Write testable code by injecting dependencies through interfaces (avoiding `static` helpers, `DateTime.Now`—use `TimeProvider` in .NET 8+—and `new DbContext()` inside services) and keeping business logic out of controllers. Structure every test using the **AAA pattern**: **Arrange** (set up inputs and mocks), **Act** (call the method under test), and **Assert** (verify the return value or expected side effects).  
[See 16-software-testing-and-agile.md](./16-software-testing-and-agile.md)

**Q98. Explain Scrum ceremonies and how you handle an urgent production bug mid-sprint.**  
**Category:** Testing / Agile | **Difficulty:** Intermediate  
**Interview Answer:** Key Scrum ceremonies are Sprint Planning (committing to prioritized backlog items), Daily Standup (15-min sync on progress and blockers), Sprint Review (demoing working software to stakeholders), and Retrospective (improving team processes). When an urgent production bug hits mid-sprint, triage its severity, reproduce it with logs/correlation IDs, fix and deploy via a hotfix branch, write a regression test, and communicate scope impact with the Product Owner if capacity is affected.  
[See 16-software-testing-and-agile.md](./16-software-testing-and-agile.md)

---

## 13. AI-Assisted Software Development (Q99–Q100)

**Q99. How do you use AI coding assistants (like Claude Code, GitHub Copilot, or Google Antigravity) effectively in production .NET workflows?**  
**Category:** AI-Assisted Dev | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** Use AI tools as a high-speed pair programmer for scaffolding Clean Architecture boilerplate, generating DTOs/FluentValidation rules, writing xUnit test cases, and explaining unfamiliar legacy Web Forms/SQL code. Always provide clear context (architecture rules, .NET version, coding standards) and break tasks into small, verifiable steps rather than asking for massive unreviewed rewrites.  
[See 17-ai-assisted-development.md](./17-ai-assisted-development.md)

**Q100. What are the biggest risks of AI-generated code, and how do you review it before merging?**  
**Category:** AI-Assisted Dev | **Difficulty:** Experienced (2–3 Years)  
**Interview Answer:** The biggest risks are subtle security flaws (SQL injection via `FromSqlRaw`, missing `[Authorize]` or IDOR checks), hallucinated APIs/NuGet packages, N+1 EF Core queries, and leaking proprietary code or secrets into prompts. Treat AI output like a junior developer's PR: never paste secrets into prompts, run static analysis/tests, verify every SQL/EF query and security boundary, and ensure you can explain every line in a code review.  
[See 17-ai-assisted-development.md](./17-ai-assisted-development.md)

---

## Quick Revision Cheat Sheet

| Domain | Top 5 Rapid-Fire Reminders |
|---|---|
| **C# / .NET** | `Value` vs `Reference` (stack vs heap); `StringBuilder` in loops; `async`/`await` never `.Result`; `IQueryable` runs in DB vs `IEnumerable` in memory; `throw;` preserves stack trace. |
| **ASP.NET Core** | Middleware order (`Exception` → `Routing` → `CORS` → `AuthN` → `AuthZ`); never inject `Scoped` into `Singleton` (Captive Dependency); `IHttpClientFactory` avoids socket exhaustion; `IExceptionHandler` + `ProblemDetails`. |
| **EF Core & SQL** | Fix N+1 with `.Include()` / `.Select()` projection; use `.AsNoTracking()` for reads; `ExecuteUpdateAsync` for bulk updates; Clustered (1, physical) vs Non-Clustered; SARGable `WHERE` clauses + RCSI to reduce blocking. |
| **JS / TS / Angular / React** | Event loop drains Microtasks before Macrotasks; TS `unknown` > `any`; Angular `OnPush` + Signals (`signal`/`computed`) + `switchMap` for search; React `key` = stable ID + TanStack Query (server) vs RTK/Context (client). |
| **Flutter & Arch & Security** | Flutter 3 trees + `Isolate` for heavy CPU; Clean Architecture dependencies point inward; BFF + `HttpOnly` cookies > `localStorage` JWTs; OIDC + PKCE; always check server-side ownership (IDOR). |
