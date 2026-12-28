# Category 2: OOP and Software Development Principles (.NET 9 / .NET 10 & C# 13/14)

> **Target Role:** .NET Full-Stack Developer (2–3 Years Experience)  
> **Tech Baseline:** .NET 9 / .NET 10, C# 13/14, EF Core 9/10, ASP.NET Core  
> **Purpose:** Complete, interview-ready preparation covering Object-Oriented Programming (OOP), SOLID, architectural principles, and core design patterns with real-world .NET examples.

---

## Table of Contents

- [Level 1 – Beginner (Q1–Q6)](#level-1--beginner)
- [Level 2 – Intermediate (Q7–Q15)](#level-2--intermediate)
- [Level 3 – Experienced (2–3 Years) (Q16–Q21)](#level-3--experienced-23-years)
- [Level 4 – Tricky and Follow-up Questions (Q22–Q26)](#level-4--tricky-and-follow-up-questions)
- [Quick Revision Cheat Sheet](#quick-revision-cheat-sheet)

---

## Level 1 – Beginner

### **Q1. What is Object-Oriented Programming (OOP), and why is it widely used in enterprise .NET applications?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
Object-Oriented Programming (OOP) is a programming paradigm that structures software around **objects**—self-contained units that bundle **data (state/properties)** and **behavior (methods)** together—rather than writing standalone functions operating on separate global data. In enterprise .NET applications, OOP is foundational because it maps cleanly to real-world business domains (like `Order`, `Customer`, `Payment`), promotes code reuse, isolates changes through encapsulation, and allows teams to scale large codebases safely using interfaces and polymorphism.

**Detailed Explanation:**  
In legacy procedural programming (like classic C or early VB scripts), data structures and the functions that manipulate them are separate. As an application grows, any change to a data structure can break dozens of functions across the codebase.

OOP solves this by introducing **classes** (blueprints) and **objects** (runtime instances). Each object owns its state and exposes controlled operations to modify that state. Modern C# (C# 13/14 on .NET 9/10) is a multi-paradigm language—primarily OOP, enhanced with functional features like LINQ (Language Integrated Query), pattern matching, and `record` types—allowing developers to model complex enterprise domains cleanly.

**Practical Example:**  
In an e-commerce or citizen-service portal, instead of passing raw dictionaries or unrelated variables (`decimal balance`, `string accountId`) into static helper functions, you create a `Wallet` class that holds `Balance` privately and exposes `Debit(decimal amount)` and `Credit(decimal amount)` methods that enforce validation rules (e.g., preventing negative balances).

**Code Example:**
```csharp
// Modern C# class with primary constructor (C# 12+)
public class Wallet(string accountId, decimal initialBalance)
{
    public string AccountId { get; } = accountId;
    public decimal Balance { get; private set; } = initialBalance >= 0 
        ? initialBalance 
        : throw new ArgumentOutOfRangeException(nameof(initialBalance));

    public void Debit(decimal amount)
    {
        if (amount <= 0) throw new ArgumentException("Amount must be positive.", nameof(amount));
        if (amount > Balance) throw new InvalidOperationException("Insufficient funds.");
        Balance -= amount;
    }
}
```

**Follow-up Questions:**  
1. **What is the difference between a class and an object?**  
   A class is a compile-time blueprint defining properties and methods; an object is a runtime instance allocated in memory (on the heap for classes) created from that blueprint.
2. **Is C# purely object-oriented?**  
   No. C# is multi-paradigm: it supports OOP, functional programming (lambdas, LINQ, immutability via `record`), and generic/imperative programming.
3. **What is the difference between a `class` and a `record` in modern C#?**  
   A `class` uses reference equality by default and is typically mutable; a `record` (introduced in C# 9) provides value-based equality, immutability (`init`-only properties), and concise syntax, making it ideal for DTOs (Data Transfer Objects) and value objects.

**Common Mistake:**  
Treating classes purely as data bags (anemic domain models with only `{ get; set; }` properties and zero behavior) and putting all business logic into giant procedural "Manager" or "Helper" classes.

---

### **Q2. Explain the Four Pillars of OOP in C# with real-world examples.**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
The four pillars of OOP are **Encapsulation**, **Abstraction**, **Inheritance**, and **Polymorphism**:
1. **Encapsulation** hides internal state and exposes only controlled ways to interact with it using access modifiers (`private`, `protected`, `internal`, `public`).
2. **Abstraction** hides complex implementation details and exposes only essential features using `abstract` classes or `interface`s.
3. **Inheritance** allows a derived class to reuse and extend members of a base class (`:` syntax).
4. **Polymorphism** means "many forms"—allowing a single interface or base type to represent different concrete behaviors at compile time (overloading) or runtime (overriding).

**Detailed Explanation:**  
- **Encapsulation** protects invariants. For example, a bank account shouldn't let external code set `Balance = -5000` directly.
- **Abstraction** decouples *what* an operation does from *how* it does it. Your controller calls `IEmailSender.SendAsync(...)` without knowing whether it uses SMTP, SendGrid, or AWS SES.
- **Inheritance** models an **"is-a"** relationship (e.g., `SavingsAccount` is an `Account`). Note that C# supports single class inheritance only, though a class can implement multiple interfaces.
- **Polymorphism** lets you write generic workflows—such as processing a `List<IPaymentMethod>` by calling `Pay()` on each item without `if-else` checks for credit card vs UPI.

#### Comparison: Abstraction vs Encapsulation

| Aspect | Abstraction | Encapsulation |
| :--- | :--- | :--- |
| **Core Purpose** | Hides **complexity**; shows only essential behavior (*what* it does). | Hides **internal state/data**; protects integrity (*how* data is guarded). |
| **Level** | Design / architectural level. | Implementation / code level. |
| **C# Mechanisms** | `interface`, `abstract class`, `abstract` methods. | Access modifiers (`private`, `protected`, `internal`), properties (`private set`). |
| **Example** | `IPaymentGateway.ChargeAsync(amount)` | Making `_balance` `private` and validating inside `Withdraw(amount)`. |

**Practical Example:**  
In an ASP.NET Core payment module: `IPaymentProcessor` provides **Abstraction**; `BasePaymentProcessor` shares common logging/validation via **Inheritance**; internal API keys stored as `private readonly string _apiKey` demonstrate **Encapsulation**; and `UpiProcessor` vs `CardProcessor` executing `ProcessAsync()` differently demonstrates **Polymorphism**.

**Code Example:**
```csharp
// Abstraction
public interface INotificationSender
{
    Task SendAsync(string recipient, string message);
}

// Encapsulation + Inheritance base
public abstract class BaseNotificationSender : INotificationSender
{
    private readonly string _senderName; // Encapsulated state

    protected BaseNotificationSender(string senderName) => _senderName = senderName;

    public abstract Task SendAsync(string recipient, string message);

    protected string FormatMessage(string message) => $"[{_senderName}] {message}";
}

// Polymorphism (runtime overriding)
public class EmailNotificationSender(string senderName) : BaseNotificationSender(senderName)
{
    public override Task SendAsync(string recipient, string message)
    {
        Console.WriteLine($"Email to {recipient}: {FormatMessage(message)}");
        return Task.CompletedTask;
    }
}
```

**Follow-up Questions:**  
1. **Can you achieve abstraction without interfaces?**  
   Yes, using `abstract` classes, or even by exposing clean public methods on a class while keeping helper methods `private`.
2. **Why doesn't C# support multiple class inheritance?**  
   To avoid the **Diamond Problem** (ambiguity when two base classes define the same method or state). C# solves multi-capability needs via multiple interfaces.
3. **What is `file` access modifier in modern C#?**  
   Introduced in C# 11, `file` restricts a type's visibility to the current `.cs` file—useful for source generators and keeping helper types encapsulated.

**Common Mistake:**  
Confusing Abstraction and Encapsulation as the same thing. Encapsulation is about **data hiding and protection** (`private` fields), whereas Abstraction is about **hiding implementation complexity** behind a contract (`interface` / `abstract class`).

---

### **Q3. What is the difference between Compile-Time Polymorphism and Runtime Polymorphism in C#?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**Compile-time polymorphism** (static binding) is resolved by the C# compiler before the program runs—achieved through **method overloading** and **operator overloading**. **Runtime polymorphism** (dynamic binding) is resolved at runtime based on the actual object type in memory—achieved through **method overriding** using `virtual`/`abstract` in the base class and `override` in the derived class, or through interface implementations.

**Detailed Explanation:**  
- **Compile-Time Polymorphism:** You define multiple methods with the same name but different parameter lists (different count, types, or order of parameters). The compiler picks the exact method signature at compile time. Note: differing *only* by return type is a compile error.
- **Runtime Polymorphism:** You hold a reference of a base type or interface (e.g., `Shape s = new Circle();`) and call `s.Draw()`. At compile time, the compiler only checks that `Shape` has `Draw()`. At runtime, the CLR (Common Language Runtime) looks up the actual object's virtual method table (vtable) and invokes `Circle.Draw()`.

#### Comparison: Method Overloading vs Method Overriding

| Feature | Method Overloading | Method Overriding |
| :--- | :--- | :--- |
| **Binding Time** | Compile-time (Static Polymorphism). | Runtime (Dynamic Polymorphism). |
| **Scope** | Same class (or base + derived with different signatures). | Base class and derived class. |
| **Method Signature** | **Must differ** in parameter type, count, or order. | **Must match** exactly (same name, parameters, return type/covariant). |
| **Keywords Used** | None required. | `virtual` / `abstract` in base; `override` in derived. |
| **Return Type** | Can differ, but differing *only* by return type is invalid. | Must be the same (or a covariant derived return type in C# 9+). |

**Practical Example:**  
In a logging service, **overloading** lets you call `Log(string message)` or `Log(string message, Exception ex)`. Meanwhile, **overriding** lets `FileLogger` and `CloudLogger` both override `WriteLog()` from `BaseLogger` so the caller doesn't care where logs go.

**Code Example:**
```csharp
public class DiscountCalculator
{
    // Compile-time polymorphism: Method Overloading
    public decimal Calculate(decimal amount) => amount * 0.95m;
    public decimal Calculate(decimal amount, decimal customRate) => amount * (1 - customRate);
}

public class ReportExporter
{
    public virtual string Export() => "Exporting generic report";
}

public class PdfExporter : ReportExporter
{
    // Runtime polymorphism: Method Overriding
    public override string Export() => "Exporting PDF report";
}

// Usage:
ReportExporter exporter = new PdfExporter();
Console.WriteLine(exporter.Export()); // Outputs: "Exporting PDF report"
```

**Follow-up Questions:**  
1. **Can you override a `private` or `static` method?**  
   No. `private` methods are not visible to derived classes, and `static` methods belong to the type rather than an instance, so neither participates in virtual dispatch.
2. **What are covariant return types in C#?**  
   Since C# 9, an overriding method can return a more derived type than the base method (e.g., base returns `Animal`, override returns `Dog`).
3. **Is `async` allowed on `virtual` and `override` methods?**  
   Yes, `public virtual async Task ProcessAsync()` and `public override async Task ProcessAsync()` work seamlessly because `async` is an implementation detail, not part of the signature.

**Common Mistake:**  
Thinking method overloading is possible by changing only the return type, or forgetting the `virtual` keyword on the base method and accidentally using `new` (method hiding) instead of `override`.

---

### **Q4. What are Coupling and Cohesion? Why do we aim for Loose Coupling and High Cohesion?**

**Difficulty:** Beginner  
**Priority:** Must Know  

**Interview Answer:**  
**Coupling** measures how strongly one class or module depends on the concrete implementation details of another. **Cohesion** measures how closely related and focused the responsibilities within a single class or module are. Good software design aims for **loose coupling** (modules interact through abstractions so changes don't ripple everywhere) and **high cohesion** (each class has a clear, focused purpose), making the codebase easier to test, maintain, and extend.

**Detailed Explanation:**  
- **Tight Coupling:** Class `OrderService` directly instantiates `new SqlOrderRepository()` and `new SmtpEmailSender()`. If you switch to PostgreSQL or SendGrid, or want to unit test `OrderService` without a real database, you are forced to modify `OrderService`.
- **Loose Coupling:** `OrderService` depends on `IOrderRepository` and `IEmailSender`. You can swap implementations or pass mocks in unit tests without touching `OrderService`.
- **Low Cohesion:** A `UtilityHelper` or `GodService` class that validates GST numbers, generates PDFs, sends emails, and queries SQL Server. Every team member edits the same file, causing merge conflicts and bugs.
- **High Cohesion:** Separate `GstValidator`, `PdfGenerator`, `EmailService`, and `OrderRepository` classes—each focused on one job.

**Practical Example:**  
In an enterprise application, keeping controllers loosely coupled from EF Core (Entity Framework Core) `DbContext` via application services and keeping each service cohesive (e.g., `InvoiceService` vs `UserAuthService`) ensures that a change in billing rules doesn't accidentally break authentication.

**Code Example:**
```csharp
// Tight Coupling + Low Cohesion (Bad)
public class OrderManager
{
    public void PlaceOrder(int orderId)
    {
        var db = new SqlConnection("Server=..."); // Tight coupling to SQL Server
        // Also validates tax, sends email, writes file logs... (Low cohesion)
    }
}

// Loose Coupling + High Cohesion (Good)
public class OrderService(IOrderRepository repository, INotificationSender notifier)
{
    public async Task PlaceOrderAsync(Order order)
    {
        await repository.SaveAsync(order);
        await notifier.SendAsync(order.CustomerEmail, "Order confirmed!");
    }
}
```

**Follow-up Questions:**  
1. **Can you have zero coupling in an application?**  
   No. Components must collaborate to do useful work; the goal is *loose* coupling through stable abstractions, not zero coupling.
2. **How does High Cohesion relate to SOLID?**  
   High cohesion is directly aligned with the **Single Responsibility Principle (SRP)** and **Interface Segregation Principle (ISP)**.
3. **What is a "God Class"?**  
   An anti-pattern where a single class accumulates too many unrelated responsibilities (extremely low cohesion) and high coupling to the rest of the system.

**Common Mistake:**  
Confusing the two terms—saying "high coupling and loose cohesion" when the actual goal is **loose coupling and high cohesion**.

---

### **Q5. Explain Separation of Concerns (SoC) in the context of an ASP.NET Core application.**

**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
**Separation of Concerns (SoC)** is the principle of dividing a program into distinct sections, where each section addresses a separate concern (such as HTTP handling, business logic, data access, or cross-cutting logging). In ASP.NET Core, SoC means keeping Controllers/Minimal APIs thin (focused only on HTTP request/response mapping), putting business rules in a Domain/Application layer, and isolating database queries in a Persistence/Infrastructure layer.

**Detailed Explanation:**  
In legacy ASP.NET Web Forms, developers often wrote SQL queries, business validation, and HTML manipulation directly inside `.aspx.cs` code-behind files—violating SoC and making automated testing nearly impossible.

Modern ASP.NET Core enforces SoC naturally through:
- **Middleware Pipeline:** Handles cross-cutting concerns (exception handling, authentication, CORS, logging) outside business code.
- **Endpoints / Controllers:** Handle routing, model binding, validation attributes, and HTTP status codes (`200 OK`, `400 Bad Request`).
- **Application / Service Layer:** Coordinates use cases and business rules.
- **Data Access Layer (EF Core / Dapper):** Translates domain operations into SQL queries.

**Practical Example:**  
When an API receives `POST /api/orders`, the `OrdersController` validates the DTO and returns `201 Created`; the `OrderService` checks inventory and calculates totals; `AppDbContext` persists the entity; and a global `IExceptionHandler` logs unhandled errors.

**Code Example:**
```csharp
// Thin Controller adhering to Separation of Concerns
[ApiController]
[Route("api/[controller]")]
public class OrdersController(IOrderService orderService) : ControllerBase
{
    [HttpPost]
    public async Task<IActionResult> Create(CreateOrderRequest request, CancellationToken ct)
    {
        // Concern: HTTP handling only (no SQL, no business calculations here)
        var orderId = await orderService.CreateOrderAsync(request, ct);
        return CreatedAtAction(nameof(GetById), new { id = orderId }, new { id = orderId });
    }

    [HttpGet("{id:int}")]
    public async Task<IActionResult> GetById(int id, CancellationToken ct)
    {
        var order = await orderService.GetByIdAsync(id, ct);
        return order is null ? NotFound() : Ok(order);
    }
}
```

**Follow-up Questions:**  
1. **How does ASP.NET Core Middleware support SoC?**  
   Middleware separates cross-cutting concerns (auth, rate limiting, exception handling, response compression) from endpoint logic.
2. **What is the difference between SoC and SRP?**  
   SoC is a broader architectural principle (separating UI, business logic, and data access into layers/modules), whereas SRP is a class/module-level rule (one reason to change).
3. **Does Vertical Slice Architecture violate SoC?**  
   No. It organizes code by feature instead of technical layers, while still separating HTTP handling, validation, business logic, and data access within the slice.

**Common Mistake:**  
Injecting `DbContext` directly into a Controller and writing complex LINQ queries, business calculations, and `try-catch` logging all inside a single action method.

---

### **Q6. What are DRY, KISS, and YAGNI principles? How do you balance them in real projects?**

**Difficulty:** Beginner  
**Priority:** Frequently Asked  

**Interview Answer:**  
- **DRY (Don't Repeat Yourself):** Every piece of business knowledge should have a single, unambiguous representation in the system—avoid duplicating logic.
- **KISS (Keep It Simple, Stupid):** Favor simple, readable solutions over clever or unnecessarily complex abstractions.
- **YAGNI (You Aren't Gonna Need It):** Don't build features, generic frameworks, or extension points for hypothetical future requirements—implement what you need today.

In real projects, you balance them using the **Rule of Three**: tolerate minor duplication twice, and refactor into a shared abstraction only when a pattern repeats a third time and clearly represents the same business rule.

**Detailed Explanation:**  
Beginners often take **DRY** too literally and merge two pieces of code that *look* similar today but represent different business rules (e.g., `CustomerAddressValidation` and `WarehouseAddressValidation`). When one rule changes later, they add boolean flags (`bool isWarehouse`), violating **KISS**.

Similarly, building a multi-provider plugin architecture when the client only asked for a single SMTP email sender violates **YAGNI** and **KISS**.

**Practical Example:**  
If two endpoints both compute GST tax using the same formula, extract a `TaxCalculator` (DRY). However, if you only have one SQL Server database, don't build a custom ORM wrapper "just in case we switch to MongoDB next year" (YAGNI + KISS).

**Code Example:**
```csharp
// Violates KISS & YAGNI: Over-engineered generic pipeline for simple string trimming
// Violates DRY: Copying tax calculation across 5 controllers

// Balanced (DRY + KISS + YAGNI): Simple, focused domain method
public static class TaxCalculator
{
    public static decimal CalculateGst(decimal amount, decimal ratePercent = 18m)
        => Math.Round(amount * (ratePercent / 100m), 2, MidpointRounding.AwayFromZero);
}
```

**Follow-up Questions:**  
1. **When is code duplication better than DRY?**  
   When two code blocks look identical by coincidence (accidental duplication) but belong to different bounded contexts that will evolve independently.
2. **What is the "Rule of Three" in refactoring?**  
   Write it once; duplicate it if needed a second time; refactor into a shared abstraction on the third occurrence.
3. **How do KISS and YAGNI help Agile teams?**  
   They reduce initial development time, lower maintenance cost, and keep the codebase adaptable to actual changing requirements rather than guessed ones.

**Common Mistake:**  
Premature abstraction—creating generic base classes or shared helpers for two unrelated methods just because they share 3 lines of similar syntax.

---

## Level 2 – Intermediate

### **Q7. Explain the Single Responsibility Principle (SRP) with a C# violation and fix.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The **Single Responsibility Principle (SRP)**—the "S" in SOLID—states that a class or module should have **one, and only one, reason to change**, meaning it should serve a single actor or business responsibility. It does *not* mean a class can only have one method; rather, all its methods should cohesively serve the same responsibility.

**Detailed Explanation:**  
Robert C. Martin defines responsibility as a "reason to change" tied to a stakeholder/actor. If an `Employee` class calculates payroll (Finance team's concern), saves to SQL Server (DBA/Persistence concern), and formats an HR report (HR team's concern), then changes requested by HR could break Finance's payroll logic.

#### Violation vs Fix in C#

**Code Example:**
```csharp
// ❌ VIOLATION: OrderProcessor handles validation, DB persistence, AND email notification
public class OrderProcessorViolation
{
    public async Task ProcessAsync(Order order)
    {
        if (order.Total <= 0) throw new ArgumentException("Invalid order");

        // Responsibility 1: Persistence
        using var conn = new SqlConnection("...");
        await conn.ExecuteAsync("INSERT INTO Orders ...");

        // Responsibility 2: Email formatting & sending
        using var smtp = new SmtpClient("smtp.example.com");
        await smtp.SendMailAsync("noreply@shop.com", order.Email, "Order", "Confirmed");
    }
}

// ✅ FIX: Each class has a single responsibility; OrderService orchestrates
public interface IOrderRepository { Task SaveAsync(Order order); }
public interface IOrderNotifier { Task NotifyConfirmedAsync(Order order); }

public class OrderService(IOrderRepository repository, IOrderNotifier notifier)
{
    public async Task ProcessAsync(Order order)
    {
        if (order.Total <= 0) throw new ArgumentException("Invalid order");
        await repository.SaveAsync(order);
        await notifier.NotifyConfirmedAsync(order);
    }
}
```

**Practical Example:**  
In a government or enterprise portal, separating `AadhaarValidationService`, `ApplicationRepository`, and `SmsNotificationService` ensures that switching SMS vendors never touches validation or database code.

**Follow-up Questions:**  
1. **Does SRP mean one method per class?**  
   No. A `Repository` can have `GetById`, `Add`, `Update`, and `Delete`—all serving the single responsibility of data persistence for that aggregate.
2. **What is the risk of taking SRP too far?**  
   Over-fragmentation ("class explosion"), where a simple flow requires jumping through 15 tiny 5-line classes, hurting readability.
3. **How does SRP improve unit testing?**  
   Smaller, focused classes require fewer mocks in their constructors and have simpler, more deterministic test cases.

**Common Mistake:**  
Explaining SRP as "a class should do only one thing" without tying it to **"one reason to change / one actor"**.

---

### **Q8. Explain the Open/Closed Principle (OCP) with a C# violation and fix.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The **Open/Closed Principle (OCP)**—the "O" in SOLID—states that software entities (classes, modules, functions) should be **open for extension, but closed for modification**. In practice, this means you should be able to add new behavior (like a new payment method or discount rule) by adding new classes/implementations rather than modifying existing, tested `if-else` or `switch` blocks.

**Detailed Explanation:**  
Every time you open a working, production-tested class to add another `else if` branch, you risk introducing regressions into existing branches. In .NET, OCP is typically achieved using **interfaces, abstract classes, the Strategy pattern, or Decorator pattern**, combined with Dependency Injection.

**Code Example:**
```csharp
// ❌ VIOLATION: Must modify DiscountCalculator every time a new customer tier is added
public class DiscountCalculatorViolation
{
    public decimal GetDiscount(string customerType, decimal amount)
    {
        return customerType switch
        {
            "Regular" => amount * 0.05m,
            "Premium" => amount * 0.15m,
            // Adding "VIP" forces modifying this tested class!
            _ => 0m
        };
    }
}

// ✅ FIX: Open for extension via IDiscountStrategy, closed for modification
public interface IDiscountStrategy
{
    string CustomerTier { get; }
    decimal ApplyDiscount(decimal amount);
}

public class RegularDiscount : IDiscountStrategy
{
    public string CustomerTier => "Regular";
    public decimal ApplyDiscount(decimal amount) => amount * 0.05m;
}

public class VipDiscount : IDiscountStrategy
{
    public string CustomerTier => "VIP";
    public decimal ApplyDiscount(decimal amount) => amount * 0.25m;
}

public class DiscountService(IEnumerable<IDiscountStrategy> strategies)
{
    public decimal Calculate(string tier, decimal amount)
    {
        var strategy = strategies.FirstOrDefault(s => s.CustomerTier == tier);
        return strategy?.ApplyDiscount(amount) ?? 0m;
    }
}
```

**Practical Example:**  
In an e-commerce checkout or payment gateway integration, using `IPaymentStrategy` lets you add "UPI AutoPay" or "Wallet" as new classes registered in DI without ever editing `CheckoutService`.

**Follow-up Questions:**  
1. **Can a class ever be 100% closed for modification?**  
   No—bug fixes and requirement changes to existing behavior still require editing code. OCP applies to *extending* behavior with new variants.
2. **How do .NET 8+ Keyed Services help with OCP?**  
   You can register strategies with `builder.Services.AddKeyedScoped<IDiscountStrategy, VipDiscount>("VIP")` and resolve them dynamically without changing the consumer.
3. **What design pattern most commonly implements OCP?**  
   The **Strategy Pattern** and **Decorator Pattern**.

**Common Mistake:**  
Adding abstraction everywhere on Day 1 for things that will never vary. Apply OCP to *known axes of change* (payment providers, export formats, notification channels).

---

### **Q9. Explain the Liskov Substitution Principle (LSP) with a C# violation and fix.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The **Liskov Substitution Principle (LSP)**—the "L" in SOLID—states that **subtypes must be substitutable for their base types without altering the correctness of the program**. If class `B` inherits from `A`, any code expecting `A` should work seamlessly with `B` without throwing unexpected `NotImplementedException`s, weakening preconditions, or breaking base class invariants.

**Detailed Explanation:**  
LSP is often violated when developers use inheritance just to share some code, even though the "is-a" relationship doesn't hold behaviorally. Classic signs of an LSP violation in C#:
- Throwing `NotSupportedException` or `NotImplementedException` in an overridden method.
- Checking `if (item is SpecialSubClass)` inside a loop over base types.
- A subclass overriding a method to do nothing (no-op) when the caller expects an action.

**Code Example:**
```csharp
// ❌ VIOLATION: ReadOnlyFile violates FileBase's contract by throwing on Save()
public class FileBaseViolation
{
    public virtual void Load() => Console.WriteLine("Loaded");
    public virtual void Save() => Console.WriteLine("Saved");
}

public class ReadOnlyFileViolation : FileBaseViolation
{
    public override void Save() => throw new NotSupportedException("Cannot save read-only file!");
}

// ✅ FIX: Segregate contracts so subtypes honor every method they implement
public interface IReadableFile { void Load(); }
public interface IWritableFile { void Save(); }

public class ReadOnlyFile : IReadableFile
{
    public void Load() => Console.WriteLine("Loaded read-only file");
}

public class EditableFile : IReadableFile, IWritableFile
{
    public void Load() => Console.WriteLine("Loaded editable file");
    public void Save() => Console.WriteLine("Saved editable file");
}
```

**Practical Example:**  
In .NET itself, `IReadOnlyList<T>` was introduced separately from `IList<T>` because `Array` implements `IList<T>` but throws `NotSupportedException` on `Add()`/`Remove()`—a historical LSP compromise in early .NET.

**Follow-up Questions:**  
1. **Explain the classic Rectangle/Square LSP problem.**  
   If `Square` inherits from `Rectangle` and overrides `SetWidth` to also change `Height`, a caller setting `rect.Width = 5; rect.Height = 4;` expects `Area == 20`, but gets `16` for a `Square`, breaking `Rectangle`'s contract.
2. **How does LSP relate to `NotImplementedException`?**  
   Throwing `NotImplementedException` or `NotSupportedException` in a subtype method is almost always an LSP violation indicating the base abstraction is too broad.
3. **How do you fix an LSP violation?**  
   Replace the inheritance hierarchy with smaller, capability-based interfaces (ISP) or use composition instead of inheritance.

**Common Mistake:**  
Thinking LSP is only about syntax (compiling cleanly). LSP is about **behavioral compatibility**—the caller's expectations must not break at runtime.

---

### **Q10. Explain the Interface Segregation Principle (ISP) with a C# violation and fix.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The **Interface Segregation Principle (ISP)**—the "I" in SOLID—states that **clients should not be forced to depend on interfaces (and methods) they do not use**. Instead of one large "fat" interface, you should split it into smaller, cohesive, role-specific interfaces so implementing classes only implement what is relevant to them.

**Detailed Explanation:**  
Fat interfaces create unnecessary coupling:
1. Implementers are forced to write stub methods that throw `NotImplementedException` (which also violates LSP).
2. Any change to an unused method in the fat interface forces recompilation and retesting of all implementing classes.

In C#, a class can implement multiple interfaces, making ISP natural and clean.

**Code Example:**
```csharp
// ❌ VIOLATION: Fat interface forces ReadOnlyCache to implement Write/Delete
public interface ICacheViolation
{
    string? Get(string key);
    void Set(string key, string value);
    void Delete(string key);
}

// ✅ FIX: Segregated role interfaces
public interface IReadCache
{
    string? Get(string key);
}

public interface IWriteCache
{
    void Set(string key, string value);
    void Delete(string key);
}

public class StaticConfigCache : IReadCache
{
    public string? Get(string key) => "static-value";
}

public class RedisCache : IReadCache, IWriteCache
{
    public string? Get(string key) => "redis-value";
    public void Set(string key, string value) { /* ... */ }
    public void Delete(string key) { /* ... */ }
}
```

**Practical Example:**  
In CQRS (Command Query Responsibility Segregation) or repository designs, splitting `IUserReader` (used by reporting dashboards) from `IUserWriter` (used by registration/admin endpoints) ensures read-only consumers never accidentally call `Delete()`.

**Follow-up Questions:**  
1. **How does ISP relate to SRP?**  
   SRP applies to **classes** (one reason to change); ISP applies to **interfaces** (don't force consumers to depend on methods they don't need).
2. **What is a "Header Interface" vs a "Role Interface"?**  
   A Header Interface mirrors every public method of one concrete class (often violating ISP). A Role Interface defines a small set of methods tailored to a specific caller's need.
3. **Can you combine small interfaces in C# if a consumer needs both?**  
   Yes, either inject both (`IReadCache`, `IWriteCache`) or create a composite interface `public interface ICache : IReadCache, IWriteCache { }`.

**Common Mistake:**  
Creating one `IService` interface with 20 methods just to match a 20-method `Service` class, forcing every caller and unit test mock to deal with all 20 methods.

---

### **Q11. Explain the Dependency Inversion Principle (DIP) with a C# violation and fix.**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
The **Dependency Inversion Principle (DIP)**—the "D" in SOLID—states two things:
1. **High-level modules** (business logic) should not depend on **low-level modules** (database, SMTP, file system); **both should depend on abstractions** (interfaces).
2. **Abstractions should not depend on details**; details should depend on abstractions.

In .NET, DIP is the architectural foundation behind Clean Architecture and Dependency Injection.

**Detailed Explanation:**  
"Inversion" refers to flipping the traditional dependency arrow. Traditionally, `BusinessLayer` → `DataAccessLayer` (SQL Server). With DIP, the `BusinessLayer` defines `IOrderRepository` (an abstraction it owns), and the `InfrastructureLayer` implements `IOrderRepository`. Now `Infrastructure` depends on `BusinessLayer`, not the other way around.

**Code Example:**
```csharp
// ❌ VIOLATION: High-level NotificationService directly depends on low-level SmtpClient
public class NotificationServiceViolation
{
    private readonly SmtpEmailSender _smtp = new(); // Tightly coupled to low-level detail

    public void AlertUser(string email, string msg) => _smtp.SendSmtp(email, msg);
}

// ✅ FIX: Both high-level and low-level depend on IMessageSender abstraction
public interface IMessageSender
{
    Task SendAsync(string recipient, string message);
}

// High-level business module
public class NotificationService(IMessageSender sender)
{
    public Task AlertUserAsync(string recipient, string msg) => sender.SendAsync(recipient, msg);
}

// Low-level detail depends on the abstraction
public class SmtpEmailSender : IMessageSender
{
    public Task SendAsync(string recipient, string message)
    {
        Console.WriteLine($"SMTP -> {recipient}: {message}");
        return Task.CompletedTask;
    }
}
```

**Practical Example:**  
In a .NET 9/10 Clean Architecture solution, the `Application` project defines `IPaymentGateway` and `IAppDbContext`, while the `Infrastructure` project references `Application` and implements them using Stripe SDK and EF Core.

**Follow-up Questions:**  
1. **What is the difference between DIP, IoC, and DI?**  
   **DIP** is the design principle (depend on abstractions). **IoC** is the broader architectural concept (framework/caller controls object creation/flow). **DI** is the concrete pattern used to supply dependencies (constructor injection).
2. **Where should the interface live in a multi-project .NET solution?**  
   With the **high-level consumer** (e.g., `Application` or `Domain` layer), not in the `Infrastructure` layer.
3. **Does using `new` inside a class always violate DIP?**  
   No. Creating value objects, DTOs, `List<T>`, or `StringBuilder` is fine; DIP applies to volatile collaborators and external I/O dependencies.

**Common Mistake:**  
Thinking DIP is the same as Dependency Injection. You can use DI to inject a concrete `SqlConnection` (still violating DIP), or follow DIP without an IoC container by passing interfaces manually ("Pure DI").

---

### **Q12. What is Inversion of Control (IoC), and how does it relate to Dependency Injection (DI) and an IoC Container?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
**Inversion of Control (IoC)** is a broad design principle where the control of object creation, lifecycle, and execution flow is inverted—handed over from your application code to an external framework or container ("Don't call us, we'll call you"). **Dependency Injection (DI)** is a specific design pattern that implements IoC by supplying a class's dependencies from the outside rather than having the class construct them. An **IoC Container** (like ASP.NET Core's built-in `IServiceProvider`) is the framework tool that automates resolving, injecting, and disposing of those dependencies.

**Detailed Explanation:**  
- **IoC (Principle):** Includes events/callbacks, template methods, middleware pipelines, and DI. For example, ASP.NET Core's Kestrel server calls your `Controller` actions—you don't write `while(true) { ListenSocket(); }`.
- **DI (Pattern):** Instead of `this._repo = new SqlRepo()`, you accept `IOrderRepository repo` in the constructor.
- **IoC Container (Tool):** In .NET, you register services in `IServiceCollection` (`builder.Services.AddScoped<IOrderRepository, SqlOrderRepository>()`), and the container builds the dependency graph at runtime, handles lifetimes (`Transient`, `Scoped`, `Singleton`), and calls `Dispose()`/`DisposeAsync()` automatically.

**Practical Example:**  
When an HTTP request hits an ASP.NET Core endpoint, the built-in IoC container creates a new `IServiceScope`, resolves the controller/endpoint handler along with its `OrderService` and `AppDbContext`, executes the request, and automatically disposes `AppDbContext` when the request finishes.

**Code Example:**
```csharp
var builder = WebApplication.CreateBuilder(args);

// Registering dependencies in the IoC Container (IServiceCollection)
builder.Services.AddScoped<IOrderRepository, EfOrderRepository>();
builder.Services.AddScoped<IOrderService, OrderService>();

var app = builder.Build();

// IoC in action: ASP.NET Core resolves IOrderService automatically for Minimal APIs
app.MapPost("/orders", async (OrderDto dto, IOrderService service) =>
{
    await service.CreateAsync(dto);
    return Results.Ok();
});

app.Run();
```

**Follow-up Questions:**  
1. **Can you do DI without an IoC Container?**  
   Yes, that's called **Pure DI** (or Poor Man's DI), where you manually wire objects in `Program.cs` using `new Service(new Repo())`.
2. **What are the three built-in service lifetimes in .NET DI?**  
   `Transient` (new instance every time), `Scoped` (one instance per HTTP request/scope), and `Singleton` (one instance for the app's lifetime).
3. **Why might someone replace the built-in .NET IoC container with Autofac or Lamar?**  
   For advanced features like assembly scanning conventions, property injection, or complex decorator/interception pipelines—though for 95% of apps, the built-in .NET 9/10 container is faster and sufficient.

**Common Mistake:**  
Using "IoC" and "DI" interchangeably as synonyms. IoC is the **general principle**; DI is **one way to achieve IoC**.

---

### **Q13. What are the different types of Dependency Injection (Constructor, Method, and Property Injection), and when should you use each in .NET?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
There are three types of Dependency Injection:
1. **Constructor Injection (Default/Preferred):** Dependencies are passed through the class constructor. Use this for **required** dependencies so the object is always in a valid state.
2. **Method Injection:** A dependency is passed as a parameter to a specific method. Use this when only **one method** needs the dependency (e.g., `[FromServices]` in ASP.NET Core actions or Minimal APIs).
3. **Property Injection:** A dependency is assigned to a public writable property after construction. Use this rarely—only for **optional** dependencies (like an optional logger/telemetry hook), as it hides requirements and allows partially initialized objects.

**Detailed Explanation:**  
- **Constructor Injection** guarantees immutability (`private readonly`) and fails fast at startup if a required service isn't registered. Note that ASP.NET Core's built-in DI container natively supports **Constructor Injection** and **Method Injection** (in controllers/Minimal APIs), but does **not** natively perform Property Injection.
- **Method Injection** keeps controller constructors lean when a controller has 5 endpoints and only 1 endpoint needs a heavy service like `IExportService`.

**Code Example:**
```csharp
public class ReportController(ILogger<ReportController> logger) : ControllerBase
{
    // 1. Constructor Injection: required across all actions (ILogger via primary constructor)

    // 2. Method Injection: only this endpoint needs IReportExporter
    [HttpGet("export")]
    public async Task<IActionResult> Export([FromServices] IReportExporter exporter)
    {
        logger.LogInformation("Exporting report");
        var bytes = await exporter.ExportPdfAsync();
        return File(bytes, "application/pdf", "report.pdf");
    }
}

public class LegacyPlugin
{
    // 3. Property Injection: optional dependency with safe default (rarely used)
    public ITelemetry? Telemetry { get; set; }
    public void Execute() => Telemetry?.TrackEvent("Executed");
}
```

**Practical Example:**  
In a `UsersController` where 6 endpoints only need `IUserService` and 1 admin endpoint needs `IBulkCsvImporter`, using `[FromServices] IBulkCsvImporter` on that single action avoids instantiating the importer on every normal user request.

**Follow-up Questions:**  
1. **What if a class has too many constructor parameters (Constructor Over-injection)?**  
   More than 4–5 constructor dependencies is a code smell indicating the class violates **SRP**. Refactor by extracting a facade service or splitting the class.
2. **How does Minimal API in .NET 9/10 handle Method Injection?**  
   Any service registered in DI can simply be added as a parameter to the lambda/method delegate (e.g., `app.MapGet("/users", (IUserService svc) => svc.GetAllAsync())`).
3. **Why is Property Injection discouraged for required dependencies?**  
   Because callers can forget to set the property, leading to `NullReferenceException` at runtime instead of a compile-time error.

**Common Mistake:**  
Injecting `IServiceProvider` into a constructor and calling `GetService<T>()` inside methods instead of using Constructor or Method Injection.

---

### **Q14. Explain the Factory Pattern in C#: Simple Factory, Factory Method, and Abstract Factory.**

**Difficulty:** Intermediate  
**Priority:** Frequently Asked  

**Interview Answer:**  
The **Factory Pattern** encapsulates object creation logic so callers don't directly `new` up concrete classes:
1. **Simple Factory:** A single class/method with a `switch` statement returning an interface (`INotification`) based on an input parameter. (Technically an idiom, not a GoF pattern, but very common.)
2. **Factory Method:** Defines an interface/abstract method for creating an object, letting subclasses decide which concrete class to instantiate.
3. **Abstract Factory:** Provides an interface for creating **families of related or dependent objects** without specifying their concrete classes (e.g., `IUIFactory` creating matching `IButton` and `ICheckbox` for Windows vs macOS, or `IPaymentProviderFactory` creating `IChargeService` + `IRefundService`).

**Detailed Explanation:**  
In modern .NET 8/9/10, **Keyed Services** (`AddKeyedScoped<T>(key)`) often replace Simple Factories for straightforward DI resolution, while Factory Method and Abstract Factory remain essential when object creation requires runtime parameters, conditional logic, or cohesive families of services.

**Code Example:**
```csharp
// 1. Simple Factory (using DI IServiceProvider or direct instantiation)
public interface IPaymentGateway { Task PayAsync(decimal amount); }
public class RazorpayGateway : IPaymentGateway { public Task PayAsync(decimal a) => Task.CompletedTask; }
public class StripeGateway : IPaymentGateway { public Task PayAsync(decimal a) => Task.CompletedTask; }

public class PaymentGatewayFactory(IServiceProvider sp)
{
    public IPaymentGateway Create(string provider) => provider switch
    {
        "Razorpay" => sp.GetRequiredService<RazorpayGateway>(),
        "Stripe" => sp.GetRequiredService<StripeGateway>(),
        _ => throw new ArgumentException($"Unknown provider: {provider}")
    };
}

// 3. Abstract Factory (Family of related objects)
public interface ICloudStorageFactory
{
    IBlobUploader CreateUploader();
    IBlobDownloader CreateDownloader();
}
```

**Practical Example:**  
In a multi-tenant SaaS or payment aggregator, a user selects `"Razorpay"` or `"Stripe"` at runtime on the checkout UI. Because the choice isn't known at compile time, a Factory (or .NET Keyed Services) resolves the right `IPaymentGateway` dynamically.

**Follow-up Questions:**  
1. **How do .NET 8/9/10 Keyed Services simplify the Simple Factory?**  
   You register `builder.Services.AddKeyedScoped<IPaymentGateway, StripeGateway>("Stripe")` and inject `IKeyedServiceProvider` or `[FromKeyedServices("Stripe")]`, eliminating boilerplate factory `switch` classes.
2. **When should you prefer Abstract Factory over Factory Method?**  
   When you need to ensure multiple created objects belong to the **same family** and work together (e.g., Azure Blob Uploader + Azure Blob Downloader, never mixing Azure with AWS).
3. **Does using `IServiceProvider` inside a Factory count as the Service Locator anti-pattern?**  
   No, if the Factory is part of your **Composition Root / Infrastructure** and exposes a strongly-typed `Create(string key)` method rather than leaking `IServiceProvider` into business logic.

**Common Mistake:**  
Confusing Factory Method with Abstract Factory, or writing a Factory for a class that has only one implementation and no creation complexity (violating YAGNI).

---

### **Q15. How do you implement a thread-safe Singleton Pattern in C#, and how does it compare to .NET DI Singleton lifetime?**

**Difficulty:** Intermediate  
**Priority:** Must Know  

**Interview Answer:**  
A classic thread-safe Singleton in C# is best implemented using **`Lazy<T>`**, which guarantees thread-safe, lazy initialization without manual `lock` boilerplate. However, in modern ASP.NET Core applications, you rarely write manual `Singleton.Instance` classes—instead, you register a normal class with **`services.AddSingleton<T>()`** in the DI container, which gives you a single shared instance **plus** testability, interface abstraction, and automatic disposal.

**Detailed Explanation:**  
Manual Singletons (`static Instance` property) are effectively global state: they hide dependencies, cannot easily be mocked in unit tests, and complicate lifecycle cleanup.

If you *do* need a manual thread-safe Singleton (e.g., in a standalone library without DI), `Lazy<T>` uses `LazyThreadSafetyMode.ExecutionAndPublication` by default—cleaner and less error-prone than manual double-checked locking.

**Code Example:**
```csharp
// Modern Thread-Safe Manual Singleton using Lazy<T>
public sealed class AppCache
{
    private static readonly Lazy<AppCache> _instance = new(() => new AppCache());
    public static AppCache Instance => _instance.Value;

    private AppCache() { } // Private constructor prevents external instantiation
}

// Preferred in ASP.NET Core: Normal class registered as Singleton in DI
public interface ITokenCache { string? Get(string key); }
public class InMemoryTokenCache : ITokenCache
{
    private readonly ConcurrentDictionary<string, string> _store = new();
    public string? Get(string key) => _store.GetValueOrDefault(key);
}
// In Program.cs:
// builder.Services.AddSingleton<ITokenCache, InMemoryTokenCache>();
```

**Practical Example:**  
An in-memory configuration cache or a `HttpClient`-backed gateway client should be registered as `AddSingleton` in ASP.NET Core, ensuring thread safety inside the class (e.g., using `ConcurrentDictionary` instead of `Dictionary`).

**Follow-up Questions:**  
1. **Why must a Singleton class be thread-safe?**  
   Because multiple HTTP requests on different threads access the exact same instance concurrently. Non-thread-safe state (like `List<T>` or `Dictionary<K,V>`) will cause race conditions or data corruption.
2. **Why `sealed` on a manual Singleton class?**  
   Prevents nested or derived classes from accidentally creating additional instances.
3. **What is the difference between a `static` class and a Singleton?**  
   A Singleton is an object instance—it can implement interfaces, be passed as a method argument, be lazily initialized, and be mocked. A `static` class cannot implement interfaces or be instantiated.

**Common Mistake:**  
Registering a class with `AddSingleton` in ASP.NET Core and assuming the DI container makes its internal fields thread-safe. The container only guarantees a single instance; **you** must ensure thread safety inside it.

---

## Level 3 – Experienced (2–3 Years)

### **Q16. Is the Repository Pattern still needed when using EF Core (`DbContext` / `DbSet<T>`)? Compare Generic vs Specific Repositories.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
Strictly speaking, EF Core's `DbContext` already implements the **Unit of Work** pattern and `DbSet<T>` already implements the **Repository** pattern. Adding a thin, generic `IRepository<T>` wrapper on top of `DbSet<T>` is usually an unnecessary abstraction (anti-pattern) that hides EF Core features like `Include()`, `AsNoTracking()`, and projections. However, **specific, domain-focused repositories** (e.g., `IOrderRepository`) *are* still valuable in Clean Architecture or DDD (Domain-Driven Design) to encapsulate complex queries, enforce aggregate boundaries, and keep EF Core out of the Application/Domain layer.

**Detailed Explanation:**  
- **Generic Repository (`IRepository<T>`):** Exposes `GetAll()`, `GetById()`, `Add()`, `Delete()`. The problem: if it returns `IEnumerable<T>`, you load entire tables into memory; if it returns `IQueryable<T>`, you leak EF Core's query provider everywhere anyway, defeating the abstraction.
- **Specific Repository (`IOrderRepository`):** Exposes domain-meaningful methods like `GetPendingOrdersWithItemsAsync(int customerId)` that return materialized results (`Task<List<Order>>`) or DTOs, using `AsNoTracking()` and `.Include()` internally.

#### Comparison: Repository Pattern vs Direct `DbContext`

| Aspect | Repository Pattern (Specific) | Direct `DbContext` in Services/Handlers |
| :--- | :--- | :--- |
| **Boilerplate** | Higher (interfaces + implementations). | Minimal; fast CRUD development. |
| **EF Core Feature Access** | Encapsulated inside repo; callers stay persistence-ignorant. | Full access to `Include`, `ExecuteUpdateAsync`, `AsNoTracking`, projections. |
| **Unit Testing** | Easy to mock `IOrderRepository` with Moq/NSubstitute. | Mocking `DbSet<T>` is painful; better tested with **Testcontainers** or SQLite. |
| **Best Fit** | Clean Architecture, DDD, complex domains, multi-ORM apps. | Vertical Slice Architecture, CQRS handlers, microservice CRUD. |

**Code Example:**
```csharp
// ✅ Specific Repository (Domain-focused, returns materialized results)
public interface IOrderRepository
{
    Task<Order?> GetWithItemsAsync(int orderId, CancellationToken ct);
    Task AddAsync(Order order, CancellationToken ct);
}

public class EfOrderRepository(AppDbContext db) : IOrderRepository
{
    public Task<Order?> GetWithItemsAsync(int orderId, CancellationToken ct) =>
        db.Orders
          .Include(o => o.Items)
          .AsNoTracking()
          .FirstOrDefaultAsync(o => o.Id == orderId, ct);

    public async Task AddAsync(Order order, CancellationToken ct) =>
        await db.Orders.AddAsync(order, ct);
}
```

**Practical Example:**  
In a medium-sized ASP.NET Core API using Vertical Slices, injecting `AppDbContext` directly into MediatR/feature handlers and writing integration tests with **Testcontainers (real SQL Server in Docker)** is often cleaner and faster than maintaining 20 generic repositories.

**Follow-up Questions:**  
1. **Why shouldn't you use EF Core `InMemory` provider to test repositories?**  
   `UseInMemoryDatabase` does not enforce relational constraints (foreign keys, unique indexes), transactions, or raw SQL behavior, giving false-positive test results.
2. **What is the Specification Pattern?**  
   A pattern (e.g., `Ardalis.Specification`) that encapsulates reusable query criteria (`Where`, `Include`, `OrderBy`) as objects, avoiding method explosion in repositories like `GetOrdersByDateAndStatusAndCustomerAsync`.
3. **Should `SaveChangesAsync()` be called inside a Repository method?**  
   Usually **no**—if multiple repositories participate in one business operation, calling `SaveChangesAsync()` inside each breaks atomicity. Let the **Unit of Work** (or service/handler) commit once.

**Common Mistake:**  
Creating a Generic `IRepository<T>` with `IQueryable<T> GetAll()` just "so we can swap EF Core for Dapper later"—knowing that Dapper cannot translate `IQueryable<T>` LINQ expressions.

---

### **Q17. How does the Unit of Work (UoW) pattern coordinate transactions across multiple repositories in EF Core?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
The **Unit of Work (UoW)** pattern maintains a list of objects affected by a business transaction and coordinates writing out changes as a single atomic operation. In EF Core, `DbContext` is already a Unit of Work: when multiple repositories share the **same Scoped `DbContext`**, calling `await dbContext.SaveChangesAsync()` once at the end commits all inserts, updates, and deletes across all entities in a single database transaction. For operations spanning raw SQL, Dapper, or multiple `SaveChangesAsync()` calls, you use `await dbContext.Database.BeginTransactionAsync()`.

**Detailed Explanation:**  
If `OrderRepository.AddAsync()` and `InventoryRepository.UpdateStockAsync()` both receive the same `AppDbContext` instance (registered as `AddScoped`), EF Core's Change Tracker tracks both changes in memory. Calling `unitOfWork.SaveChangesAsync()` wraps all generated SQL statements in an implicit transaction—if updating inventory fails, the order insert is rolled back automatically.

**Code Example:**
```csharp
public interface IUnitOfWork
{
    Task<int> SaveChangesAsync(CancellationToken ct = default);
}

// AppDbContext can implement IUnitOfWork directly, or a wrapper class can expose repositories + SaveChangesAsync
public class OrderCheckoutService(
    IOrderRepository orderRepo,
    IInventoryRepository inventoryRepo,
    IUnitOfWork unitOfWork)
{
    public async Task CheckoutAsync(Order order, CancellationToken ct)
    {
        await orderRepo.AddAsync(order, ct);
        await inventoryRepo.DecrementStockAsync(order.ProductId, order.Quantity, ct);

        // Single atomic commit for both repositories
        await unitOfWork.SaveChangesAsync(ct);
    }
}
```

**Practical Example:**  
In a fund transfer or order checkout workflow, you must debit the user's wallet and create a transaction ledger record together. Using a single `SaveChangesAsync()` (or explicit `BeginTransactionAsync()` if you need the generated `Order.Id` before a second step) guarantees you never end up with a debited wallet and no order.

**Follow-up Questions:**  
1. **When do you need `Database.BeginTransactionAsync()` explicitly in EF Core?**  
   When you need to call `SaveChangesAsync()` multiple times within one logical transaction (e.g., to get an auto-generated identity ID first) or when mixing EF Core with Dapper/ADO.NET on the same `DbConnection`.
2. **What happens if `UnitOfWork` and Repositories have different DI lifetimes?**  
   If a Repository is `Transient` and `DbContext` is `Scoped`, they still share the same `DbContext` per HTTP request. If `DbContext` were `Transient`, they would get *different* instances and lose transaction atomicity!
3. **How do you handle distributed transactions across two different databases or microservices?**  
   EF Core transactions only cover one database. Across microservices, use the **Transactional Outbox Pattern** or **Saga Pattern** instead of distributed 2-Phase Commit (2PC).

**Common Mistake:**  
Calling `await _context.SaveChangesAsync()` inside every repository method (`Add`, `Update`, `Delete`), which splits one business transaction into multiple separate database transactions and risks partial data corruption.

---

### **Q18. Explain Dependency Injection vs the Service Locator anti-pattern in ASP.NET Core.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Must Know  

**Interview Answer:**  
**Dependency Injection (DI)** pushes a class's dependencies explicitly into its constructor or method parameters, making requirements transparent. **Service Locator** is an anti-pattern where a class pulls its own dependencies at runtime by injecting `IServiceProvider` (or calling a static `Locator.Current.GetService<T>()`) inside business methods. Service Locator hides dependencies, delays missing-registration errors until runtime, and makes unit testing painful.

**Detailed Explanation:**  
When you look at a class using Constructor DI, you immediately know what it needs (`OrderService(IOrderRepo, IEmailSender)`). When a class takes `IServiceProvider`, its constructor lies—it looks like it has one dependency, while secretly pulling 6 services inside various `if` branches.

#### Comparison: Dependency Injection vs Service Locator

| Aspect | Dependency Injection (DI) | Service Locator (Anti-Pattern) |
| :--- | :--- | :--- |
| **Dependency Visibility** | **Explicit** in constructor / method signature. | **Hidden** inside method bodies. |
| **Failure Detection** | Fails fast at app startup / scope validation. | Fails late at runtime when that code path runs. |
| **Unit Testing** | Pass mocks directly to constructor. | Must mock `IServiceProvider` and `GetService()` calls. |
| **Coupling** | Class knows nothing about the DI container. | Class is coupled to `IServiceProvider`. |

**Code Example:**
```csharp
// ❌ ANTI-PATTERN: Service Locator hides dependencies
public class BillingServiceBad(IServiceProvider sp)
{
    public void Charge()
    {
        var gateway = sp.GetRequiredService<IPaymentGateway>(); // Hidden dependency!
        gateway.Process();
    }
}

// ✅ GOOD: Explicit Constructor Dependency Injection
public class BillingServiceGood(IPaymentGateway gateway)
{
    public void Charge() => gateway.Process();
}
```

**Practical Example:**  
**When IS `IServiceProvider` acceptable?** Inside **BackgroundServices (`IHostedService`)**, **Middleware**, or **Factories** at the infrastructure boundary, where a Singleton service needs to create a temporary `IServiceScope` (`using var scope = sp.CreateScope()`) to resolve a `Scoped` `DbContext`.

**Follow-up Questions:**  
1. **Why do you need `IServiceScopeFactory` in a `BackgroundService`?**  
   Because `BackgroundService` is registered as a `Singleton`, and you cannot directly inject a `Scoped` service (like `DbContext`) into a Singleton without causing a Captive Dependency.
2. **Is `[FromServices]` in a Controller action Service Locator?**  
   No, it is **Method Injection**—the dependency is still explicitly declared in the method signature and resolved by the framework before the method executes.
3. **What is the Composition Root?**  
   The single place in your application (typically `Program.cs`) where all dependencies are wired together. Calling `IServiceProvider` outside the Composition Root/Infrastructure is usually Service Locator.

**Common Mistake:**  
Injecting `IServiceProvider` into business services "to avoid having 6 constructor parameters"—which just masks an SRP violation with a Service Locator anti-pattern.

---

### **Q19. How do you recognize when Design Patterns become over-engineering? Give real-world .NET examples.**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
Design patterns become **over-engineering** when they add indirection, boilerplate files, and cognitive load without solving an actual problem of variation, complexity, or coupling. Patterns are tools to manage change—not checklists to prove "enterprise quality." Applying KISS and YAGNI means introducing a pattern only when the complexity it removes is greater than the complexity it adds.

**Detailed Explanation:**  
Common over-engineering traps in .NET projects:
1. **1-to-1 Interface + Repository + Service + DTO** for a simple lookup table (`Country`, `Status`) that will never have alternate implementations or business logic.
2. **Full CQRS + MediatR + AutoMapper + Abstract Factory** for a 5-endpoint internal CRUD admin tool.
3. **Decorator chains or Visitor patterns** where a straightforward `if` or `switch` expression would be 10 lines and crystal clear.

**Code Example:**
```csharp
// ❌ Over-engineered: 4 files (IIdGenerator, GuidIdGenerator, IdFactory, IdService) just to generate a GUID!

// ✅ Pragmatic .NET 9/10: Simple, direct, easy to read and maintain
app.MapGet("/api/countries", async (AppDbContext db, CancellationToken ct) =>
    await db.Countries.AsNoTracking().OrderBy(c => c.Name).ToListAsync(ct));
```

**Practical Example:**  
In a project with both complex billing workflows and simple master-data screens (States, Categories), use Clean Architecture/patterns for the **billing core** where business rules are rich, and keep master-data endpoints as **simple Minimal APIs + direct `DbContext`** queries.

**Follow-up Questions:**  
1. **When *is* an interface justified even with only one implementation?**  
   At architectural boundaries involving **external I/O** (databases, HTTP APIs, email, file system, `TimeProvider`) so you can mock them in unit tests.
2. **What is "Patternitis"?**  
   A humorous term for forcing GoF design patterns into simple codebases where plain language features (lambdas, delegates, pattern matching) would be cleaner.
3. **How do modern C# features replace some classic GoF patterns?**  
   Delegates/Func<T> often replace simple Strategy/Command classes; `record` + `with` expressions reduce Prototype boilerplate; LINQ replaces custom Iterator implementations.

**Common Mistake:**  
Believing that more interfaces and more layers automatically equal better architecture. Every layer has a maintenance cost.

---

### **Q20. How do you resolve multiple implementations of the same interface in .NET 9/10?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Frequently Asked  

**Interview Answer:**  
In .NET 9/10, there are three clean ways to handle multiple implementations of an interface (`INotificationSender`):
1. **Keyed Services (`.NET 8+`):** Register each with a key (`AddKeyedScoped<INotificationSender, SmsSender>("sms")`) and inject using `[FromKeyedServices("sms")]` or `IKeyedServiceProvider`.
2. **Inject `IEnumerable<T>`:** When you want to run *all* implementations (e.g., send both Email and Push) or filter them by a property (`sender.Channel == "SMS"`).
3. **Factory / Strategy Wrapper:** Inject a factory that picks the right implementation based on runtime business rules.

**Detailed Explanation:**  
Before .NET 8, registering two implementations of `INotificationSender` meant `GetService<INotificationSender>()` silently returned the *last* registered one, forcing developers to write custom factory delegates or use Autofac. **Keyed Services** in `Microsoft.Extensions.DependencyInjection` solved this natively.

**Code Example:**
```csharp
// Registration in Program.cs
builder.Services.AddKeyedScoped<INotificationSender, EmailSender>("email");
builder.Services.AddKeyedScoped<INotificationSender, SmsSender>("sms");

// Option A: Resolve specific implementation via [FromKeyedServices]
public class AlertService([FromKeyedServices("sms")] INotificationSender smsSender)
{
    public Task SendUrgentAsync(string phone, string msg) => smsSender.SendAsync(phone, msg);
}

// Option B: Inject all implementations (e.g., broadcast to every channel)
public class BroadcastService(IEnumerable<INotificationSender> senders)
{
    public Task BroadcastAsync(string target, string msg) =>
        Task.WhenAll(senders.Select(s => s.SendAsync(target, msg)));
}
```

**Practical Example:**  
A notification engine that sends OTPs exclusively via `[FromKeyedServices("sms")]` while sending marketing announcements through `IEnumerable<INotificationSender>` to all registered channels.

**Follow-up Questions:**  
1. **What happens if you inject `INotificationSender` directly when two non-keyed implementations are registered?**  
   The DI container resolves the **last** registered implementation.
2. **Can you use enums as keys in Keyed Services?**  
   Yes! `AddKeyedScoped<IPaymentGateway, UpiGateway>(PaymentMethod.Upi)` works with any object key (strings, enums, types).
3. **What is the performance overhead of `IEnumerable<T>` in DI?**  
   Minimal, but note that resolving `IEnumerable<T>` instantiates **all** registered implementations even if you only use one—whereas Keyed Services instantiate only the requested one.

**Common Mistake:**  
Registering two implementations with `AddScoped<IService, ImplA>()` and `AddScoped<IService, ImplB>()` and wondering why `ImplA` is never called.

---

### **Q21. How do SOLID principles and Clean Architecture / Vertical Slice Architecture work together in modern .NET 9/10 APIs?**

**Difficulty:** Experienced (2–3 Years)  
**Priority:** Good to Know  

**Interview Answer:**  
SOLID principles are the building blocks that make modern architectures work:
- **Clean Architecture** relies heavily on **DIP** (the `Domain` and `Application` layers define interfaces, while `Infrastructure` implements them—pointing all dependencies inward) and **SoC** (separating API, Application, Domain, and Persistence).
- **Vertical Slice Architecture (VSA)** organizes code by feature (e.g., `Features/Orders/CreateOrder.cs`) rather than horizontal layers, prioritizing **High Cohesion** and **SRP** (each slice handles one request/use case) while avoiding unnecessary repository/interface boilerplate when direct `DbContext` + KISS is enough.

**Detailed Explanation:**  
In a **Clean Architecture** .NET solution:
`API` → `Application` → `Domain` ← `Infrastructure` (DIP in action). This shines in large, complex enterprise domains with multiple clients or strict domain isolation.

In **Vertical Slice Architecture**:
Each feature folder contains its Request, Validator, Handler, and Response together. Changing `CreateOrder` doesn't risk breaking `CancelOrder`, and you don't have to touch 4 separate projects to add a single field.

**Practical Example:**  
In a 2–3 year developer's typical ASP.NET Core Web API, a **pragmatic Clean Architecture** or **Vertical Slice** approach keeps business validation in domain/handler classes (SRP/OCP), uses Minimal APIs or thin Controllers (SoC), and avoids over-abstracting simple queries.

**Code Example:**
```csharp
// Vertical Slice example: cohesive single-feature file
public static class CreateOrderSlice
{
    public record Request(int CustomerId, decimal Amount);
    public record Response(int OrderId);

    public static void MapEndpoint(IEndpointRouteBuilder app) =>
        app.MapPost("/api/orders", HandleAsync);

    private static async Task<IResult> HandleAsync(
        Request req, AppDbContext db, CancellationToken ct)
    {
        if (req.Amount <= 0) return Results.BadRequest("Amount must be positive.");
        var order = new Order { CustomerId = req.CustomerId, Total = req.Amount };
        db.Orders.Add(order);
        await db.SaveChangesAsync(ct);
        return Results.Created($"/api/orders/{order.Id}", new Response(order.Id));
    }
}
```

**Follow-up Questions:**  
1. **Which architecture is better: Clean Architecture or Vertical Slice?**  
   Neither is universally better. Clean Architecture excels for complex, shared business domains; VSA excels for fast feature delivery and independent endpoints.
2. **Can you combine Clean Architecture and Vertical Slices?**  
   Yes—keep a shared `Domain` project for core entities/rules, and organize the `Application`/API use cases as Vertical Slices.
3. **Why shouldn't `Domain` reference EF Core packages?**  
   To preserve **DIP** and persistence ignorance—your core business rules shouldn't break if EF Core updates or changes.

**Common Mistake:**  
Blindly copying a 6-project Clean Architecture template for a small CRUD microservice, resulting in massive boilerplate for simple tasks.

---

## Level 4 – Tricky and Follow-up Questions

### **Q22. What is the difference between `new` (method hiding) and `override` in C#? What happens when you call the method through a base class reference?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
`override` participates in **runtime polymorphism** (virtual dispatch): calling the method through a base class reference invokes the **derived class's** implementation. `new` (method hiding) breaks polymorphism and uses **compile-time binding**: calling the method through a base class reference invokes the **base class's** implementation, while calling it through a derived class reference invokes the derived class's implementation.

**Detailed Explanation:**  
- **`virtual` + `override`:** Updates the entry in the object's virtual method table (vtable). Regardless of the variable type (`Base obj = new Derived()`), the CLR checks the actual runtime object (`Derived`) and calls `Derived.Method()`.
- **`new` (Method Hiding):** Creates a completely separate, unrelated method in `Derived` that happens to share the same name. The compiler binds the call based solely on the **reference type** (`Base` vs `Derived`). If you omit both `override` and `new`, C# defaults to hiding and emits compiler warning `CS0108`.

**Code Example:**
```csharp
public class BaseClass
{
    public virtual void Greet() => Console.WriteLine("Base Greet (virtual)");
    public void Ping() => Console.WriteLine("Base Ping");
}

public class DerivedClass : BaseClass
{
    public override void Greet() => Console.WriteLine("Derived Greet (override)");
    public new void Ping() => Console.WriteLine("Derived Ping (new/hiding)");
}

// Tricky output test:
BaseClass baseRef = new DerivedClass();
DerivedClass derivedRef = new DerivedClass();

baseRef.Greet();    // Output: "Derived Greet (override)" -> Runtime polymorphism!
baseRef.Ping();     // Output: "Base Ping"                  -> Compile-time binding!
derivedRef.Ping();  // Output: "Derived Ping (new/hiding)"
```

**Practical Example:**  
You almost always want `override`. Method hiding (`new`) is only intended when a third-party base class you don't control adds a non-virtual method with the same name as one you already had, and you want to suppress the compiler warning without changing behavior.

**Follow-up Questions:**  
1. **Can you use `new` to hide a `virtual` method?**  
   Yes, `public new void Greet()` will stop virtual dispatch from that point down the hierarchy for `Greet()`, though it is rarely desirable.
2. **What does `sealed override` do?**  
   It overrides the base `virtual` method in the current class and prevents any further derived classes from overriding it again.
3. **What compiler warning occurs if you forget `new` when hiding a base method?**  
   Warning `CS0108`: `'DerivedClass.Ping()' hides inherited member 'BaseClass.Ping()'. Use the new keyword if hiding was intended.`

**Common Mistake:**  
Assuming `BaseClass obj = new DerivedClass(); obj.Ping();` will print `"Derived Ping"` when `Ping()` uses `new` instead of `override`.

---

### **Q23. What is a Captive Dependency in .NET Dependency Injection, and how does .NET detect it?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Must Know  

**Interview Answer:**  
A **Captive Dependency** happens when a service with a **longer lifetime** (like `Singleton`) holds a reference to a service with a **shorter lifetime** (like `Scoped` `DbContext`). Because the Singleton lives forever, the Scoped `DbContext` becomes "captive" inside it—never disposed at the end of the HTTP request, causing stale data, memory leaks, and EF Core concurrency exceptions across requests. ASP.NET Core detects this automatically in **Development** via **Scope Validation** (`ValidateScopes = true`), throwing an `InvalidOperationException`.

**Detailed Explanation:**  
By default, `WebApplication.CreateBuilder(args)` enables `ValidateScopes` and `ValidateOnBuild` **only in the `Development` environment** for performance reasons. If you inject a `Scoped` `AppDbContext` into a `Singleton` `OrderCacheService`, the app crashes immediately on startup in Development—but if you disable validation or only test in Production-like configs, it becomes a silent, catastrophic bug.

**Code Example:**
```csharp
// ❌ CAPTIVE DEPENDENCY BUG:
// builder.Services.AddDbContext<AppDbContext>(...); // Scoped by default
// builder.Services.AddSingleton<ReportCache>();    // Singleton!

public class ReportCache(AppDbContext db) // 💥 Throws InvalidOperationException in Dev!
{
    // DbContext is captured forever and shared across all threads/requests!
}

// ✅ FIX: Inject IServiceScopeFactory into the Singleton and create a short-lived scope
public class ReportCacheFixed(IServiceScopeFactory scopeFactory)
{
    public async Task RefreshAsync()
    {
        using var scope = scopeFactory.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        // Use db safely, disposed immediately when 'using' block ends
    }
}
```

**Practical Example:**  
A classic real-world bug is registering a `BackgroundService` (which is a Singleton) or a custom `IMemoryCache` wrapper as `Singleton` and injecting `IOrderRepository` (which depends on Scoped `DbContext`).

**Follow-up Questions:**  
1. **Is injecting a `Transient` service into a `Singleton` a Captive Dependency?**  
   Technically yes—the Transient instance will live as long as the Singleton! While .NET's `ValidateScopes` doesn't throw for `Transient` in `Singleton` (because Transient has no scope), you should still be careful if that Transient holds unmanaged resources or mutable state.
2. **Is injecting a `Singleton` into a `Scoped` or `Transient` service safe?**  
   Yes, a shorter-lived service depending on a longer-lived service is completely safe.
3. **How can you enable scope validation in Staging/Production CI checks?**  
   Configure `builder.Host.UseDefaultServiceProvider(o => { o.ValidateScopes = true; o.ValidateOnBuild = true; });`.

**Common Mistake:**  
Fixing a Captive Dependency error by changing `DbContext` from `Scoped` to `Singleton`—which causes immediate `InvalidOperationException` ("A second operation was started on this context instance") under concurrent HTTP requests.

---

### **Q24. Can you explain the difference between Composition and Inheritance? Why is "Favor Composition over Inheritance" a core OOP guideline?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
**Inheritance** models an **"is-a"** relationship where a subclass tightly couples to a base class's implementation at compile time. **Composition** models a **"has-a"** relationship where a class holds references to other objects/interfaces and delegates work to them at runtime. We favor composition over inheritance because inheritance creates the **Fragile Base Class problem**, locks you into a single hierarchy (C# only allows single class inheritance), and makes runtime behavior swapping impossible.

**Detailed Explanation:**  
- **Fragile Base Class:** Changing a `protected` method or calling order in a base class can silently break dozens of subclasses.
- **Combinatorial Explosion:** If you have `FileLogger`, `EncryptedFileLogger`, `CompressedFileLogger`, and `EncryptedCompressedFileLogger` via inheritance, adding one new feature doubles the number of subclasses. With **Composition** (or the **Decorator pattern**), you compose `new CompressedLogger(new EncryptedLogger(new FileLogger()))` dynamically.

**Code Example:**
```csharp
// Composition ("has-a"): OrderService composes IPricingEngine and INotifier
public interface IPricingEngine { decimal CalculateTotal(Order order); }

public class OrderService(IPricingEngine pricing, INotifier notifier)
{
    public async Task SubmitAsync(Order order)
    {
        order.Total = pricing.CalculateTotal(order); // Delegated via composition
        await notifier.NotifyAsync(order);
    }
}
```

**Practical Example:**  
In ASP.NET Core, `HttpClient` uses composition via `DelegatingHandler` pipelines (auth handler → retry handler → logging handler) rather than requiring you to inherit from `LoggingRetryingAuthHttpClient`.

**Follow-up Questions:**  
1. **When *is* inheritance still the right choice?**  
   When there is a genuine, stable "is-a" taxonomy (e.g., `Exception` hierarchy, `ControllerBase`, or `BackgroundService` template method) where subclasses truly specialize the base behavior without violating LSP.
2. **How does the Decorator pattern use Composition?**  
   A Decorator implements the same interface as the wrapped service *and* holds a reference to that interface via composition, adding behavior (like caching or logging) before/after delegating.
3. **What is the difference between Composition and Aggregation?**  
   Both are "has-a" relationships. In **Composition**, the child cannot exist without the parent (e.g., `Order` and `OrderLine`—deleting the order deletes its lines). In **Aggregation**, the child can exist independently (e.g., `Department` and `Employee`).

**Common Mistake:**  
Using inheritance solely to reuse 2–3 helper methods (`class UserService : BaseHelper`), which pollutes `UserService`'s public API and creates tight coupling.

---

### **Q25. If `DbContext` already implements Repository and Unit of Work, what happens if you return `IQueryable<T>` from a Repository?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Frequently Asked  

**Interview Answer:**  
Returning `IQueryable<T>` from a Repository defeats the main purpose of the Repository pattern—**encapsulating data-access details**—because it leaks EF Core's deferred query execution and LINQ translation rules into your Application/Controller layer. It also introduces three real bugs: `ObjectDisposedException` if executed after `DbContext` is disposed, runtime `InvalidOperationException` when callers use C# methods EF Core cannot translate to SQL, and untestable repositories since mocks use LINQ-to-Objects instead of LINQ-to-Entities.

**Detailed Explanation:**  
- **LINQ-to-Objects vs LINQ-to-Entities:** In a unit test, mocking `IQueryable<Order>` with `list.AsQueryable()` succeeds when a service calls `.Where(o => CustomCSharpHelper(o.Date))`. In production against SQL Server, EF Core crashes because `CustomCSharpHelper` cannot be translated to T-SQL!
- **Deferred Execution:** `IQueryable<T>` hasn't hit the database yet. If the caller iterates it multiple times, it runs multiple SQL queries; if `DbContext` is disposed before enumeration, it crashes.

**Code Example:**
```csharp
// ❌ PROBLEMATIC: Leaking IQueryable<T> from Repository
public interface IBadOrderRepo
{
    IQueryable<Order> GetOrders(); // Leaks EF Core queryability!
}

// ✅ BETTER: Materialize inside Repository using explicit query methods or Specification
public interface IGoodOrderRepo
{
    Task<IReadOnlyList<OrderSummaryDto>> GetRecentSummariesAsync(
        int customerId, int take, CancellationToken ct);
}
```

**Practical Example:**  
If you need dynamic filtering/pagination in an API, either inject `AppDbContext` directly (embracing EF Core's `IQueryable` intentionally) or pass a filter/Specification object into the repository and return `Task<PagedResult<OrderDto>>` after calling `.ToListAsync(ct)` inside the repository.

**Follow-up Questions:**  
1. **What is the difference between `IEnumerable<T>` and `IQueryable<T>` in EF Core?**  
   `IQueryable<T>` builds an expression tree translated to SQL on the database server; `IEnumerable<T>` executes filters in C# memory *after* fetching rows from the database.
2. **If `IQueryable<T>` shouldn't be returned from a Repository, how do you avoid loading too many columns?**  
   Return projected DTOs (`Select(o => new OrderSummaryDto(...)).ToListAsync()`) from dedicated query methods, or use CQRS read handlers with `AppDbContext` / Dapper.
3. **What happens if you call `.ToList()` inside a `using` block vs returning `IQueryable` from it?**  
   `.ToList()` materializes the query while `DbContext` is alive; returning `IQueryable` throws `ObjectDisposedException` when enumerated later.

**Common Mistake:**  
Returning `IEnumerable<T>` from `GetAll()` and then writing `.Where(x => x.Id == 5)` in the service—which fetches the entire database table into memory before filtering!

---

### **Q26. Why can't a `static` class implement an interface in C#, and how does that affect testability and SOLID?**

**Difficulty:** Tricky / Follow-up  
**Priority:** Good to Know  

**Interview Answer:**  
A `static` class cannot implement an interface in C# because interfaces define **instance contracts** (resolved via an object reference and virtual method table at runtime), whereas `static` classes cannot be instantiated and have no `this` pointer. Relying on static classes for I/O or system clock access (like `DateTime.UtcNow` or `File.ReadAllText`) violates **DIP** and makes unit testing difficult because you cannot mock or swap static calls with a test double.

**Detailed Explanation:**  
*(Note: C# 11 introduced `static abstract` members in interfaces, which allow generic type constraints like `T.Parse()`, but you still cannot make a `static class` itself implement an interface—only non-static classes/structs can.)*

In legacy .NET codebases, calling `DateTime.Now` directly inside business logic meant you couldn't reliably unit test "expired token" or "leap year" logic without waiting or changing the system clock. In **.NET 8/9/10**, Microsoft introduced the built-in **`TimeProvider`** abstraction (`TimeProvider.System` in production, `FakeTimeProvider` from `Microsoft.Extensions.TimeProvider.Testing` in unit tests) specifically to solve this!

**Code Example:**
```csharp
// ❌ Hard to test & violates DIP: Static DateTime.UtcNow call
public class TokenValidatorBad
{
    public bool IsExpired(DateTime expiresAtUtc) => DateTime.UtcNow > expiresAtUtc;
}

// ✅ Testable & follows DIP: Inject .NET 8/9/10's TimeProvider abstraction
public class TokenValidator(TimeProvider timeProvider)
{
    public bool IsExpired(DateTimeOffset expiresAt) =>
        timeProvider.GetUtcNow() > expiresAt;
}

// In Program.cs: builder.Services.AddSingleton(TimeProvider.System);
```

**Practical Example:**  
Using `TimeProvider` in .NET 9/10 lets your unit tests advance time by 15 minutes deterministically (`fakeTime.Advance(TimeSpan.FromMinutes(15))`) to verify JWT expiration or cache eviction in milliseconds.

**Follow-up Questions:**  
1. **Are `static` methods always bad?**  
   No! Pure functions with no side effects or external dependencies (like `Math.Round`, `TaxCalculator.CalculateGst`, or LINQ extension methods) are great as `static` methods—they are deterministic and easy to test directly.
2. **What is `FakeTimeProvider`?**  
   A test helper in `Microsoft.Extensions.TimeProvider.Testing` that inherits from `TimeProvider` and lets tests control `UtcNow` and timers deterministically.
3. **Can a non-static class have `static` interface implementations in C# 11+?**  
   Yes, via `static abstract` interface members (e.g., `INumber<T>` for generic math), though `static class` still cannot implement interfaces.

**Common Mistake:**  
Avoiding all `static` methods out of fear of violating OOP, or conversely, making business services `static` and breaking DI and unit testing.

---

## Quick Revision Cheat Sheet

### 1. Four Pillars of OOP
- **Encapsulation:** Protect internal state (`private` fields, `private set`, validation in methods).
- **Abstraction:** Hide complexity behind contracts (`interface`, `abstract class`).
- **Inheritance:** Reuse & specialize ("is-a" relationship; single class inheritance in C#).
- **Polymorphism:** Compile-time (Overloading) vs Runtime (`virtual`/`override`, interfaces).

### 2. SOLID Principles (1-Line Summary)
- **S – Single Responsibility:** One class = one reason to change (one actor).
- **O – Open/Closed:** Extend behavior via new classes/strategies, don't edit tested `switch`/`if` chains.
- **L – Liskov Substitution:** Subtypes must honor base contracts (no `NotImplementedException` surprises).
- **I – Interface Segregation:** Many small role interfaces > one fat interface.
- **D – Dependency Inversion:** High-level & low-level modules both depend on abstractions owned by the high-level module.

### 3. Clean Code Principles
- **DRY:** Single source of truth for business rules (watch out for accidental duplication; use Rule of Three).
- **KISS:** Simplest working solution wins.
- **YAGNI:** Build for today's requirements, not hypothetical future ones.
- **SoC:** Separate HTTP/UI, business rules, data access, and cross-cutting middleware.
- **Coupling & Cohesion:** Aim for **Loose Coupling** + **High Cohesion**.

### 4. DI, IoC & Lifetimes (.NET 9/10)
- **IoC** = Principle ("framework calls you"). **DI** = Pattern (Constructor > Method `[FromServices]` > Property). **Service Locator** (`IServiceProvider` in business logic) = Anti-pattern.
- **Lifetimes:** `Transient` (per resolve) | `Scoped` (per HTTP request) | `Singleton` (app lifetime — must be thread-safe!).
- **Captive Dependency:** Never inject `Scoped` (like `DbContext`) into `Singleton` (use `IServiceScopeFactory`).
- **Multiple Implementations:** Use **Keyed Services** (`AddKeyedScoped` + `[FromKeyedServices]`) or `IEnumerable<T>`.

### 5. Key Patterns with EF Core
- **Repository:** Skip generic `IRepository<T>` over `DbSet<T>`; use **specific repositories** (returning materialized DTOs/entities, *not* `IQueryable<T>`) or direct `DbContext` in Vertical Slices.
- **Unit of Work:** `DbContext` already is a UoW—share one Scoped `DbContext` and call `SaveChangesAsync()` once per business transaction.
- **Factory:** Simple Factory (often replaced by Keyed Services), Factory Method, Abstract Factory (families of objects).
- **Singleton:** Prefer DI `AddSingleton` over manual `Lazy<T>` static singletons for testability.
- **`new` vs `override`:** `override` = runtime polymorphism (vtable); `new` = compile-time hiding (depends on reference type).
